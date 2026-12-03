#!/usr/bin/env tsx

import { existsSync, statSync } from 'node:fs';
import { readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { globby } from 'globby';
import { parse as parseYaml } from 'yaml';
import { listCommonFields, listMixins, type MixinContext, renderMixin } from './mixins.ts';

export interface RenderResult {
  output: string;
  changed: boolean;
  matched: number;
}

const __dirname = path.dirname(fileURLToPath(import.meta.url));
export const DEFAULT_SCHEMA_DIR = path.resolve(__dirname, '..');

const REGION_START_RE =
  /^(?<indent>[ \t]*)(?<sep>\/\/|--)[ \t]*region(?:[ \t]+(?<notes>.*?))?[ \t]+include\(\s*(?<template>[-_.0-9a-zA-Z]+)\s*(?:,(?<args>[^)]*))?\)[ \t]*$/;
const REGION_END_RE = /^[ \t]*(?:\/\/|--)[ \t]*endregion\b/;
const ANY_REGION_START_RE = /^[ \t]*(?:\/\/|--)[ \t]*region\b/;

function toStringList(val: unknown): string[] {
  if (Array.isArray(val)) return val.map(String).filter(Boolean);
  if (typeof val === 'string') {
    return val
      .split(/[,\s]+/)
      .map((s) => s.trim())
      .filter(Boolean);
  }
  return [];
}

function buildContext(raw: Record<string, unknown> = {}, flags: string[] = []): MixinContext {
  const includes = toStringList(raw.includes);
  const excludes = toStringList(raw.excludes);

  const need = (name: string, def = false): boolean => {
    if (excludes.includes(name)) return false;
    if (includes.includes(name)) return true;
    if (typeof raw[name] === 'boolean') return raw[name] as boolean;
    return def;
  };

  const include = (name: string | string[], def = true): boolean => {
    const names = Array.isArray(name) ? name : [name];
    return names.every((n) => need(n, def));
  };

  return {
    ...raw,
    flags,
    includes,
    excludes,
    need,
    include,
    has: include,
  };
}

function parseScalar(v: string): unknown {
  if (v === 'true') return true;
  if (v === 'false') return false;
  if (v === 'null') return null;
  if (/^-?\d+$/.test(v)) return Number.parseInt(v, 10);
  if (/^-?\d+\.\d+$/.test(v)) return Number.parseFloat(v);
  if ((v.startsWith("'") && v.endsWith("'")) || (v.startsWith('"') && v.endsWith('"'))) {
    return v.slice(1, -1);
  }
  return v;
}

/**
 * Parse region include arguments:
 * - Object literal (YAML/JSON5-like): `{ prefix: 'usr', uid: false }`
 * - Key-value / flag pairs: `prefix=usr uid=false` or `prefix=usr, !uid`
 */
export function parseRegionArgs(raw = ''): { args: Record<string, unknown>; flags: string[] } {
  const s = raw.trim();
  if (!s) return { args: {}, flags: [] };

  if (s.startsWith('{')) {
    const parsed = parseYaml(s);
    if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) {
      return { args: parsed as Record<string, unknown>, flags: [] };
    }
    throw new Error(`Invalid object args: ${s}`);
  }

  const out: Record<string, unknown> = {};
  const flags: string[] = [];
  const tokens = s.match(/(?:[^\s,"']+|"[^"]*"|'[^']*')+/g) ?? [];
  for (const token of tokens) {
    const clean = token.replace(/,$/, '');
    if (!clean) continue;
    const eq = clean.indexOf('=');
    if (eq === -1) {
      if (clean.startsWith('!')) {
        out[clean.slice(1)] = false;
      } else {
        out[clean] = true;
        flags.push(clean);
      }
      continue;
    }
    const key = clean.slice(0, eq).trim();
    const val = clean.slice(eq + 1).trim();
    if (key) {
      out[key] = parseScalar(val);
    }
  }
  return { args: out, flags };
}

function indentBlock(text: string, indent: string): string {
  if (!indent) return text;
  return text
    .split('\n')
    .map((line) => (line.trim() === '' ? '' : `${indent}${line}`))
    .join('\n');
}

function isClosingParenNext(lines: string[], startIndex: number): boolean {
  for (let i = startIndex; i < lines.length; i += 1) {
    const line = lines[i]!;
    const trimmed = line.trim();
    if (!trimmed) continue;
    if (REGION_START_RE.test(line)) return false;
    if (trimmed.startsWith('--') || trimmed.startsWith('//')) continue;
    return trimmed.startsWith(')');
  }
  return false;
}

function adjustTrailingComma(rendered: string, keepComma: boolean): string {
  const lines = rendered.split('\n');
  for (let idx = lines.length - 1; idx >= 0; idx -= 1) {
    const trimmed = lines[idx]!.trim();
    if (!trimmed || trimmed.startsWith('--') || trimmed.startsWith('//')) continue;
    const line = lines[idx]!;
    if (!keepComma) {
      lines[idx] = line.replace(/,(\s*(?:--.*|\/\/.*)?)$/, '$1');
    } else {
      const commentIdx = line.search(/\s*(?:--|\/\/)/);
      const codePart = commentIdx >= 0 ? line.slice(0, commentIdx) : line;
      if (!codePart.trimEnd().endsWith(',')) {
        const suffix = commentIdx >= 0 ? line.slice(commentIdx) : '';
        lines[idx] = `${codePart.trimEnd()},${suffix}`;
      }
    }
    break;
  }
  return lines.join('\n');
}

export function renderRegionTemplate({
  input,
  filePath = '',
}: {
  input: string;
  filePath?: string;
}): RenderResult {
  const eol = input.includes('\r\n') ? '\r\n' : '\n';
  const lines = input.split(/\r?\n/);
  const isSql = filePath.endsWith('.sql');
  const outLines: string[] = [];
  let matched = 0;

  for (let i = 0; i < lines.length; i += 1) {
    const line = lines[i]!;
    const startMatch = line.match(REGION_START_RE);
    if (!startMatch) {
      outLines.push(line);
      continue;
    }

    matched += 1;
    const groups = startMatch.groups ?? {};
    const indent = groups.indent ?? '';
    const sep = groups.sep ?? '--';
    const notes = (groups.notes ?? '').trim();
    const template = groups.template ?? '';
    const argsRaw = (groups.args ?? '').trim();

    let endLineIdx = i;
    for (let j = i + 1; j < lines.length; j += 1) {
      if (REGION_END_RE.test(lines[j]!)) {
        endLineIdx = j;
        break;
      }
      if (ANY_REGION_START_RE.test(lines[j]!)) {
        endLineIdx = i;
        break;
      }
    }

    const { args, flags } = parseRegionArgs(argsRaw);
    const ctx = buildContext(args, flags);
    let rendered = renderMixin(template, ctx);

    if (isSql || sep === '--') {
      const explicitComma = typeof args.comma === 'boolean' ? args.comma : undefined;
      const keepComma = explicitComma ?? !isClosingParenNext(lines, endLineIdx + 1);
      rendered = adjustTrailingComma(rendered, keepComma);
    }

    const header = `${indent}${sep}region${notes ? ` ${notes}` : ''} include(${template}${argsRaw ? `, ${argsRaw}` : ''})`;
    const footer = `${indent}${sep}endregion${notes ? ` ${notes}` : ''}`;

    outLines.push(header);
    if (rendered) {
      outLines.push(...indentBlock(rendered, indent).split('\n'));
    }
    outLines.push(footer);

    i = endLineIdx;
  }

  const output = outLines.join(eol);
  return {
    output,
    changed: output !== input,
    matched,
  };
}

async function resolveTargetFiles(targets: string[], baseDir: string): Promise<string[]> {
  const inputs = targets.length > 0 ? targets : [baseDir];
  const files = new Set<string>();

  for (const target of inputs) {
    const abs = path.resolve(process.cwd(), target);
    if (!existsSync(abs)) {
      throw new Error(`Target not found: ${target}`);
    }
    if (statSync(abs).isDirectory()) {
      const found = await globby(['**/*.sql', '**/*.ts', '**/*.proto'], {
        cwd: abs,
        gitignore: true,
        ignore: ['**/scripts/**', '**/reference/**'],
      });
      for (const rel of found) {
        files.add(path.join(abs, rel));
      }
    } else {
      files.add(abs);
    }
  }

  return Array.from(files).sort();
}

async function main(): Promise<void> {
  const args = process.argv.slice(2);
  let checkOnly = false;
  let showList = false;
  const targets: string[] = [];

  for (const arg of args) {
    if (arg === '--check') {
      checkOnly = true;
    } else if (arg === '--list') {
      showList = true;
    } else if (arg === '-h' || arg === '--help') {
      console.log(`Usage: render-region.ts [--check] [--list] [files...]

Options:
  --check   Verify rendered regions are up-to-date without writing
  --list    List built-in mixins
`);
      return;
    } else {
      targets.push(arg);
    }
  }

  if (showList) {
    console.log('mixins:', listMixins().join(', '));
    console.log('fields:', listCommonFields().join(', '));
    return;
  }

  const files = await resolveTargetFiles(targets, DEFAULT_SCHEMA_DIR);
  let matchedFiles = 0;
  let changedFiles = 0;

  for (const file of files) {
    const input = await readFile(file, 'utf8');
    if (!input.includes('include(')) continue;

    const result = renderRegionTemplate({ input, filePath: file });
    if (result.matched === 0) continue;
    matchedFiles += 1;

    if (!result.changed) continue;
    changedFiles += 1;
    const rel = path.relative(DEFAULT_SCHEMA_DIR, file);

    if (checkOnly) {
      console.error(`❌ Out of date: ${rel}`);
    } else {
      await writeFile(file, result.output, 'utf8');
      console.log(`✏️  Rendered ${rel} (${result.matched} region(s))`);
    }
  }

  if (checkOnly && changedFiles > 0) {
    console.error(`❌ ${changedFiles} file(s) need rendering. Run \`just render\`.`);
    process.exitCode = 1;
    return;
  }

  console.log(
    `✅ Checked ${files.length} file(s), matched ${matchedFiles}, ${checkOnly ? 'outdated' : 'updated'} ${changedFiles}.`,
  );
}

if (import.meta.url === `file://${process.argv[1]}`) {
  main().catch((err) => {
    console.error('❌ Error:', err instanceof Error ? err.message : err);
    process.exit(1);
  });
}
