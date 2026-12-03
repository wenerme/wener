import { existsSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';

export interface NoteCliContext {
  readonly repoRoot: string;
  readonly siteDir?: string;
}

export function findGitRoot(startPath: string = process.cwd()): string {
  let currentPath = resolve(startPath);

  while (currentPath !== dirname(currentPath)) {
    if (existsSync(join(currentPath, '.git'))) {
      return currentPath;
    }
    currentPath = dirname(currentPath);
  }

  return resolve(startPath);
}

export function resolveSiteDir(repoRoot: string, explicit?: string): string | undefined {
  const candidates = [
    explicit,
    process.env.NOTE_SITE_DIR,
    resolve(repoRoot, '../wenertech/wener-site'),
    resolve(repoRoot, '../wener-site'),
  ].filter((v): v is string => Boolean(v));

  for (const dir of candidates) {
    const abs = resolve(dir);
    if (existsSync(abs)) {
      return abs;
    }
  }
  return undefined;
}

export function createContext(options: { cwd?: string; siteDir?: string } = {}): NoteCliContext {
  const repoRoot = findGitRoot(options.cwd ?? process.cwd());
  return {
    repoRoot,
    siteDir: resolveSiteDir(repoRoot, options.siteDir),
  };
}
