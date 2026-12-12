// node check-looks.mjs <themes folder>: the Claude desktop look of every dots
// theme. Fails when one the app would paint before no longer paints.
import fs from 'node:fs'

import { look } from './hooks/look.ts'

// The app finds too little contrast in these for its own parts (see look.ts).
const unpainted = new Set(['everforest', 'gruvbox', 'miasma', 'rose-pine'])

const dir = process.argv[2]
let bad = 0
for (const name of fs.readdirSync(dir).filter(n => n !== 'templates')) {
  const dots = { name }
  for (const line of fs.readFileSync(`${dir}/${name}/colors.toml`, 'utf8').split('\n')) {
    const m = line.match(/^([a-z0-9_]+)\s*=\s*"([^"]*)"/)
    if (m) dots[m[1]] = m[2]
  }
  if (!look(dots).isPainted && !unpainted.has(name)) {
    console.log(`${name}: the app would not paint its look`)
    bad = 1
  }
}
process.exit(bad)
