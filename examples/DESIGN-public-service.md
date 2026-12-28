---
version: alpha
name: public-service-green
description: Visual style for a local government public service app (example theme, feel free to change the colors). One dark green as the brand color, white and green-gray surfaces, an easy-to-read sans font, rounded cards, little text. Made for a PWA opened more often on phones than laptops, plus a staff dashboard on desktop.
source: File structure follows the DESIGN.md format from VoltAgent/awesome-design-md (MIT), adapted from its style analysis of Wise. Colors, sizes, and rules below were replaced for a public service app.

colors:
  primary: "#1B5E37"
  on-primary: "#FFFFFF"
  primary-hover: "#154A2B"
  primary-soft: "#E6F2EA"
  primary-line: "#B8D9C3"
  accent: "#E0B83A"
  on-accent: "#13201A"
  ink: "#13201A"
  body: "#3F4A44"
  mute: "#5C6660"
  canvas: "#FFFFFF"
  canvas-soft: "#F3F6F4"
  border: "#D9E0DB"
  info: "#1F5FAD"
  info-bg: "#E8F0FB"
  warning: "#8A5A00"
  warning-bg: "#FFF4DB"
  negative: "#B42318"
  negative-bg: "#FDECEA"
  positive: "#145C32"
  positive-bg: "#E3F4E8"

typography:
  font-family: Inter, "Segoe UI", Roboto, system-ui, sans-serif
  numbers: '"Inter", system-ui, sans-serif; font-variant-numeric: tabular-nums'
  display:
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.4px
  title:
    fontSize: 20px
    fontWeight: 600
    lineHeight: 28px
  subtitle:
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
  body:
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
  body-sm:
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
  caption:
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
  stat:
    fontSize: 32px
    fontWeight: 700
    lineHeight: 40px
  button:
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px

rounded:
  sm: 8px
  md: 12px
  lg: 16px
  pill: 9999px

spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  2xl: 32px
  3xl: 48px

breakpoints:
  phone: 360px
  tablet: 768px
  desktop: 1024px
  wide: 1280px

components:
  top-bar:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    height: 56px
  bottom-nav-phone:
    backgroundColor: "{colors.canvas}"
    activeColor: "{colors.primary}"
    inactiveColor: "{colors.mute}"
    height: 64px
    maxItems: 5
  sidebar-desktop:
    backgroundColor: "{colors.canvas}"
    activeBackground: "{colors.primary-soft}"
    activeText: "{colors.primary}"
    width: 248px
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    hoverBackground: "{colors.primary-hover}"
    rounded: "{rounded.md}"
    minHeight: 44px
    padding: "{spacing.md} {spacing.xl}"
  button-secondary:
    backgroundColor: "{colors.primary-soft}"
    textColor: "{colors.primary}"
    rounded: "{rounded.md}"
    minHeight: 44px
  button-ghost:
    backgroundColor: transparent
    textColor: "{colors.primary}"
    borderColor: "{colors.primary-line}"
    rounded: "{rounded.md}"
    minHeight: 44px
  button-danger:
    backgroundColor: "{colors.negative}"
    textColor: "#FFFFFF"
    rounded: "{rounded.md}"
    minHeight: 44px
  text-input:
    backgroundColor: "{colors.canvas}"
    textColor: "{colors.ink}"
    borderColor: "{colors.border}"
    focusBorder: "{colors.primary}"
    rounded: "{rounded.sm}"
    minHeight: 44px
  card:
    backgroundColor: "{colors.canvas}"
    borderColor: "{colors.border}"
    rounded: "{rounded.lg}"
    padding: "{spacing.lg}"
  stat-tile:
    backgroundColor: "{colors.canvas}"
    labelColor: "{colors.mute}"
    valueColor: "{colors.ink}"
    typography: "{typography.stat}"
    rounded: "{rounded.lg}"
  table:
    headerBackground: "{colors.canvas-soft}"
    headerText: "{colors.body}"
    rowBorder: "{colors.border}"
    rowHover: "{colors.canvas-soft}"
  badge-status:
    rounded: "{rounded.pill}"
    typography: "{typography.caption}"
    padding: "{spacing.xs} {spacing.md}"
    variants:
      submitted: { backgroundColor: "{colors.info-bg}", textColor: "{colors.info}" }
      in-progress: { backgroundColor: "{colors.warning-bg}", textColor: "{colors.warning}" }
      done: { backgroundColor: "{colors.positive-bg}", textColor: "{colors.positive}" }
      rejected: { backgroundColor: "{colors.negative-bg}", textColor: "{colors.negative}" }
---

## Overview

A government app used by two kinds of people: residents or field officers on
phones, and agency staff on office laptops. It should feel calm, clear, and
quick to understand. One brand color (dark green `#1B5E37`), the rest white
and green-gray. Golden yellow (`accent`) is only for small highlights, such as
a "new" marker or one key number, never for the main button.

## Colors

- **Brand:** `primary` for the top bar, main buttons, links, and the active menu
  item. `primary-soft` for the active item background and secondary buttons.
- **Surfaces:** white `canvas` for cards and forms, `canvas-soft` for the page
  background and table headers.
- **Text:** `ink` for headings and numbers, `body` for paragraphs, `mute` for
  labels and small notes.
- **Status:** blue (`info`) submitted, dark orange (`warning`) in progress,
  green (`positive`) done, red (`negative`) rejected or error. Status always
  uses text too, never color alone.
- Every text and background pair above passes WCAG AA contrast (at least
  4.5:1). Do not lower contrast to look "softer".

## Type

- Inter, falling back to Segoe UI on Windows and Roboto on Android.
- Numbers in dashboards and tables use `tabular-nums` so columns line up.
- At most three sizes on one phone screen. Never use text below 12px.

## Layout

- Spacing grid in multiples of 4px.
- **Phone (360-767px):** one column, 56px top bar, 64px bottom navigation with
  at most 5 items, full-width main button below the form.
- **Tablet (768-1023px):** two card columns, bottom navigation still allowed.
- **Desktop (1024px and up):** 248px left sidebar, content at most 1280px,
  dashboards use a 4-column stat card grid, then a table or chart.
- Desktop is not a stretched phone layout. Rearrange it into
  sidebar + grid.
- Touch targets at least 44x44px.

## Shape and depth

- Corners: 8px inputs, 12px buttons, 16px cards, pill for badges.
- Light shadow only (`0 1px 2px rgba(19,32,26,0.06)`) for cards. Modals may use
  `0 8px 24px rgba(19,32,26,0.16)`.
- Prefer a 1px `border` line over heavy shadows.

## Components

- **Buttons:** one main button per screen. Dangerous actions (delete, reject)
  use `button-danger` and always ask for confirmation.
- **Forms:** labels above inputs, never placeholders as labels. Error messages
  below the input, in `negative`, with a sentence that says how to fix it.
- **Stat cards:** small label on top (`mute`), big number (`stat`), then the
  change from the previous period if there is one.
- **Tables:** on phones they turn into a list of cards. Action column on the
  far right.
- **Empty state:** one sentence about what happened + one action button.
- **Loading:** skeletons, not a spinner in the middle of an empty screen.

## Motion

Only as needed: 150-250ms, ease-out, for opening and closing panels, modals,
and status changes. Respect `prefers-reduced-motion`. Write it with built-in
browser features (CSS transitions, `@starting-style`, View Transitions) as
Modern Web Guidance describes, with no animation library. Use the same
durations and easing on every screen.

## Do

- Write short labels. Example labels from the original Indonesian app:
  "Ajukan" (Submit), "Simpan" (Save), "Lihat detail" (View details).
- Use the date, time, and currency format of your users. Example from the
  original app: "27 Des 2026", "14.30 WIB", "Rp 1.250.000".
- Show names, not codes (the agency name, not `agency_id`).
- Check the layout at 390px and 1366px before saying it is done.

## Don't

- Do not add a second brand color, gradients, or glassmorphism.
- Do not put long explanations above a form. One sentence if needed.
- Do not draw your own logo or official emblem. If you need an official
  logo, use the file the client provides.
- Do not show status with color alone.
