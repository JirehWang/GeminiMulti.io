---
name: model-routing
description: Use after using-superpowers has classified a task and chosen the workflow, primary skill, support skills, or subagent plan. Maps each workflow family to a shared agent profile with explicit Codex and Antigravity model assignments.
---

# Model Routing

Use this skill after `using-superpowers` has made the workflow decision. `using-superpowers` owns intent classification, fast-track vs full workflow, primary/support skill selection, and next workflow node. `model-routing` resolves the semantic agent family and then applies the selected runtime policy.

## Semantic role and runtime split

Treat profile selection and execution runtime as separate decisions.

1. Select the profile that best describes the semantic role and domain contract.
2. Preserve its skill instructions, constraints, and verification expectations.
3. Read `execution_required` from the routed state.
4. When `execution_required: true`, dispatch the corresponding specialist profile (e.g. `code-worker`, `frontend-visual`, `doc-ops`) for bounded implementation.
5. Apply `debug-reviewer` and `verification-before-completion` to independently verify against evidence.
6. Use `supervisor-agent` for plan-vs-actual review and quality governance.

## Shared Profiles

Each installed profile lives under `references/agent-profiles/<agent>/`:

- `SKILL.md`: the agent family's responsibility and trigger shape.
- `MODEL.md`: the model assignment for Codex and Antigravity.

When routing, choose the profile first. Follow `MODEL.md` or `antigravity-model-routing` for official model assignments.

## Profile Map

| Workflow family | Profile |
| --- | --- |
| `using-superpowers`, `model-routing` | `workflow-router` |
| Tiny fast-track, simple Q&A, low-risk local edits | `general-light` |
| `test-driven-development`, `executing-plans`, `using-git-worktrees`, `chrome-extensions` | `code-worker` |
| `multi-agent-systems-architect`, `subagent-driven-development`, `dispatching-parallel-agents`, `oss-solution-scout` | `architect-deep` |
| `systematic-debugging`, `verification-before-completion`, `requesting-code-review`, `receiving-code-review` | `debug-reviewer` |
| `modern-web-guidance`, `design-taste-frontend`, `redesign-existing-projects`, `web-design-polish`, `visual-qa`, `image-to-code`, `ui-ux-pro-max` | `frontend-visual` |
| `brandkit`, image generation planning, frontend image prompts | `creative-visual` |
| Documents, spreadsheets, presentations, PDFs, templates | `doc-ops` |
| `prompt-engineer`, `writing-skills`, `writing-plans`, `brainstorming`, skill/plugin authoring | `prompt-planner` |
| `regulation-lookup-comparator`, compliance, customer-control comparison | `compliance-deep` |
| `email-intelligence-engineer`, MIME/thread extraction | `extractor` |
| `supervisor-agent`, AWU governance, plan-vs-actual review, trajectory QA, completion gating | `supervisor-agent` |
| Personal-global tool, CLI, SDK/library, skill, plugin, agent bundle, MCP server, app connector, or extension fit/adoption decision (`personal-tool-evaluator`) | `general-light` |
| Pure third-party skill, MCP, prompt-pack, extension trust/security intake | `skill-gatekeeper` |
| Security audit, vulnerability review, exploitability, auth/session review, appsec | `security-auditor` |
| `finishing-a-development-branch`, release wrap-up, PR handoff | `release-helper` |

## Security Routing Notes

- `personal-tool-evaluator` is the sole primary for a personal-global adoption decision and maps to `general-light`. For a third-party proposal, add `skill-gatekeeper` as mandatory trust support; use `skill-gatekeeper` as primary only for a pure trust or security report.
- `skill-gatekeeper` is a mandatory pre-install and pre-enable gate for third-party skills, MCP servers, prompt packs, and agent bundles.
- `security-auditor` should receive security work only after scope, evidence standard, and safe-testing boundary have been framed by the chosen workflow node.

## Execution Governance

1. **Intent & Planning**: Use `workflow-router` to classify the task and `prompt-planner` / `writing-plans` to set explicit, observable acceptance standards.
2. **Specialist Execution**: When `execution_required: true`, execute using the target domain specialist (e.g. `code-worker`, `doc-ops`, `frontend-visual`).
3. **Independent Verification**: Run automated/manual checks via `debug-reviewer` and `verification-before-completion`. Never claim completion without direct evidence.
4. **Governance**: Use `supervisor-agent` for overall plan-vs-actual gating.
