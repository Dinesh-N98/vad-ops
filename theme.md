# UI Design System & Color Architecture

This document is the source of truth for the product's color tokens, theme
behavior, and core interaction-state colors. Use semantic tokens in components
instead of hard-coding palette values.

## 1. Color token architecture

### Brand palette

| Name | Hex | Role |
|---|---|---|
| Deep Midnight Blue | `#0B1120` | Default dark canvas and dark-theme text on bright controls |
| Dark Slate / Charcoal | `#1E293B` | Dark-theme cards, elevated surfaces, and strong text in light mode |
| Soft Off-White | `#F1F5F9` | Dark-theme primary text and light-theme soft canvas |
| Electric Blue | `#3B82F6` | Primary action, information, and focus accent |
| Emerald Green | `#10B981` | Success and positive state |
| Soft Red | `#F87171` | Error and destructive state |
| Accessible Amber | `#F59E0B` | Warning state |

### Surface and typography mapping

| Token | Dark mode (default) | Light mode | Usage |
|---|---|---|---|
| `--bg-primary` | `#0B1120` | `#F1F5F9` | App/page canvas |
| `--bg-secondary` | `#1E293B` | `#FFFFFF` | Cards, modals, panels, and sidebars |
| `--bg-tertiary` | `#29364A` | `#E2E8F0` | Inputs, dropdowns, selected and hovered surfaces |
| `--text-primary` | `#F1F5F9` | `#0B1120` | Headings and primary content |
| `--text-secondary` | `#CBD5E1` | `#1E293B` | Supporting text, labels, and metadata |
| `--border-subtle` | `#334155` | `#CBD5E1` | Dividers, control outlines, and low-emphasis boundaries |

Keep the visual hierarchy consistent: primary canvas → secondary surface →
tertiary control/interaction surface. Do not use the tertiary surface as the
default card background. For text on a surface, use the semantic text tokens
rather than assuming every theme background has the same contrast.

## 2. Interactive and action components

Hex values below are the resolved values for each theme. Hover and active
colors must remain distinct from the resting state; disabled controls should
also have a non-color cue such as a disabled cursor or reduced emphasis.

| Token | Dark mode | Light mode | State / usage |
|---|---|---|---|
| `--btn-primary-bg` | `#3B82F6` | `#3B82F6` | Primary button background |
| `--btn-primary-text` | `#0B1120` | `#0B1120` | Primary button label; dark text preserves AA contrast |
| `--btn-primary-hover` | `#2563EB` | `#2563EB` | Primary button hover |
| `--btn-primary-active` | `#1D4ED8` | `#1D4ED8` | Primary button pressed |
| `--btn-primary-disabled-bg` | `#334155` | `#CBD5E1` | Primary button disabled background |
| `--btn-primary-disabled-text` | `#94A3B8` | `#64748B` | Primary button disabled label |
| `--btn-secondary-bg` | `#1E293B` | `#FFFFFF` | Secondary button background |
| `--btn-secondary-text` | `#F1F5F9` | `#0B1120` | Secondary button label |
| `--btn-secondary-border` | `#475569` | `#94A3B8` | Secondary button outline |
| `--btn-secondary-hover` | `#29364A` | `#E2E8F0` | Secondary button hover |
| `--btn-secondary-active` | `#334155` | `#CBD5E1` | Secondary button pressed |
| `--btn-secondary-disabled-bg` | `#1E293B` | `#E2E8F0` | Secondary button disabled background |
| `--btn-secondary-disabled-text` | `#64748B` | `#64748B` | Secondary button disabled label |
| `--accent-primary` | `#3B82F6` | `#1D4ED8` | Accent for links and text/icon emphasis; darker light-theme value keeps contrast on light surfaces |
| `--focus-ring` | `#60A5FA` | `#1D4ED8` | Visible keyboard focus indicator; provide at least 2px thickness and offset |

### Theme toggle switch

The toggle indicates the **currently selected theme**. The active icon is the
icon for that theme. Provide an accessible name and expose the checked/pressed
state to assistive technology; do not rely on color alone.

| Token | Dark mode selected | Light mode selected |
|---|---|---|
| `--toggle-track-bg` | `#3B82F6` | `#CBD5E1` |
| `--toggle-thumb-bg` | `#0B1120` | `#FFFFFF` |
| `--toggle-active-icon` | `#F1F5F9` | `#F59E0B` |
| `--toggle-border` | `#60A5FA` | `#64748B` |

## 3. Semantic and status colors

Use semantic tokens for alerts, badges, inline validation, and status icons.
Tint backgrounds are intentionally subtle; pair them with the listed text and
border colors. For small text on a tint, the semantic text token—not the
bright brand color—is the foreground.

| State | Token | Dark mode | Light mode |
|---|---|---|---|
| Success | `--success-bg` | `#123B34` | `#D1FAE5` |
|  | `--success-border` | `#10B981` | `#059669` |
|  | `--success-text` | `#6EE7B7` | `#065F46` |
| Danger / error | `--danger-bg` | `#44252D` | `#FEE2E2` |
|  | `--danger-border` | `#F87171` | `#DC2626` |
|  | `--danger-text` | `#FCA5A5` | `#991B1B` |
| Info / active | `--info-bg` | `#172F55` | `#DBEAFE` |
|  | `--info-border` | `#3B82F6` | `#2563EB` |
|  | `--info-text` | `#93C5FD` | `#1E40AF` |
| Warning | `--warning-bg` | `#453416` | `#FEF3C7` |
|  | `--warning-border` | `#F59E0B` | `#B45309` |
|  | `--warning-text` | `#FCD34D` | `#78350F` |

Use the success/danger/info/warning border token for outlines and the
corresponding background and text tokens together. For a solid semantic button
or badge, use the state border/color as its fill only after checking the
foreground contrast for that specific component.

## 4. CSS custom properties

The `:root` values are the light-theme fallback. Dark mode is the product
default: initialize the document root with `data-theme="dark"` (for example,
`<html data-theme="dark">`). Remove or change the attribute when the user selects
light mode. Keep token names semantic so component styles remain theme-agnostic.

```css
:root {
  color-scheme: light;

  --bg-primary: #F1F5F9;
  --bg-secondary: #FFFFFF;
  --bg-tertiary: #E2E8F0;
  --text-primary: #0B1120;
  --text-secondary: #1E293B;
  --border-subtle: #CBD5E1;

  --btn-primary-bg: #3B82F6;
  --btn-primary-text: #0B1120;
  --btn-primary-hover: #2563EB;
  --btn-primary-active: #1D4ED8;
  --btn-primary-disabled-bg: #CBD5E1;
  --btn-primary-disabled-text: #64748B;

  --btn-secondary-bg: #FFFFFF;
  --btn-secondary-text: #0B1120;
  --btn-secondary-border: #94A3B8;
  --btn-secondary-hover: #E2E8F0;
  --btn-secondary-active: #CBD5E1;
  --btn-secondary-disabled-bg: #E2E8F0;
  --btn-secondary-disabled-text: #64748B;

  --accent-primary: #1D4ED8;
  --focus-ring: #1D4ED8;

  --toggle-track-bg: #CBD5E1;
  --toggle-thumb-bg: #FFFFFF;
  --toggle-active-icon: #F59E0B;
  --toggle-border: #64748B;

  --success-bg: #D1FAE5;
  --success-border: #059669;
  --success-text: #065F46;
  --danger-bg: #FEE2E2;
  --danger-border: #DC2626;
  --danger-text: #991B1B;
  --info-bg: #DBEAFE;
  --info-border: #2563EB;
  --info-text: #1E40AF;
  --warning-bg: #FEF3C7;
  --warning-border: #B45309;
  --warning-text: #78350F;
}

[data-theme="dark"] {
  color-scheme: dark;

  --bg-primary: #0B1120;
  --bg-secondary: #1E293B;
  --bg-tertiary: #29364A;
  --text-primary: #F1F5F9;
  --text-secondary: #CBD5E1;
  --border-subtle: #334155;

  --btn-primary-bg: #3B82F6;
  --btn-primary-text: #0B1120;
  --btn-primary-hover: #2563EB;
  --btn-primary-active: #1D4ED8;
  --btn-primary-disabled-bg: #334155;
  --btn-primary-disabled-text: #94A3B8;

  --btn-secondary-bg: #1E293B;
  --btn-secondary-text: #F1F5F9;
  --btn-secondary-border: #475569;
  --btn-secondary-hover: #29364A;
  --btn-secondary-active: #334155;
  --btn-secondary-disabled-bg: #1E293B;
  --btn-secondary-disabled-text: #64748B;

  --accent-primary: #3B82F6;
  --focus-ring: #60A5FA;

  --toggle-track-bg: #3B82F6;
  --toggle-thumb-bg: #0B1120;
  --toggle-active-icon: #F1F5F9;
  --toggle-border: #60A5FA;

  --success-bg: #123B34;
  --success-border: #10B981;
  --success-text: #6EE7B7;
  --danger-bg: #44252D;
  --danger-border: #F87171;
  --danger-text: #FCA5A5;
  --info-bg: #172F55;
  --info-border: #3B82F6;
  --info-text: #93C5FD;
  --warning-bg: #453416;
  --warning-border: #F59E0B;
  --warning-text: #FCD34D;
}
```

## 5. Accessibility and contrast

- Meet **WCAG 2.2 AA** contrast: at least **4.5:1** for normal text and **3:1**
  for large text (18pt regular or 14pt bold) and meaningful non-text UI
  boundaries/indicators.
- `#0B1120` text on `#3B82F6` is approximately **5.1:1**, so it is used for
  primary button labels. White text on Electric Blue is only about **3.7:1**;
  do not use it for normal-size button text.
- `#0B1120` text on `#10B981` is approximately **7.4:1**. White on Emerald
  Green is below AA for normal text. Use the paired semantic text tokens for
  status labels rather than white or the bright status color by default.
- For light-theme inline accent text, use `--accent-primary` (`#1D4ED8`) rather
  than Electric Blue (`#3B82F6`) on pale backgrounds. Electric Blue remains
  suitable for filled actions with the specified dark label.
- Check actual foreground/background pairs after opacity, overlays, gradients,
  and hover/disabled styles are applied. Disabled controls are exempt from the
  WCAG text contrast minimum, but must remain identifiable and understandable.
- Never communicate state by color alone: add text, icons, shape, or another
  perceivable cue. Keep keyboard focus visible and unobscured.

## 6. Financial & Identifier Typography

Use **JetBrains Mono** with tabular numerals for financial and identifier
values. This font's distinct numeric glyphs, together with aligned columns,
make values such as `0` and `8` easier to distinguish and compare.

Apply the typography to:

- All LKR monetary amounts, including salaries, allowances, OT, Supply
  Overhead, Sub-contractor Commission, Retention, SSCL, VAT, Site Expenses,
  carried-forward balances, daily cash float, profits, and Overpayment Surplus.
- Rates, percentages, and deduction values.
- NIC numbers, invoice numbers, and site/reference codes.

Right-align numeric table columns with `text-right` so decimal places and
totals align vertically. Apply the reusable `num-tabular` class (or the
equivalent `font-mono tabular-nums` utilities) to these values. Do not apply
the monospace face globally: body copy, navigation, labels, and headings stay
on the existing UI sans-serif font.

### Loading JetBrains Mono in Next.js

Load the font with `next/font/google` and expose its CSS variable on the root
HTML element:

```tsx
import { JetBrains_Mono } from "next/font/google";

const jetbrainsMono = JetBrains_Mono({
  subsets: ["latin"],
  weight: ["400", "500", "600", "700"],
  variable: "--font-jetbrains-mono",
});

export default function RootLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en" data-theme="dark" className={`${jetbrainsMono.variable}`}>
      <body>{children}</body>
    </html>
  );
}
```

### Mapping the font in `globals.css`

For Tailwind CSS v4, map the font token with `@theme inline` and define the
reusable numeric helper in the application stylesheet:

```css
@theme inline {
  --font-mono: var(--font-jetbrains-mono), ui-monospace, monospace;
}

.num-tabular {
  font-family: var(--font-mono);
  font-variant-numeric: tabular-nums;
}
```

For Tailwind CSS v3, use the same `--font-mono` value in `:root` in
`globals.css`, then expose it through the Tailwind configuration:

```css
:root {
  --font-mono: var(--font-jetbrains-mono), ui-monospace, monospace;
}

.num-tabular {
  font-family: var(--font-mono);
  font-variant-numeric: tabular-nums;
}
```

```ts
theme: {
  extend: {
    fontFamily: {
      mono: ["var(--font-jetbrains-mono)", "ui-monospace", "monospace"],
    },
  },
}
```

Use the configuration pattern matching the Tailwind version installed when
scaffolding the application: `@theme inline` for v4 or
`theme.extend.fontFamily` for v3. Do not combine the two configurations unless
the project intentionally enables Tailwind compatibility mode.
