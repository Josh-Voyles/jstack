import { existsSync } from "node:fs";
import { join } from "node:path";

const scriptsDirectory = import.meta.dir;
const commanderPackagePath = join(
  scriptsDirectory,
  "node_modules",
  "commander",
  "package.json"
);

export function ensureDependenciesInstalled(): void {
  if (existsSync(commanderPackagePath)) {
    return;
  }

  throw new Error(
    `watch-pr dependencies are not installed in ${scriptsDirectory}. ` +
      `Run "bun install --frozen-lockfile" there explicitly if you want the bundled watcher, ` +
      `or use "gh pr view" / "gh pr checks" directly.`
  );
}
