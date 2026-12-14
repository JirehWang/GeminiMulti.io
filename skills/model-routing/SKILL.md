---
name: model-routing
description: Maps workflow families to the 8 core agent profiles under the Antigravity Unified Model and 3-tier workflow policy. Defers runtime model selection and agy CLI escalation to antigravity-model-routing.
---

# Model Routing (Antigravity 8-Agent Profile Map)

Use this skill after task classification to pick the right semantic agent profile. For runtime model policy and `agy` CLI escalation (`Carbon / Neon / Hydrogen`), [antigravity-model-routing/SKILL.md](../antigravity-model-routing/SKILL.md) is the single source of truth.

## Runtime Policy Summary

- **Default (Fast-Track & Standard)**: Keep the active IDE model (`inherit`). Do not introduce orchestrator overhead for routine work.
- **Escalation (Governed / Independent Acceptance / Batch)**: Use `agy --model <slug>` per `antigravity-model-routing` (e.g., `gemini-4-neon-high` for independent acceptance/architecture, `gemini-4-hydrogen-medium` for repeatable batch extraction).

## Core Profile Map (8 Agents)

| Workflow family | Core Agent Profile |
| --- | --- |
| Everyday coding, light edits, TDD, `executing-plans`, `using-git-worktrees`, `chrome-extensions`, `finishing-a-development-branch` | `code-worker` |
| System architecture, `architecture-review`, `api-contract-governance`, `multi-agent-systems-architect`, `writing-plans`, `prompt-engineer`, `writing-skills`, `brainstorming` | `architect-deep` |
| `systematic-debugging`, `verification-before-completion`, `requesting-code-review`, `receiving-code-review`, `supervisor-agent` | `debug-reviewer` |
| `modern-web-guidance`, `web-design-polish` (and `references/styles/`), `design-taste-frontend`, `redesign-existing-projects`, `ui-ux-pro-max`, `image-to-code`, `visual-qa`, `gsap`, `brandkit` | `frontend-visual` |
| `security-scan-contract`, `codex-security`, third-party skill/MCP trust screening (`personal-tool-evaluator`) | `security-auditor` |
| `officecli-reading`, `ppt-layout-reasoning`, Word/Excel/PPT/PDF document operations | `doc-ops` |
| `web-scraper`, `email-intelligence-engineer`, `outlook-mail-analysis-agent`, `rohs-pdf-analysis` | `extractor` |
| `regulation-lookup-comparator`, regulatory & customer-control gap analysis | `compliance-deep` |

> Specialized capabilities (such as `capabilities/bible-devotional/SKILL.md` or `capabilities/python-to-rust/SKILL.md`) run directly under their capability entrypoint and inherit the active model unless an escalation trigger applies.
