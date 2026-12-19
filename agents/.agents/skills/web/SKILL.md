---
name: web
description: How I build web UI - what to reach for (Jinja2, plain JavaScript, Preact, React, Alpine, HTMX), components, shadcn style, Tailwind, and the states every screen needs. Use for any page, component, form or frontend work.
---

Existing project stack wins.

## What to reach for, in this order

1. **Jinja2, rendered on the server.** The default for every page.
2. **Plain JavaScript**, small and direct, for a little interaction (a toggle, a
   fetch, a filter). No library for what ten lines do.
3. **Preact, built by Vite**, mounted on the page, for a real interface (state,
   many interactions, live data). The rest of the page stays server-rendered.
4. **React** only when Preact truly cannot do it (a library that needs it).
5. **Alpine or HTMX** where one clearly fits. **Datastar** rarely.

No full SPA without a need for one.

## Components

- Organized and reusable: markup written twice becomes a component.
- Jinja: one macro or include per component, in `components/`; pages compose them.
- Preact: one component per file, props typed, no logic in the markup.
- A component owns its states and variants; pages do not restyle it from outside.

## Style

- shadcn is the style. Its library where it runs (Preact); elsewhere, the reference.
- Jinja: Basecoat UI, shadcn's look without React.
- Tailwind CSS. Design tokens (color, radius, spacing) in one place, light and dark.
- Patterns: <https://component.gallery/components/>.

## Design system, written down

A project with UI keeps its design as files, made before the first screen and
followed after. shadcn's theming is the reference for names and scale.

- `DESIGN.md` at the root: what the product should feel like, the type scale,
  the spacing rules, each component with its variants and states, do and don't.
- `design/tokens.json`: the values, in the W3C design tokens shape. The CSS
  variables are generated from it or copied from it, never invented in a component.

```json
{
  "color": {
    "background": { "$type": "color", "$value": "oklch(1 0 0)" },
    "foreground": { "$type": "color", "$value": "oklch(0.145 0 0)" },
    "primary": { "$type": "color", "$value": "oklch(0.205 0 0)" },
    "muted": { "$type": "color", "$value": "oklch(0.97 0 0)" },
    "border": { "$type": "color", "$value": "oklch(0.922 0 0)" },
    "destructive": { "$type": "color", "$value": "oklch(0.577 0.245 27.325)" }
  },
  "radius": { "md": { "$type": "dimension", "$value": "0.5rem" } },
  "space": { "unit": { "$type": "dimension", "$value": "0.25rem" } }
}
```

- Colors by role (`background`, `foreground`, `primary`, `muted`, `border`,
  `destructive`, each with its `-foreground`), light and dark. No raw hex in markup.
- Spacing on the 4 px scale, Tailwind's steps: 1, 2, 3, 4, 6, 8, 12, 16. Padding
  inside a component, gap between siblings, margin almost never.
- One radius, the others derived from it. Type: few sizes, each with its line height.
- New value needed → add the token first, then use it.

## Every screen

- Four states, designed together: loading, empty, error (with a way to retry), success.
- Forms: label on every field, the error next to the field, the submit disabled
  while sending, nothing lost on a failed submit.
- Accessibility: semantic elements (`button`, `nav`, `label`), keyboard reaches
  and operates everything, visible focus, text contrast, `alt` on images.
- Server owns validation and authorization; the client only helps.
