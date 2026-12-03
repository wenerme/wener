import { execFileSync } from 'node:child_process';
import { existsSync, statSync } from 'node:fs';
import { readFile } from 'node:fs/promises';
import { basename, relative, resolve } from 'node:path';
import type { Command } from 'commander';
import { globby } from 'globby';
import { findGitRoot } from '../context.ts';

export interface LintViolation {
  file: string;
  line: number;
  rule: string;
  message: string;
  snippet?: string;
}

export interface LintOptions {
  repoRoot?: string;
  files?: string[];
  staged?: boolean;
  all?: boolean;
  denyOwners?: string[];
  checkGhRef?: boolean;
  json?: boolean;
}

const PLACEHOLDER_METADATA_RE = /^\s*-\s*(?:-,|NOASSERTION\b|Unknown license\b)/i;
const BROWSER_TABS_HEADING_RE = /^#{2,6}\s*(?:Browser\s+Tabs|Tabs)\b/i;
const STRAY_CONTENT_TAG_RE = /<\/content>/i;
const GH_REPO_BULLET_RE = /^\s*-\s*\[[^\]]+\]\(https:\/\/github\.com\/[^)]+\)/;
const FENCE_RE = /^(\s*)(`{3,}|~{3,})(.*)$/;

function isMarkdownTarget(filePath: string): boolean {
  return (filePath.startsWith('notes/') || filePath.startsWith('story/')) && filePath.endsWith('.md');
}

function getGitChangedMarkdown(repoRoot: string, stagedOnly: boolean): string[] {
  const result = new Set<string>();
  const runGit = (args: string[]) => {
    try {
      const out = execFileSync('git', args, { cwd: repoRoot, encoding: 'utf8' });
      for (const line of out.split('\n')) {
        const trimmed = line.trim();
        if (trimmed && isMarkdownTarget(trimmed)) {
          result.add(trimmed);
        }
      }
    } catch {
      // ignore git lookup errors
    }
  };

  if (stagedOnly) {
    runGit(['diff', '--cached', '--name-only', '--diff-filter=ACMR']);
  } else {
    runGit(['diff', '--name-only', '--diff-filter=ACMR']);
    runGit(['diff', '--cached', '--name-only', '--diff-filter=ACMR']);
    runGit(['ls-files', '--others', '--exclude-standard']);
  }

  return Array.from(result).sort();
}

function isInReferenceSection(lines: string[], lineIndex: number): boolean {
  for (let cursor = lineIndex; cursor >= 0; cursor -= 1) {
    const trimmed = (lines[cursor] ?? '').trim();
    if (/^#{1,6}\s+(?:参考|References?)\s*$/i.test(trimmed)) return true;
    if (/^-\s*(?:参考|References?)\s*$/i.test(trimmed)) return true;
    if (/^#{1,6}\s+/.test(trimmed)) return false;
  }
  return false;
}

function countTableColumns(line: string): number {
  const trimmed = line.trim();
  const stripped = trimmed.replace(/\\\|/g, '');
  const parts = stripped.split('|');
  let start = 0;
  let end = parts.length;
  if (trimmed.startsWith('|')) start += 1;
  if (trimmed.endsWith('|') && !trimmed.endsWith('\\|')) end -= 1;
  return Math.max(0, end - start);
}

function isTableSeparatorLine(line: string): boolean {
  const trimmed = line.trim();
  if (!trimmed.includes('|')) return false;
  const cells = trimmed
    .replace(/^\|/, '')
    .replace(/\|$/, '')
    .split('|')
    .map((c) => c.trim());
  return cells.length > 0 && cells.every((c) => /^:?-{3,}:?$/.test(c));
}

export function lintMarkdownContent(
  fileLabel: string,
  content: string,
  opts: { denyOwners?: string[]; checkGhRef?: boolean } = {},
): LintViolation[] {
  const violations: LintViolation[] = [];
  const lines = content.split(/\r?\n/);

  const denyOwnerPatterns = (opts.denyOwners ?? [])
    .map((o) => o.trim())
    .filter(Boolean)
    .map((owner) => ({
      owner,
      re: new RegExp(`github\\.com/${owner.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}/`, 'i'),
    }));

  const name = basename(fileLabel).toLowerCase();
  const skipGhRefForFile = name === 'readme.md' || name.endsWith('-awesome.md') || name === 'awesome.md';

  let fenceChar: string | null = null;
  let fenceLen = 0;
  let fenceStartLine = 0;

  let inTable = false;
  let expectedTableCols = 0;

  for (let i = 0; i < lines.length; i += 1) {
    const lineNo = i + 1;
    const line = lines[i] ?? '';

    const fm = line.match(FENCE_RE);
    if (fm) {
      const marker = fm[2]!;
      const rest = fm[3]!.trim();
      if (!fenceChar) {
        fenceChar = marker[0]!;
        fenceLen = marker.length;
        fenceStartLine = lineNo;
        inTable = false;
        continue;
      }
      if (marker[0] === fenceChar && marker.length >= fenceLen && rest === '') {
        fenceChar = null;
        fenceLen = 0;
        fenceStartLine = 0;
        continue;
      }
    }

    if (fenceChar) continue;

    if (STRAY_CONTENT_TAG_RE.test(line)) {
      violations.push({
        file: fileLabel,
        line: lineNo,
        rule: 'stray-markup',
        message: 'Unexpected literal </content> marker',
        snippet: line.trim(),
      });
    }

    if (PLACEHOLDER_METADATA_RE.test(line)) {
      violations.push({
        file: fileLabel,
        line: lineNo,
        rule: 'placeholder-metadata',
        message: 'Avoid placeholder metadata (-, / NOASSERTION / Unknown license)',
        snippet: line.trim(),
      });
    }

    if (BROWSER_TABS_HEADING_RE.test(line)) {
      violations.push({
        file: fileLabel,
        line: lineNo,
        rule: 'browser-tabs-heading',
        message: 'Unorganized temporary Browser Tabs / Tabs heading',
        snippet: line.trim(),
      });
    }

    for (const { owner, re } of denyOwnerPatterns) {
      if (re.test(line)) {
        violations.push({
          file: fileLabel,
          line: lineNo,
          rule: 'deny-owner',
          message: `Matched denied GitHub owner "${owner}"`,
          snippet: line.trim(),
        });
      }
    }

    if (opts.checkGhRef && !skipGhRefForFile && GH_REPO_BULLET_RE.test(line)) {
      if (!isInReferenceSection(lines, i)) {
        violations.push({
          file: fileLabel,
          line: lineNo,
          rule: 'github-not-in-reference',
          message: 'GitHub repo bullet outside 参考/Reference section',
          snippet: line.trim(),
        });
      }
    }

    // Markdown pipe table check: detect table start via header + separator row
    const trimmed = line.trim();
    if (inTable) {
      if (trimmed.startsWith('|')) {
        const cols = countTableColumns(line);
        if (cols !== expectedTableCols) {
          violations.push({
            file: fileLabel,
            line: lineNo,
            rule: 'table-columns',
            message: `Expected ${expectedTableCols} table columns, got ${cols} (escape literal | as \\|)`,
            snippet: trimmed,
          });
        }
      } else {
        inTable = false;
        expectedTableCols = 0;
      }
    } else if (trimmed.startsWith('|') && i + 1 < lines.length && isTableSeparatorLine(lines[i + 1] ?? '')) {
      const headerCols = countTableColumns(line);
      const sepCols = countTableColumns(lines[i + 1] ?? '');
      inTable = true;
      expectedTableCols = headerCols;
      if (sepCols !== headerCols) {
        violations.push({
          file: fileLabel,
          line: lineNo + 1,
          rule: 'table-columns',
          message: `Table separator has ${sepCols} columns, header has ${headerCols}`,
          snippet: (lines[i + 1] ?? '').trim(),
        });
      }
    }
  }

  if (fenceChar) {
    violations.push({
      file: fileLabel,
      line: fenceStartLine,
      rule: 'unclosed-fence',
      message: `Unclosed fenced code block starting at line ${fenceStartLine}`,
    });
  }

  return violations;
}

async function resolveTargetFiles(repoRoot: string, options: LintOptions): Promise<string[]> {
  if (options.files && options.files.length > 0) {
    const out = new Set<string>();
    for (const entry of options.files) {
      const abs = resolve(process.cwd(), entry);
      if (!existsSync(abs)) {
        throw new Error(`Path not found: ${entry}`);
      }
      if (statSync(abs).isDirectory()) {
        const found = await globby('**/*.md', { cwd: abs, gitignore: true });
        for (const f of found) {
          out.add(resolve(abs, f));
        }
      } else {
        out.add(abs);
      }
    }
    return Array.from(out).sort();
  }

  if (options.all) {
    const found = await globby(['notes/**/*.md', 'story/**/*.md'], { cwd: repoRoot, gitignore: true });
    return found.map((f) => resolve(repoRoot, f)).sort();
  }

  const changed = getGitChangedMarkdown(repoRoot, Boolean(options.staged));
  return changed.map((f) => resolve(repoRoot, f));
}

export async function lintNotes(options: LintOptions = {}): Promise<{ files: number; violations: LintViolation[] }> {
  const repoRoot = options.repoRoot ?? findGitRoot();
  const targets = await resolveTargetFiles(repoRoot, options);

  const envDeny = (process.env.NOTE_DENY_OWNERS ?? '')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
  const denyOwners = [...new Set([...envDeny, ...(options.denyOwners ?? [])])];

  const violations: LintViolation[] = [];

  for (const absPath of targets) {
    const label = absPath.startsWith(repoRoot) ? relative(repoRoot, absPath) : absPath;
    const content = await readFile(absPath, 'utf8');
    violations.push(
      ...lintMarkdownContent(label, content, {
        denyOwners,
        checkGhRef: options.checkGhRef,
      }),
    );
  }

  return { files: targets.length, violations };
}

export function registerLintCommand(program: Command): void {
  program
    .command('lint')
    .description('Check markdown notes for table alignment, unclosed fences, stray markup, and link hygiene')
    .argument('[files...]', 'Markdown files or directories to lint (default: git modified/untracked notes)')
    .option('--staged', 'Lint only staged markdown files')
    .option('--all', 'Lint all markdown files under notes/ and story/')
    .option('--deny-owner <owners>', 'Comma-separated GitHub owners to flag (or set NOTE_DENY_OWNERS)')
    .option('--check-gh-ref', 'Flag GitHub repo bullets outside 参考/Reference sections (non-awesome/README)')
    .option('--json', 'Output violations as JSON')
    .action(
      async (
        files: string[],
        options: {
          staged?: boolean;
          all?: boolean;
          denyOwner?: string;
          checkGhRef?: boolean;
          json?: boolean;
        },
      ) => {
        const denyOwners = options.denyOwner
          ? options.denyOwner
              .split(',')
              .map((s) => s.trim())
              .filter(Boolean)
          : [];

        const result = await lintNotes({
          files,
          staged: options.staged,
          all: options.all,
          denyOwners,
          checkGhRef: options.checkGhRef,
          json: options.json,
        });

        if (options.json) {
          console.log(JSON.stringify(result, null, 2));
          if (result.violations.length > 0) process.exitCode = 1;
          return;
        }

        if (result.files === 0) {
          console.log('No markdown files to lint.');
          return;
        }

        if (result.violations.length === 0) {
          console.log(`✅ Lint passed (${result.files} file(s) checked).`);
          return;
        }

        console.error(`❌ Found ${result.violations.length} issue(s) across ${result.files} file(s):`);
        for (const v of result.violations) {
          const detail = v.snippet ? ` | ${v.snippet}` : '';
          console.error(`   ${v.file}:${v.line} [${v.rule}] ${v.message}${detail}`);
        }
        process.exitCode = 1;
      },
    );
}
