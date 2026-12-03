import type { Command } from 'commander';
import { registerLintCommand } from './lint.ts';
import { registerModelsCommand } from './models.ts';
import { registerScanLinksCommand } from './scan-links.ts';

export function registerCommands(program: Command): void {
  registerLintCommand(program);
  registerModelsCommand(program);
  registerScanLinksCommand(program);
}
