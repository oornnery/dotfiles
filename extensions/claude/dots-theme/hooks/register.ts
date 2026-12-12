import type { Register } from 'claude-code'

import { look, type Dots } from './look.ts'

// How often the theme file is read again, to follow `theme` while a session is open.
const POLL_MS = 3000

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const home = await $.env.get('HOME')
    const file = `${(await $.env.get('XDG_STATE_HOME')) ?? `${home}/.local/state`}/theme/claude-desktop.json`
    let seen = ''

    const follow = async () => {
      let text: string
      try {
        text = await $.fs.read(file)
      } catch {
        return // no dots theme here yet: the app keeps its own look
      }
      if (text === seen) {
        return
      }
      let dots: Dots
      try {
        dots = JSON.parse(text)
      } catch {
        return // read while `theme` was writing it: the next read gets it whole
      }
      seen = text
      const { look: set, isPainted } = look(dots)
      const result = await $.theme.set(set)
      if (!isPainted) {
        $.ui.status(`dots-theme: the app would not paint ${dots.name}; its own colors, ${dots.mode}`)
      } else if (!result.isDrawn) {
        $.ui.status(`dots-theme: ${result.reason}`)
      } else {
        $.ui.status(undefined)
      }
    }

    await follow()
    $.clock.every(POLL_MS, follow)
    return next(e)
  })
}
