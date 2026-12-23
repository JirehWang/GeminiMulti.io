---
name: web-design-polish
description: Default orchestrator for website UI work, including UI polishing, visual review, redesign, DESIGN.md generation, reference-site analysis, screenshot-to-UI, responsive polish, and frontend visual improvements. Route explicit Hallmark requests through its opt-in anti-slop stage.
---

# Web Design Polish

A low-context orchestrator for website design polish. It coordinates UI UX Pro Max, Open Design, and Taste Skill through short intermediate artifacts instead of loading all three rule sets into context.

## UI Intent Mode (Presentation vs. Operational)

Clarify or respect the user's UI intent before styling:
- **Presentation / Demo UI（「簡報展示用」）**: Optimize for 10-second visual clarity and impact — bold visual hierarchy, clean uncluttered canvas, happy-path focus, omit extra state-debug toggles or heavy operational guardrails.
- **Operational / Daily-Use UI（「部門日常實作使用」）**: Pair the user's preferred visual polish (e.g., bright elevated cards) with strict engineering rigor — aligned containers, clear primary vs. secondary button hierarchy, semantic alert colors, `tabular-nums`, native `<dialog>` (`showModal()` + scroll-chaining guard), and full **Empty / Loading / Error / Duplicate-submit** states.

## Visual Craft Baseline (高級感底線)
- **Redesign Guard**: Always inspect screenshots of an existing site before proposing or coding a visual redesign — never redesign blindly from text alone.
- **Focal Craft**: Use intentional layout rhythm (e.g., editorial 50/50 splits or Bento Grid with featured cards), cohesive `image-generator` photography or crisp mini-visualizations/SVG watermarks, unified stroke SVG icons (avoid raw OS emojis as primary UI icons), serif-display + sans-UI pairing where fitting, and 1–2 restrained signature motions (`gsap` ScrollTrigger / marquee / hover lift).

## Core Principle

Do not keep Open Design, Taste Skill, and UI UX Pro Max fully resident in context. Make them collaborate through compact handoffs:

```text
UI UX Pro Max -> Design Strategy Brief -> optional Hallmark -> Open Design -> DESIGN.md -> Taste Skill -> UI implementation/polish -> Visual QA
```

The user's goal, existing information architecture and design system, and accessibility needs constrain the visual direction. Use the [human-factors guidance](../ui-ux-pro-max/references/human-factors.md) for relevant interaction or content decisions; don't turn its principles into universal item counts or fixed layouts.

## Optional Style & Polish Overlays (Load On Demand)

Instead of loading multiple overlapping frontend design skills into every turn, read only the specific overlay needed for the task from `references/styles/`:

- **Minimalist / Editorial**: [references/styles/minimalist-ui.md](references/styles/minimalist-ui.md)
- **Industrial / Brutalist**: [references/styles/industrial-brutalist-ui.md](references/styles/industrial-brutalist-ui.md)
- **High-End Agency Visual Polish**: [references/styles/high-end-visual-design.md](references/styles/high-end-visual-design.md)
- **Google Stitch `DESIGN.md` System**: [references/styles/stitch-design-taste.md](references/styles/stitch-design-taste.md)
- **Impeccable UI Critique / Audit / Polish / Hardening (Slim v4.13.20 Overlay)**: [references/styles/impeccable.md](references/styles/impeccable.md)
- **Hallmark Anti-Slop (Opt-In Only)**: [references/styles/hallmark.md](references/styles/hallmark.md)

## Optional Hallmark Stage

Invoke `hallmark` only when the user explicitly names Hallmark or requests one of its verbs:

- `hallmark` for a greenfield page needing structural variety.
- `hallmark audit` for an anti-slop punch list without edits.
- `hallmark redesign` for a visual/interaction redesign within existing implementation boundaries.
- `hallmark study` for design-DNA extraction from a screenshot or public URL.

Hallmark does not replace the strategy, implementation, or verification stages. For ordinary UI requests, skip it.

Precedence and persistence:

- Existing `DESIGN.md` and project tokens win over Hallmark themes and rotation.
- Do not create a second token system in an established product.
- `.hallmark/preflight.json` and `.hallmark/log.json` are opt-in project memory; create them only after explicit user approval.
- Hallmark self-critique is advisory. Browser and responsive completion evidence belongs to `visual-qa`.

## Stage 1: UI UX Pro Max Strategy Brief

First produce a `Design Strategy Brief` of 300-600 words. Use `ui-ux-pro-max` only as a strategy engine and only for task-relevant slices:

- `industry-fit`: product/industry, audience expectations, trust cues, CTA type.
- `layout-pattern`: page structure and section rhythm.
- `palette-type`: one Palette Contract with direction and rationale, role map, brand/system constraints, and relevant contrast or mode requirements. Preserve supplied brand colors and existing project tokens.
- `typography-pairing`: 1-2 font pairing directions.
- `ux-checklist`: only necessary UX/RWD/accessibility checks.
- `anti-patterns`: what this site must avoid.
- For product or interaction-bearing surfaces, include the user's top tasks, information/interaction model, and a small set of observable UX checks. Read only the relevant human-factors guidance.

Token control: never load the full 67 styles, 161 rules, 161 palettes, or 57 font pairings. If raw data is needed, search the local UI UX Pro Max data files and extract only the top 1-2 matches.

## Stage 2: Open Design DESIGN.md

Pass only the `Design Strategy Brief` plus the user's actual inputs to Open Design: URL, localhost, screenshot, reference site, source code, or existing `DESIGN.md`.

Use Open Design MCP (`open-design`) when available to analyze artifacts, read or create design systems, and generate/update task-specific `DESIGN.md`. Keep only the relevant `DESIGN.md` in context. If useful, ask Open Design to generate a prototype/artifact; do not replace the brief with a huge rules dump.

Carry the Palette Contract into `DESIGN.md`'s `Color Tokens` section. Treat it and existing project tokens as the implementation source of truth; downstream implementation applies them and raises a conflict only when a real contrast or platform requirement cannot be met.

## Stage 3: Taste Skill Implementation

Use Taste Skill only when implementation or polish begins:

- `modern-web-guidance`: consult first for modern HTML, CSS, and client-side JS patterns/fallbacks (if Node.js < 22 blocks its CLI, read the plugin's local `guides/` directory).
- `design-taste-frontend`: default anti-generic frontend quality layer.
- `redesign-existing-projects`: existing site/codebase redesigns.
- `image-to-code`: screenshot/reference-image-first work.

Taste Skill should work from `DESIGN.md`, not from all upstream rules. Apply concrete improvements to visual hierarchy, typography, spacing, CTA, interaction states, RWD, and anti-template UI.

## DESIGN.md Contract

For any new UI project, broad polish, or cross-file frontend work, create/update `DESIGN.md` at the project root using [references/design-md-template.md](references/design-md-template.md) (adapted to the project's brand/tokens) before writing components:

```markdown
# DESIGN.md

## Design Summary
## User Goals and Key Tasks
## Brand Voice
## Color Tokens
## Typography
## Spacing and Layout
## Information and Interaction Model
## Components and CTA
## Responsive Rules
## Accessibility Rules
## UX Success Checks
## Implementation Notes
```

Make it executable: token names, CSS variables, sizes, component states, responsive rules, and dos/don'ts.
In `Color Tokens`, record the Palette Contract's role mapping and authoritative token names/values. Do not create a second palette during implementation.

## Design Rules

- Do not copy a reference site 1:1.
- Preserve the user's brand content and information architecture.
- Borrow style language, not proprietary assets.
- Prefer fewer, sharper design moves over decoration.
- With source code, land the changes directly in HTML/CSS/React/Next/Vue components.
- Verify the affected task flow and relevant desktop/mobile behavior before claiming completion.

## Output

For review-only tasks: return the brief, DESIGN.md recommendations, and highest-impact fixes.

For implementation tasks: report files changed, design rules applied, and verification evidence.
