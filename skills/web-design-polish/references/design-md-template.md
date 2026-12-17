# DESIGN.md — Starter Template & Contract

Place a `DESIGN.md` at the root of any UI project so coding agents generate consistent interfaces without drifting into generic AI defaults.

## Premium Visual Craft Baseline (高級感標準)
- **Screenshot-First on Redesigns**: Never redesign an existing site from text/HTML alone — inspect actual screenshots first, preserve its signature atmosphere and layout rhythm, and refine concrete flaws instead of flattening it into a generic template.
- **Visual Focal Points (No Plain-Box Wall)**: Give every page real visual anchors — either cohesive `image-generator` photography (e.g., 50/50 editorial splits) or Bento Grid hero cards with crisp mini-charts, subtle SVG line-art watermarks, frosted-glass pills, and category-colored 3px top accent hairlines.
- **Refined Surface & Typography Pairing**: Pair expressive serif display headings with clean sans-serif UI copy (`tabular-nums` for data/IDs); prefer warm refined canvases + elevated rounded white cards with soft shadows over sterile flat boxes; use unified stroke SVG icons (never raw OS emojis as primary UI icons).
- **1–2 Signature Motions Only**: Choose 1–2 intentional signature interactions (e.g., GSAP `ScrollTrigger` reveal, seamless CSS marquee, flippable card, subtle hover lift) and honor `prefers-reduced-motion`.

---

```markdown
# DESIGN.md

## 1. Visual Direction & Atmosphere
- **Product**: <App name & primary user role>
- **Mood**: <e.g., Clean clinical utility / Warm editorial / High-density internal dashboard>
- **Anti-Patterns (Do Not Use)**: <e.g., No purple gradients, no glassmorphism blur over tables, no floating cards inside cards>

## 2. Design Tokens

### Color Palette
- **Surface / Background**: `#F8FAFC` (primary), `#FFFFFF` (elevated card/panel)
- **Border / Divider**: `#E2E8F0` (default), `#CBD5E1` (strong/focus)
- **Text**: `#0F172A` (primary), `#475569` (secondary), `#94A3B8` (muted)
- **Brand Primary**: `#1D4ED8` (hover `#1E40AF`, subtle bg `#EFF6FF`)
- **Semantic Status**:
  - Success: `#15803D` / `#F0FDF4`
  - Warning: `#B45309` / `#FFFBEB`
  - Danger: `#B91C1C` / `#FEF2F2`

### Typography
- **Display / Headings**: `<Font Family>`, weight `600–700`, tight tracking (`-0.02em`)
- **Body / UI**: `<Font Family>`, base `14px`–`16px`, line-height `1.5`
- **Tabular / Data / IDs**: `font-variant-numeric: tabular-nums` (or monospace for codes/hashes)

### Spacing, Radius & Elevation
- **Spacing scale**: `4px` base (`4, 8, 12, 16, 24, 32, 48`)
- **Border radius**: `6px` (inputs/buttons), `10px` (cards/modals), `9999px` (pills/badges)
- **Elevation**: Prefer `1px` crisp borders over heavy drop shadows; reserve subtle shadow for popovers/modals only.

## 3. Layout, Density & Target Devices
- **Target Devices**: <Declare only required targets, e.g., `Desktop (Primary), Mobile (Read-only)` or `TV Wallboard (Primary), Desktop (Admin)` — do not build unused device modes>
- **Primary shell**: <e.g., Fixed 240px left sidebar + scrollable main content max-width 1280px>
- **Multi-device adaptation**:
  - **Mobile (`< 640px`)**: Single-column card stack (collapse wide tables into key-field cards), touch targets `>= 44x44px`.
  - **Tablet (`640px–1024px`)**: 2-column grid (2x2 KPIs), horizontally scrollable tables with sticky first column.
  - **Desktop (`1024px–1600px`)**: Centered workbench (`max-width: 1200–1440px`), 4-column KPIs, high-density table (`36px–40px` row height), keyboard (`Esc`) & hover cues.
  - **Large TV / Wallboard (10-Foot UI)**: Trigger explicitly via `?mode=tv` or `data-display="tv"` (never guess TV from `min-width: 1920px` alone, which collides with 4K desktop monitors). Use large typography (KPI `56–72px`, body `22–28px`), high contrast, hide inputs/buttons, lock `100vh` single-screen view with auto-refresh.

## 4. Component States (Mandatory — Never Happy-Path Only)
Every interactive view must style and handle:
- **Empty**: Clear explanation + single primary CTA to add/import data.
- **Loading**: Skeleton or subtle inline spinner (prevent layout shift).
- **Error**: Actionable inline banner with retry option (never silent failure).
- **Submitting / Disabled**: Disable submit button while in-flight to prevent duplicate submission.

## 5. Accessibility & Motion
- Minimum contrast `4.5:1` for body text, visible `:focus-visible` outlines on all interactive controls.
- Honor `prefers-reduced-motion: reduce`; keep transitions `150ms–200ms` ease-out.
```
