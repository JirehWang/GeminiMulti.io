---
name: impeccable-overlay
description: Lightweight Impeccable v4.13.20 methodology overlay for web-design-polish. Provides focused UI critique, technical audit, polish, hardening, typography, motion review, surface mode rules, and anti-slop craft floor without bundled JS/Rust engines, live mode, or overlapping greenfield workflows.
source: pbakaus/impeccable v4.13.20 (Apache 2.0, trimmed & path-fixed)
---

# Impeccable Overlay (Slim Edition)

A lightweight, pure-methodology overlay extracted from [pbakaus/impeccable](https://github.com/pbakaus/impeccable) (`v4.13.20`, Apache 2.0) and adapted for `web-design-polish`.

> **Scope & Precedence**
> - This overlay owns **critique, audit, polish, hardening, typography refinement, motion review, surface modes, and anti-slop quality floor**.
> - **`web-design-polish`** remains the orchestrator; **`ui-ux-pro-max` + `DESIGN.md`** own palette/strategy; **`design-taste-frontend`** / **`hallmark`** handle creative direction when requested; **`visual-qa`** owns browser verification evidence.
> - Existing `DESIGN.md`, brand tokens, user briefs, and the repo's **Presentation vs. Operational UI** rules override any generic saturated-pattern warning here.
> - No local detector binary, edit hook, or `live` server is bundled in this repo. If you want automated pattern detection or live variant picking in a specific project, run `npx impeccable detect <target>` or install Impeccable separately in that project.

## Core Principles

- **The brief wins.** Honor pinned aesthetics, eras, materials, fonts, and palettes.
- **Refinement preserves; redesign replaces.** Refinement keeps existing identity, behavior, and factual copy. Redesign keeps product truth and function while intentionally replacing the old look.
- **Bounded verification.** Verify rendered pages at desktop and mobile viewports via `visual-qa` in batched rounds (fix findings together, re-verify once, then stop).

## Surface Modes (Load One When Scoping)

Choose the mode from the **surface**, not the whole product:

| Mode | Use When | Reference |
| :--- | :--- | :--- |
| **Operate** | Apps, dashboards, admin, settings, internal tools (pairs with repo **Operational UI** rules) | [impeccable/reference/mode-operate.md](impeccable/reference/mode-operate.md) |
| **Persuade / Experience** | Landing pages, marketing, pricing, portfolios, showcases (pairs with repo **Presentation UI** rules) | [impeccable/reference/mode-persuade.md](impeccable/reference/mode-persuade.md) |
| **Read** | Docs, guides, articles, changelogs | [impeccable/reference/mode-read.md](impeccable/reference/mode-read.md) |

## Focused Playbooks (Load On Demand)

Read only the single file needed for the current task, plus `craft-floor.md` right before editing UI code:

| Task | Description | Reference |
| :--- | :--- | :--- |
| **Craft Floor** | Quality floor, anti-slop bans, and visual mechanics to check before/after UI edits | [impeccable/reference/craft-floor.md](impeccable/reference/craft-floor.md) |
| **Critique** | Scored UX design review workflow (load rubric together) | [impeccable/reference/critique.md](impeccable/reference/critique.md) + [impeccable/reference/critique-rubric.md](impeccable/reference/critique-rubric.md) |
| **Audit** | Technical quality checks (a11y, perf, responsive, report format) | [impeccable/reference/audit.md](impeccable/reference/audit.md) |
| **Polish** | Final quality pass before shipping | [impeccable/reference/polish.md](impeccable/reference/polish.md) |
| **Harden** | Production resilience: error states, i18n, overflow, edge cases | [impeccable/reference/harden.md](impeccable/reference/harden.md) |
| **Typeset** | Typography hierarchy, line breaks, and optical alignment | [impeccable/reference/typeset.md](impeccable/reference/typeset.md) |
| **Animate** | Purposeful motion and hover feedback (use with `gsap` skill) | [impeccable/reference/animate.md](impeccable/reference/animate.md) |
| **Motion Reviewer** | Independent checklist for reviewing motion and `reduced-motion` evidence | [impeccable/reference/motion-reviewer.md](impeccable/reference/motion-reviewer.md) |

## Attribution

Adapted from `pbakaus/impeccable` v4.13.20 under the Apache 2.0 License. See [impeccable/LICENSE](impeccable/LICENSE) and [impeccable/NOTICE.md](impeccable/NOTICE.md).
