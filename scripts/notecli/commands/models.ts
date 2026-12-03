import { readFile, writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import type { Command } from 'commander';
import { Document, isMap, isSeq, parse as parseYaml, stringify as stringifyYaml } from 'yaml';
import { findGitRoot } from '../context.ts';

export const DEFAULT_MODELS_FILE = 'notes/ai/model/models.yaml';

export const MODEL_TYPES = [
  'llm',
  'vlm',
  'image',
  'video',
  'audio',
  'tts',
  'asr',
  'music',
  'ocr',
  'embedding',
  'reranker',
  'decision',
  'vision',
  'world',
] as const;

export const INPUT_MODALITIES = ['text', 'image', 'audio', 'video', 'pdf'] as const;
export const OUTPUT_MODALITIES = [
  'text',
  'image',
  'audio',
  'video',
  'embedding',
  'score',
  'decision',
  'mask',
  'bbox',
] as const;

export type ModelVariant =
  | string
  | {
      name: string;
      params?: string;
      context?: string;
      license?: string;
      note?: string;
    };

export interface ModelCatalogEntry {
  name: string;
  title: string;
  family?: string;
  author: string;
  date?: string;
  type: (typeof MODEL_TYPES)[number];
  inputs: Array<(typeof INPUT_MODALITIES)[number]>;
  outputs: Array<(typeof OUTPUT_MODALITIES)[number]>;
  open?: boolean;
  params?: string;
  variants?: ModelVariant[];
  context?: string;
  dim?: string;
  license?: string;
  url?: string;
  repo_url?: string;
  model_url?: string;
  note?: string;
}

export interface ModelCatalog {
  models: ModelCatalogEntry[];
}

export interface ValidationResult {
  file: string;
  count: number;
  errors: string[];
  models: ModelCatalogEntry[];
}

const DATE_RE = /^\d{4}(?:-\d{2}(?:-\d{2})?)?$/;
const SLUG_RE = /^[a-z0-9][a-z0-9._-]*$/;
const TYPE_SET = new Set<string>(MODEL_TYPES);
const INPUT_SET = new Set<string>(INPUT_MODALITIES);
const OUTPUT_SET = new Set<string>(OUTPUT_MODALITIES);

const ENTRY_KEY_ORDER: Array<keyof ModelCatalogEntry> = [
  'name',
  'title',
  'family',
  'author',
  'date',
  'type',
  'inputs',
  'outputs',
  'open',
  'params',
  'variants',
  'context',
  'dim',
  'license',
  'url',
  'repo_url',
  'model_url',
  'note',
];

const HEADER_COMMENT = `# Model Catalog
# Fields:
#   name      - unique stable id / slug (required)
#   title     - display name (required)
#   family    - model family slug, e.g. gemini | claude | qwen | gpt | flux (optional)
#   author    - creator / organization (required)
#   date      - release date in YYYY | YYYY-MM | YYYY-MM-DD (optional)
#   type      - primary category: ${MODEL_TYPES.join(' | ')} (required)
#   inputs    - input modalities: ${INPUT_MODALITIES.join(' | ')} (required)
#   outputs   - output modalities: ${OUTPUT_MODALITIES.join(' | ')} (required)
#   url       - official homepage / docs / release page (optional)
#   repo_url  - source code repository, e.g. GitHub (optional)
#   model_url - model weights / collection, e.g. Hugging Face (optional)
# Optional: open (bool), params, variants, context, dim, license, note
# Maintain with: pnpm notecli models format && pnpm notecli models check
`;

function validateVariant(variant: unknown, label: string, idx: number, errors: string[]): void {
  if (typeof variant === 'string') {
    if (!variant.trim()) errors.push(`${label}.variants[${idx}]: empty string`);
    return;
  }
  if (!variant || typeof variant !== 'object' || Array.isArray(variant)) {
    errors.push(`${label}.variants[${idx}]: must be string or mapping`);
    return;
  }
  const rec = variant as Record<string, unknown>;
  if (typeof rec.name !== 'string' || !rec.name.trim()) {
    errors.push(`${label}.variants[${idx}]: missing string field \`name\``);
  }
}

export async function loadAndValidateModels(filePath: string = DEFAULT_MODELS_FILE): Promise<ValidationResult> {
  const repoRoot = findGitRoot();
  const absPath = resolve(repoRoot, filePath);
  const raw = await readFile(absPath, 'utf-8');
  const parsed = parseYaml(raw) as unknown;

  const errors: string[] = [];
  if (!parsed || typeof parsed !== 'object' || !Array.isArray((parsed as { models?: unknown }).models)) {
    return {
      file: absPath,
      count: 0,
      errors: ['Root document must contain a `models` array'],
      models: [],
    };
  }

  const list = (parsed as { models: unknown[] }).models;
  const seenNames = new Set<string>();
  const validModels: ModelCatalogEntry[] = [];

  list.forEach((item, index) => {
    const prefix = `models[${index}]`;
    if (!item || typeof item !== 'object') {
      errors.push(`${prefix}: entry must be a mapping`);
      return;
    }

    const rec = item as Record<string, unknown>;
    const label = typeof rec.name === 'string' && rec.name ? `${prefix}(${rec.name})` : prefix;

    for (const field of ['name', 'title', 'author', 'type'] as const) {
      if (typeof rec[field] !== 'string' || !rec[field].trim()) {
        errors.push(`${label}: missing or invalid string field \`${field}\``);
      }
    }

    if (typeof rec.name === 'string' && rec.name.trim()) {
      if (seenNames.has(rec.name)) {
        errors.push(`${label}: duplicate model name \`${rec.name}\``);
      }
      seenNames.add(rec.name);
    }

    if (rec.date !== undefined) {
      if (typeof rec.date !== 'string' || !DATE_RE.test(rec.date)) {
        errors.push(`${label}: \`date\` must be YYYY, YYYY-MM, or YYYY-MM-DD (got "${String(rec.date)}")`);
      }
    }

    if (typeof rec.type === 'string' && !TYPE_SET.has(rec.type)) {
      errors.push(`${label}: unsupported \`type\` "${rec.type}" (allowed: ${MODEL_TYPES.join(', ')})`);
    }

    if (!Array.isArray(rec.inputs) || rec.inputs.length === 0) {
      errors.push(`${label}: \`inputs\` must be a non-empty array`);
    } else {
      for (const mod of rec.inputs) {
        if (typeof mod !== 'string' || !INPUT_SET.has(mod)) {
          errors.push(`${label}: invalid input modality "${String(mod)}"`);
        }
      }
    }

    if (!Array.isArray(rec.outputs) || rec.outputs.length === 0) {
      errors.push(`${label}: \`outputs\` must be a non-empty array`);
    } else {
      for (const mod of rec.outputs) {
        if (typeof mod !== 'string' || !OUTPUT_SET.has(mod)) {
          errors.push(`${label}: invalid output modality "${String(mod)}"`);
        }
      }
    }

    if (rec.family !== undefined) {
      if (typeof rec.family !== 'string' || !SLUG_RE.test(rec.family)) {
        errors.push(`${label}: \`family\` must be a lowercase slug (got "${String(rec.family)}")`);
      }
    }

    if (rec.open !== undefined && typeof rec.open !== 'boolean') {
      errors.push(`${label}: \`open\` must be boolean when provided`);
    }

    for (const urlField of ['url', 'repo_url', 'model_url'] as const) {
      const val = rec[urlField];
      if (val !== undefined) {
        if (typeof val !== 'string' || !/^https?:\/\/\S+$/.test(val) || !URL.canParse(val)) {
          errors.push(`${label}: \`${urlField}\` must be a valid http(s) URL (got "${String(val)}")`);
        }
      }
    }

    if (rec.variants !== undefined) {
      if (!Array.isArray(rec.variants) || rec.variants.length === 0) {
        errors.push(`${label}: \`variants\` must be a non-empty array when provided`);
      } else {
        rec.variants.forEach((v, idx) => validateVariant(v, label, idx, errors));
      }
    }

    validModels.push(rec as unknown as ModelCatalogEntry);
  });

  return {
    file: absPath,
    count: list.length,
    errors,
    models: validModels,
  };
}

function normalizeEntry(entry: ModelCatalogEntry): Record<string, unknown> {
  const ordered: Record<string, unknown> = {};
  for (const key of ENTRY_KEY_ORDER) {
    const val = entry[key];
    if (val !== undefined && val !== '') {
      ordered[key] = val;
    }
  }
  // Preserve any extra custom keys in alphabetical order
  for (const key of Object.keys(entry).sort()) {
    if (!(key in ordered)) {
      const val = (entry as unknown as Record<string, unknown>)[key];
      if (val !== undefined && val !== '') {
        ordered[key] = val;
      }
    }
  }
  return ordered;
}

export type SortMode = 'name' | 'date';

export function formatModelsYaml(models: ModelCatalogEntry[], sortBy: SortMode = 'name'): string {
  const sorted = [...models].sort((a, b) => {
    if (sortBy === 'date') {
      const da = a.date ?? '';
      const db = b.date ?? '';
      if (da !== db) return db.localeCompare(da);
    }
    return a.name.localeCompare(b.name);
  });

  const normalized = sorted.map(normalizeEntry);
  const doc = new Document({ models: normalized });
  const root = doc.contents;

  if (isMap(root)) {
    const modelsNode = root.get('models', true);
    if (isSeq(modelsNode)) {
      for (const item of modelsNode.items) {
        if (isMap(item)) {
          const inputs = item.get('inputs', true);
          if (isSeq(inputs)) inputs.flow = true;
          const outputs = item.get('outputs', true);
          if (isSeq(outputs)) outputs.flow = true;
          const variants = item.get('variants', true);
          if (isSeq(variants) && variants.items.every((v) => !isMap(v) && !isSeq(v))) {
            variants.flow = true;
          }
        }
      }
    }
  }

  const body = stringifyYaml(doc, {
    indent: 2,
    indentSeq: false,
    flowCollectionPadding: false,
    lineWidth: 120,
  });

  // Insert blank line between top-level model items for readability
  const spacedBody = body.replace(/\n(- name:)/g, '\n\n$1').replace(/^models:\n\n- name:/, 'models:\n- name:');
  return `${HEADER_COMMENT}\n${spacedBody}`;
}

export function registerModelsCommand(program: Command): void {
  const modelsCmd = program.command('models').description('Validate, format, and query notes/ai/model/models.yaml');

  modelsCmd
    .command('check')
    .description('Validate models.yaml schema and fields')
    .argument('[file]', 'Path to models.yaml', DEFAULT_MODELS_FILE)
    .action(async (file: string) => {
      const result = await loadAndValidateModels(file);
      if (result.errors.length > 0) {
        console.error(`❌ Invalid ${result.file} (${result.errors.length} error(s)):`);
        for (const err of result.errors) {
          console.error(`   - ${err}`);
        }
        process.exitCode = 1;
        return;
      }

      const byType = new Map<string, number>();
      for (const m of result.models) {
        byType.set(m.type, (byType.get(m.type) ?? 0) + 1);
      }
      const summary = Array.from(byType.entries())
        .sort((a, b) => b[1] - a[1])
        .map(([k, v]) => `${k}=${v}`)
        .join(', ');
      console.log(`✅ Validated ${result.count} models in ${result.file}`);
      console.log(`📊 Breakdown: ${summary}`);
    });

  modelsCmd
    .command('format')
    .alias('fmt')
    .description('Sort and format models.yaml (indentSeq: false, sorted by name by default)')
    .argument('[file]', 'Path to models.yaml', DEFAULT_MODELS_FILE)
    .option('--sort <field>', 'Sort order: name | date', 'name')
    .option('--check', 'Exit with code 1 if file is not formatted')
    .action(async (file: string, options: { sort: string; check?: boolean }) => {
      const sortBy: SortMode = options.sort === 'date' ? 'date' : 'name';
      const result = await loadAndValidateModels(file);
      if (result.errors.length > 0) {
        console.error(`❌ Refusing to format invalid ${result.file} (${result.errors.length} error(s)).`);
        for (const err of result.errors) {
          console.error(`   - ${err}`);
        }
        process.exitCode = 1;
        return;
      }

      const formatted = formatModelsYaml(result.models, sortBy);
      const current = await readFile(result.file, 'utf-8');
      if (options.check) {
        if (current !== formatted) {
          console.error(`❌ ${result.file} is not formatted (run \`notecli models format --sort ${sortBy}\`).`);
          process.exitCode = 1;
        } else {
          console.log(`✅ ${result.file} is properly formatted (${result.count} models, sort=${sortBy}).`);
        }
        return;
      }

      if (current === formatted) {
        console.log(`✅ Already formatted (${result.count} models, sort=${sortBy}).`);
        return;
      }

      await writeFile(result.file, formatted, 'utf-8');
      console.log(`✅ Formatted ${result.count} models in ${result.file} (sort=${sortBy}).`);
    });

  modelsCmd
    .command('list')
    .description('List models from models.yaml with optional filters')
    .argument('[file]', 'Path to models.yaml', DEFAULT_MODELS_FILE)
    .option('-f, --family <family>', 'Filter by model family')
    .option('-t, --type <type>', 'Filter by model type')
    .option('-a, --author <author>', 'Filter by author (case-insensitive substring)')
    .option('--open', 'Show only open-weight models')
    .option('--sort <field>', 'Sort order: name | date', 'name')
    .option('--json', 'Output as JSON')
    .action(
      async (
        file: string,
        options: { family?: string; type?: string; author?: string; open?: boolean; sort?: string; json?: boolean },
      ) => {
        const result = await loadAndValidateModels(file);
        if (result.errors.length > 0) {
          console.error(`❌ Validation failed with ${result.errors.length} error(s). Run \`notecli models check\`.`);
          process.exitCode = 1;
          return;
        }

        let items = [...result.models];
        if (options.family) {
          items = items.filter((m) => m.family === options.family);
        }
        if (options.type) {
          items = items.filter((m) => m.type === options.type);
        }
        if (options.author) {
          const q = options.author.toLowerCase();
          items = items.filter((m) => m.author.toLowerCase().includes(q));
        }
        if (options.open) {
          items = items.filter((m) => m.open === true);
        }

        if (options.sort === 'date') {
          items.sort((a, b) => (b.date ?? '').localeCompare(a.date ?? '') || a.name.localeCompare(b.name));
        } else {
          items.sort((a, b) => a.name.localeCompare(b.name));
        }

        if (options.json) {
          console.log(JSON.stringify(items, null, 2));
          return;
        }

        if (items.length === 0) {
          console.log('No models matched.');
          return;
        }

        for (const m of items) {
          const io = `${m.inputs.join(',')} -> ${m.outputs.join(',')}`;
          const openTag = m.open === undefined ? '-' : m.open ? 'open' : 'closed';
          console.log(
            `${(m.date ?? '-').padEnd(10)}  ${m.type.padEnd(9)}  ${openTag.padEnd(6)}  ${m.name.padEnd(32)}  ${m.author.padEnd(18)}  [${io}]`,
          );
        }
      },
    );
}
