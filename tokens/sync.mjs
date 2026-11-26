// Copies the Playlog tokens and icon data from playlogDS (the source of truth) into tokens/.
// Usage: node tokens/sync.mjs [path-to-playlogDS]   (default: ../playlogDS next to this repo)
// Records the playlogDS commit in tokens/SOURCE.json so every mobile release can say which tokens it uses.
// Then run `npm run tokens:build`.
import { copyFileSync, writeFileSync, existsSync } from "node:fs"
import { execFileSync } from "node:child_process"
import { dirname, join, resolve } from "node:path"
import { fileURLToPath } from "node:url"

const here = dirname(fileURLToPath(import.meta.url))
const source = resolve(process.argv[2] ?? join(here, "..", "..", "playlogDS"))
const files = {
  "packages/tokens/tokens.json": "tokens.json",
  "packages/tokens/icons/icon-data.ts": "icon-data.ts",
  "packages/tokens/icons/extra-icons.ts": "extra-icons.ts",
}

for (const from of Object.keys(files)) {
  if (!existsSync(join(source, from))) {
    console.error(`tokens:sync: ${join(source, from)} not found. Pass the playlogDS path as the first argument.`)
    process.exit(1)
  }
}

const git = (...args) => execFileSync("git", ["-C", source, ...args], { encoding: "utf8" }).trim()
let commit = null
let dirty = false
try {
  commit = git("rev-parse", "HEAD")
  dirty = git("status", "--porcelain", "--", "packages/tokens") !== ""
} catch {
  console.warn("tokens:sync: playlogDS is not a git checkout; SOURCE.json will have no commit.")
}
if (dirty) {
  console.warn("tokens:sync: warning: playlogDS has uncommitted changes in packages/tokens. Commit them there first so SOURCE.json points at the real values.")
}

for (const [from, to] of Object.entries(files)) copyFileSync(join(source, from), join(here, to))
writeFileSync(
  join(here, "SOURCE.json"),
  JSON.stringify({ repo: "playlogDS", commit, uncommittedChanges: dirty, files: Object.keys(files) }, null, 2) + "\n",
)
console.log(`tokens:sync: copied ${Object.values(files).join(", ")} from playlogDS${commit ? ` @ ${commit.slice(0, 7)}` : ""}`)
