import type { ThemeSetArgs } from 'claude-code'

import { makeColors } from './make-colors.js'

// What the theme template claude-desktop.json.tpl writes to
// ~/.local/state/theme/claude-desktop.json.
export type Dots = {
  name: string
  mode: string
  background: string
  foreground: string
  bright_foreground: string
  accent: string
  red: string
  green: string
  yellow: string
  magenta: string
}

const luma = (hex: string) => {
  const n = parseInt(hex.slice(1), 16)
  return ((n >> 16) * 299 + ((n >> 8) & 255) * 587 + (n & 255) * 114) / 1000
}

// The color k of the way from a to b (both #rrggbb).
const mix = (a: string, b: string, k: number) =>
  '#' +
  [1, 3, 5]
    .map(i => Math.round(parseInt(a.slice(i, i + 2), 16) * (1 - k) + parseInt(b.slice(i, i + 2), 16) * k))
    .map(v => v.toString(16).padStart(2, '0'))
    .join('')

// The app's look for a dots theme, in its one mode. The surfaces stay a few
// percent from the background, as the app wants; the words are the theme's
// strongest foreground. A theme whose colors the app would not paint (too
// little contrast for its own parts) gets the app's colors in the right mode.
// shortcut: everforest, gruvbox, miasma and rose-pine fall back today; give
// them anchors of their own if they matter.
export function look(d: Dots): { look: ThemeSetArgs; isPainted: boolean } {
  const mode = d.mode === 'light' ? 'light' : 'dark'
  const [darker, lighter] = [d.foreground, d.bright_foreground].sort((a, b) => luma(a) - luma(b))
  const text = mode === 'dark' ? lighter : darker
  const surfaces =
    mode === 'dark'
      ? { 'surface-1': mix(d.background, text, 0.03), 'surface-2': mix(d.background, text, 0.06), 'surface-3': mix(d.background, text, 0.09) }
      : { 'surface-1': mix(d.background, '#ffffff', 0.4), 'surface-2': mix(d.background, '#ffffff', 0.7), 'surface-3': mix(d.background, '#ffffff', 0.7) }
  try {
    const { theme, problems } = makeColors({
      label: `dots: ${d.name}`,
      only: mode,
      roles: { accent: d.accent, danger: d.red, success: d.green, warning: d.yellow, pro: d.magenta },
      [mode]: {
        gray: {
          anchors: {
            'surface-0': d.background,
            ...surfaces,
            'text-primary': text,
            'text-secondary': mix(text, d.background, 0.18),
            'text-muted': mix(text, d.background, 0.32),
          },
        },
      },
    })
    if (!problems.some(line => line.startsWith("Desktop won't paint"))) {
      return { look: { colors: theme }, isPainted: true }
    }
  } catch {
    // a color makeColors cannot use: same as one the app would not paint
  }
  return { look: { overrideColorScheme: mode }, isPainted: false }
}
