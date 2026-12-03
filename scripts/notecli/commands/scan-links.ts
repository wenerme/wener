import { execSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { dirname, join, relative, resolve } from 'node:path';
import type { Command } from 'commander';
import Fuse from 'fuse.js';
import { globby } from 'globby';
import * as tldts from 'tldts';
import { findGitRoot } from '../context.ts';

export interface LinkRef {
  title: string;
  path: string;
  link?: string;
}

export interface LinkData {
  link: string;
  title: string;
  hostname?: string;
  path?: string;
  refs: LinkRef[];
}

export interface LinkMeta {
  total: number;
  refCount: number;
}

export interface ScanLinksOptions {
  repoRoot?: string;
  scanDirs: string[];
  outputFile: string;
  outputMetaFile: string;
  checkLocalFiles?: boolean;
}

const LINK_PATTERNS = [
  /\[([^\]]+)\]\(((?:https?:\/\/|\.\/|\/)[^\n\s)]+)\)/g,
  /\[([^\]]+)\]\[([^\]]*)\]/g,
  /https?:\/\/[^\s)]+/g,
  /<([^>]+)>/g,
];

function getGitTrackedFiles(cwd: string): string[] {
  try {
    const output = execSync('git ls-files', { cwd, encoding: 'utf-8' });
    return output
      .trim()
      .split('\n')
      .filter((line) => line.trim());
  } catch (error) {
    console.warn('⚠️  Could not get git tracked files:', error);
    return [];
  }
}

function resolveToGitRoot(relativePath: string, fromFile: string, gitRoot: string): string {
  const fromDir = dirname(resolve(gitRoot, fromFile));
  const cleanPath = relativePath.split('#')[0] ?? relativePath;
  const resolvedPath = resolve(fromDir, cleanPath);
  return relative(gitRoot, resolvedPath);
}

function findFuzzyMatches(
  missingFile: string,
  allFiles: string[],
  referencingFile: string,
  gitRoot: string,
): string[] {
  const resolvedMissingPath = resolveToGitRoot(missingFile, referencingFile, gitRoot);
  const filename = resolvedMissingPath.split('/').pop() || resolvedMissingPath;
  const basename = filename.replace(/\.md$/, '');

  const fuse = new Fuse(allFiles, {
    threshold: 0.4,
    includeScore: true,
  });

  const allResults = [
    ...fuse.search(resolvedMissingPath),
    ...fuse.search(filename),
    ...fuse.search(basename),
  ];

  const uniqueResults = new Map<string, number>();
  for (const result of allResults) {
    const score = result.score ?? 1;
    const prev = uniqueResults.get(result.item);
    if (prev === undefined || score < prev) {
      uniqueResults.set(result.item, score);
    }
  }

  return Array.from(uniqueResults.entries())
    .sort((a, b) => a[1] - b[1])
    .slice(0, 3)
    .map(([item]) => item);
}

function isRelativeMarkdownRef(linkPath: string): boolean {
  return (
    !linkPath.startsWith('http://') &&
    !linkPath.startsWith('https://') &&
    !linkPath.startsWith('mailto:') &&
    !linkPath.startsWith('#') &&
    (linkPath.endsWith('.md') || linkPath.includes('.md#'))
  );
}

function isValidLink(url: string): boolean {
  if (url.trim() !== url || !url) return false;

  if (/^https?:\/\/.*/.test(url) && URL.canParse(url)) {
    const res = tldts.parse(url);
    if (res.isIcann) return true;
    if (res.isPrivate) return false;
    return false;
  }

  if (/^[./].*[.]mdx?(?:#.*)?$/.test(url)) return true;
  if (/^#\S+$/.test(url)) return true;

  return false;
}

function getHostname(url: string): string | undefined {
  try {
    return new URL(url).hostname;
  } catch {
    return undefined;
  }
}

function getBaseUrl(url: string): string {
  try {
    const urlObj = new URL(url);
    urlObj.hash = '';
    return urlObj.toString();
  } catch {
    return url;
  }
}

function extractLinks(content: string): Array<{ url: string; title: string; isRelative: boolean }> {
  const links: Array<{ url: string; title: string; isRelative: boolean }> = [];

  const refDefs = new Map<string, string>();
  const refPattern = /^\[([^\]]+)\]:\s*(.+)$/gm;
  let match: RegExpExecArray | null;
  while ((match = refPattern.exec(content)) !== null) {
    refDefs.set(match[1], match[2].trim());
  }

  for (const pattern of LINK_PATTERNS) {
    pattern.lastIndex = 0;
    while ((match = pattern.exec(content)) !== null) {
      let url = '';
      let title = '';

      if (pattern === LINK_PATTERNS[0]) {
        title = match[1];
        url = match[2];
      } else if (pattern === LINK_PATTERNS[1]) {
        title = match[1];
        const ref = match[2] || match[1];
        url = refDefs.get(ref) || '';
      } else if (pattern === LINK_PATTERNS[2]) {
        url = match[0];
      } else if (pattern === LINK_PATTERNS[3]) {
        url = match[1];
      }

      if (url && isValidLink(url)) {
        links.push({ url, title, isRelative: isRelativeMarkdownRef(url) });
      }
    }
  }

  return links;
}

export async function scanLinks(options: ScanLinksOptions): Promise<LinkMeta> {
  const gitRoot = options.repoRoot ?? findGitRoot();
  console.log(`📁 Repo root: ${gitRoot}`);
  console.log(`🔍 Scanning directories: ${options.scanDirs.join(', ')}`);

  const globPatterns = options.scanDirs.map((dir) => `${dir}/**/*.md`);
  const files = await globby(globPatterns, {
    gitignore: true,
    cwd: gitRoot,
  });

  console.log(`📁 Found ${files.length} markdown files`);

  const linkMap = new Map<string, LinkData>();
  let totalRefs = 0;

  for (const file of files) {
    try {
      const content = await readFile(join(gitRoot, file), 'utf-8');
      const links = extractLinks(content);

      for (const { url, title: linkTitle, isRelative } of links) {
        const resolvedPath = isRelative ? resolveToGitRoot(url, file, gitRoot) : undefined;
        const baseUrl = isRelative ? resolvedPath || url : getBaseUrl(url);
        if (!baseUrl) continue;

        const hostname = isRelative ? undefined : getHostname(url);

        let linkData = linkMap.get(baseUrl);
        if (!linkData) {
          linkData = {
            link: baseUrl,
            title: linkTitle,
            hostname,
            path: resolvedPath,
            refs: [],
          };
          linkMap.set(baseUrl, linkData);
        } else if (!linkData.title && linkTitle) {
          linkData.title = linkTitle;
        }

        linkData.refs.push({
          title: file,
          path: file,
          link: url,
        });
        totalRefs++;
      }
    } catch (error) {
      console.warn(`⚠️  Error processing ${file}:`, error);
    }
  }

  if (options.checkLocalFiles !== false) {
    console.log('🔍 Checking for missing local markdown files...');
    const missingFilesMap = new Map<string, string[]>();

    for (const [, linkData] of linkMap) {
      if (linkData.path && !linkData.hostname) {
        const fullPath = join(gitRoot, linkData.path);
        if (!existsSync(fullPath)) {
          const refs = missingFilesMap.get(linkData.path) ?? [];
          for (const ref of linkData.refs) {
            refs.push(ref.path);
          }
          missingFilesMap.set(linkData.path, refs);
        }
      }
    }

    if (missingFilesMap.size > 0) {
      console.log(`❌ Missing local markdown files (${missingFilesMap.size}):`);
      const markdownFiles = getGitTrackedFiles(gitRoot).filter((f) => f.endsWith('.md'));

      for (const [missingFile, refFiles] of Array.from(missingFilesMap.entries()).sort()) {
        console.log(`   - ${missingFile}`);
        const uniqueRefs = [...new Set(refFiles)].sort();
        for (const refFile of uniqueRefs) {
          console.log(`     ↳ Referenced by: ${refFile}`);
        }

        const allMatches = new Set<string>();
        for (const refFile of uniqueRefs) {
          for (const match of findFuzzyMatches(missingFile, markdownFiles, refFile, gitRoot)) {
            allMatches.add(match);
          }
        }

        if (allMatches.size > 0) {
          console.log('     🔍 Possible matches:');
          for (const match of Array.from(allMatches).sort().slice(0, 3)) {
            console.log(`       - ${match}`);
          }
        }
      }
    } else {
      console.log('✅ All local markdown references are valid');
    }
  }

  const links = Array.from(linkMap.values()).sort((a, b) => {
    const aKey = a.hostname || a.path || a.link;
    const bKey = b.hostname || b.path || b.link;
    return aKey.localeCompare(bKey);
  });

  const meta: LinkMeta = {
    total: links.length,
    refCount: totalRefs,
  };

  const outLinks = resolve(gitRoot, options.outputFile);
  const outMeta = resolve(gitRoot, options.outputMetaFile);
  await mkdir(dirname(outLinks), { recursive: true });
  await mkdir(dirname(outMeta), { recursive: true });
  await writeFile(outLinks, JSON.stringify(links, null, 2), 'utf-8');
  await writeFile(outMeta, JSON.stringify(meta, null, 2), 'utf-8');

  console.log(`✅ Scan completed!`);
  console.log(`📊 Found ${meta.total} unique links with ${meta.refCount} total references`);
  console.log(`📄 Output written to:\n   - ${outLinks}\n   - ${outMeta}`);

  return meta;
}

export function registerScanLinksCommand(program: Command): void {
  program
    .command('scan-links')
    .description('Scan markdown files for links and check local markdown references')
    .option('-s, --scan-dir <dir...>', 'Directories to scan for markdown files', ['notes', 'story'])
    .option('-o, --output <file>', 'Output file for links.json', 'local/links.json')
    .option('-m, --output-meta <file>', 'Output file for links.meta.json', 'local/links.meta.json')
    .option('-c, --check', 'Check if referenced local markdown files exist', true)
    .option('--no-check', 'Disable checking for missing local markdown files')
    .action(async (options) => {
      const scanDirs = Array.isArray(options.scanDir)
        ? options.scanDir
        : options.scanDir
          ? [options.scanDir]
          : [];

      await scanLinks({
        scanDirs,
        outputFile: options.output,
        outputMetaFile: options.outputMeta,
        checkLocalFiles: options.check,
      });
    });
}
