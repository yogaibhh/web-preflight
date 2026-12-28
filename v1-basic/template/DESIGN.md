---
version: alpha
name: starter
status: starter
description: Neutral starting point without a brand. Black, white, and gray, the device's own font. Replace it with the app's own style before building the first screen.
source: File structure follows the DESIGN.md format from VoltAgent/awesome-design-md (MIT).

colors:
  primary: "#1F2328"
  on-primary: "#FFFFFF"
  primary-hover: "#3A4048"
  primary-soft: "#ECEEF0"
  primary-line: "#C9CED4"
  ink: "#1F2328"
  body: "#444B54"
  mute: "#5E6670"
  canvas: "#FFFFFF"
  canvas-soft: "#F5F6F7"
  border: "#DADEE2"
  field-border: "#7E8791"
  info: "#1F5FAD"
  info-bg: "#E8F0FB"
  warning: "#8A5A00"
  warning-bg: "#FFF4DB"
  negative: "#B42318"
  negative-bg: "#FDECEA"
  positive: "#1B6B3A"
  positive-bg: "#E6F4EA"

typography:
  font-family: system-ui, "Segoe UI", Roboto, sans-serif
  display: { fontSize: 28px, fontWeight: 700, lineHeight: 36px }
  title: { fontSize: 20px, fontWeight: 600, lineHeight: 28px }
  body: { fontSize: 16px, fontWeight: 400, lineHeight: 24px }
  body-sm: { fontSize: 14px, fontWeight: 400, lineHeight: 20px }
  button: { fontSize: 16px, fontWeight: 600, lineHeight: 24px }

rounded: { sm: 6px, md: 8px, lg: 12px }

spacing: { xs: 4px, sm: 8px, md: 12px, lg: 16px, xl: 24px, 2xl: 32px, 3xl: 48px }

breakpoints: { phone: 360px, tablet: 768px, desktop: 1024px, wide: 1280px }
---

## First: replace this starter

While `status: starter` is at the top, this app has no style of its own yet.
Before the first screen, the agent answers these with the owner, writes the
answers below, updates the values above, and removes the `status` line and this
section.

1. **Who uses it, where, on what?** For example: field officers, outdoors, on
   cheap Android phones.
2. **What is the one thing people should remember?** One idea that comes from
   what the app does. Not "modern and clean".
3. **Brand:** is there a logo, color, or font that must be used?
4. **Colors:** one main color, and what each other color means.
5. **Type:** one font family, with a reason it fits. Self-host it.
6. **Light, dark, or both?** If both, add a dark value for every color.

A filled-in example, for a public service app:
https://github.com/yogaibhh/vibecode-ready2prod/blob/main/examples/DESIGN-public-service.md
Do not copy its colors. They belong to that app.

## Rules that stay, whatever the style

**Color**

- Text has a contrast of at least 4.5:1 with its background, field borders and
  icons at least 3:1. The pairs above pass. Check again after every change.
- Status always uses words too, never color alone.
- The main color is for main actions and the active item, not for decoration.

**Type**

- At most three sizes on one phone screen. Nothing below 12px, and 16px for text
  people have to read.
- Numbers in tables use `font-variant-numeric: tabular-nums`.

**Layout**

- Spacing in multiples of 4px.
- Desktop is not a stretched phone layout. Rearrange it.
- Touch targets at least 44x44px.
- Check at 390px and 1366px before saying it is done.

**Components**

- One main button per screen. Actions that cannot be undone ask first.
- Labels above fields, never a placeholder as the label. Error messages below
  the field, with a sentence that says how to fix it.
- Empty state: one sentence about what happened and one action.
- Loading: a skeleton in the shape of the content.
- Tables turn into a list on phones.

**Motion**

- Only to show what changed: 150-250ms, ease-out. Respect
  `prefers-reduced-motion`. Built-in CSS, no animation library.

**Words**

- Short labels that say what happens: "Save", "Send report".
- Show names, not codes (the agency name, not `agency_id`).
- Do not draw a logo or an official emblem. Use the file the owner provides.
