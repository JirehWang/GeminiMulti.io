# Global Agent & Skill Relationship Map (Antigravity v2)

This map summarizes the streamlined 8-agent topology and 3-tier Antigravity workflow.

## Routing & Model Policy

- **Default**: Keep the active IDE model (`inherit`) for Fast-Track and Standard tasks ([antigravity-model-routing/SKILL.md](../skills/antigravity-model-routing/SKILL.md)).
- **Escalation**: Use `agy --model <slug>` only for Governed independent acceptance (`gemini-4-neon-high`), high-complexity architecture/security, repeatable batch extraction (`gemini-4-hydrogen-medium`), or explicit user requests.
- **Optional Multi-Model Overlay**: [sol-luna-orchestration/SKILL.md](../skills/sol-luna-orchestration/SKILL.md) (Governed tier only).
- **Rules Source**: [agent-routing-rules.yaml](../skills/using-superpowers/agent-routing-rules.yaml).

## Core Agents (8)

| Core Agent | File | Primary Skills & Capabilities |
| :--- | :--- | :--- |
| `code-worker` | `agents/code-worker.toml` | `test-driven-development`, `executing-plans`, `using-git-worktrees`, `finishing-a-development-branch`, `git-version-management`, `chrome-extensions`, `python-to-rust` |
| `architect-deep` | `agents/architect-deep.toml` | `architecture-review`, `api-contract-governance`, `multi-agent-systems-architect`, `writing-plans`, `prompt-engineer`, `writing-skills`, `brainstorming`, `validation-standards` |
| `debug-reviewer` | `agents/debug-reviewer.toml` | `systematic-debugging`, `verification-before-completion`, `requesting-code-review`, `receiving-code-review`, `supervisor-agent` |
| `frontend-visual` | `agents/frontend-visual.toml` | `modern-web-guidance` (plugin), `web-design-polish` (bundles 6 style overlays under `references/styles/`), `design-taste-frontend`, `redesign-existing-projects`, `ui-ux-pro-max`, `image-to-code`, `visual-qa`, `gsap`, `brandkit`, `diagram-design` |
| `security-auditor` | `agents/security-auditor.toml` | `security-scan-contract`, `codex-security` (10 subcommands bundled under `references/`), `personal-tool-evaluator` |
| `doc-ops` | `agents/doc-ops.toml` | `officecli-reading`, `ppt-layout-reasoning`, Word/Excel/PPT/PDF workflows |
| `extractor` | `agents/extractor.toml` | `web-scraper` (`D:\py\web_scraper_combo`), `email-intelligence-engineer`, `outlook-mail-analysis-agent`, `rohs-pdf-analysis` |
| `compliance-deep` | `agents/compliance-deep.toml` | `regulation-lookup-comparator`, regulatory & customer-control gap analysis |

## Direct Capability Entrypoints

Specialized capabilities in `capabilities/registry.json` (including `bible-devotional`, `web-scraper`, `python-to-rust`, `rohs-pdf-analysis`, `regulatory-comparison`, `mail-requirements`, `outlook-mail-analysis`, `git-github`, `architecture-review`) are checked before generic skills.
