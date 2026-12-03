#!/usr/bin/env tsx

import { Command } from 'commander';
import { registerCommands } from './commands/index.ts';
import { createContext } from './context.ts';

export function createProgram(): Command {
  const program = new Command();

  program
    .name('notecli')
    .description("Wener's note management CLI")
    .version('1.0.0');

  registerCommands(program);

  program
    .command('info')
    .description('Show detected note repository and site build directories')
    .option('--site-dir <dir>', 'Override site build repository directory')
    .action((options: { siteDir?: string }) => {
      const ctx = createContext({ siteDir: options.siteDir });
      console.log(`repoRoot: ${ctx.repoRoot}`);
      console.log(`siteDir:  ${ctx.siteDir ?? '(not found; set NOTE_SITE_DIR or --site-dir)'}`);
    });

  return program;
}

async function main(): Promise<void> {
  const program = createProgram();
  await program.parseAsync(process.argv);
}

main().catch((error) => {
  console.error('❌ Error:', error);
  process.exit(1);
});
