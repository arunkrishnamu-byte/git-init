# Claude Design System — EEE Lights Investor Documents

A token-first design system for the EEE Lights investor pack. It is tuned for
institutional-investor reading: quiet grounds, disciplined tables, one warm
accent used sparingly, and typography that carries hierarchy without decoration.

## Principles

1. **Evidence over ornament.** The accent colour marks navigation and emphasis,
   never persuasion. Semantic colour (good / warning / critical) is reserved for
   the monitoring and risk framework and is never used decoratively.
2. **Numbers are typography.** Every figure column uses tabular numerals and
   right alignment; totals rows are visually closed.
3. **Both themes are first-class.** Tokens are redefined for dark mode — never
   naively inverted — and the viewer's explicit toggle (`data-theme`) always
   wins over the OS preference.
4. **Print is a target.** The documents are built to survive a monochrome
   committee print: hierarchy holds without colour.

## Colour tokens

| Token | Light | Dark | Role |
|---|---|---|---|
| `--paper` | `#FAF9F5` | `#262624` | Page ground (ivory / graphite) |
| `--panel` | `#F0EEE6` | `#30302E` | Panels, table heads (cloud) |
| `--panel-2` | `#E9E6DB` | `#3A3936` | Deeper panel, neutral chips |
| `--line` | `#DDD8CB` | `#4A4842` | Hairlines, table rules |
| `--ink` | `#141413` | `#F0EEE6` | Primary text |
| `--muted` | `#6B675F` | `#B8B2A7` | Secondary text (warm grey) |
| `--faint` | `#8F8A80` | `#948E83` | Captions, footers |
| `--accent` | `#C6613F` | `#E08B66` | Crail — rules, eyebrows, flow nodes |
| `--accent-ink` | `#A34E31` | `#E39B7B` | Accent as text (AA on grounds) |
| `--accent-wash` | `#F3E3DA` | `#453630` | Accent tint ground |
| `--good` | `#4E7A57` | `#7FAF88` | Pass / green status |
| `--warn` | `#A87B2F` | `#D2A756` | Amber status, evidence flags |
| `--crit` | `#A23B2E` | `#D97F6F` | Red status, risk callouts |

Neutrals are warm-biased toward the Crail accent — chosen, not defaulted.

## Type

| Role | Stack | Use |
|---|---|---|
| Display | Georgia / Times / Noto Serif | H1–H4, stat values, flow-node titles |
| Body | System sans (SF/Segoe/Roboto) | Running text, tables |
| Utility | ui-monospace | Eyebrows, table captions, chips, stat labels |

Scale: 17px base, ~1.25 ratio (`0.78 / 0.875 / 1 / 1.15 / 1.45 / 1.9 / 2.6 rem`).
Measure: running text capped at `70ch`; tables may run full width inside an
`overflow-x: auto` wrapper so the page never scrolls sideways.

## Components

- **`.eyebrow`** — mono, letter-spaced section number + classification tag.
  Numbering encodes the report's real section sequence, not decoration.
- **`.stats` / `.stat`** — dashboard tiles for headline figures; serif value,
  mono label.
- **`.tablewrap > table`** — bordered, scrollable data tables; `td.num` for
  figures; `tr.total` closes the column.
- **`.callout`** — accent-ruled note. Variants: `.flag` (amber — evidence
  required), `.risk` (red — honest downside), `.good` (green — verified).
- **`.chip`** — RAG status pills: `.g` `.a` `.r` `.n` (neutral).
- **`.cards` / `.card`** — highlight and layer summaries.
- **`.flow > .node`** — capital-flow / gate-flow diagrams as accent-topped
  nodes; reads left-to-right, wraps on small screens.
- **`.cover`** — masthead with mono brand rail and ink rule.

## Usage

`claude-design-system.css` is the canonical stylesheet. The investor report
(`../01-revised-investor-project-report.html`) inlines a copy so the document
stays self-contained for artifact publishing and offline circulation. Edit the
CSS file first, then re-inline.
