# Global Agent Relationship Map

This directory stores the workspace-local copy of the global agent and skill relationship map.

Purpose:
- document how the global router, agent profiles, and installed skills relate to each other
- give future sessions a stable place to look when they need the "global relationship map"
- keep a human-readable map and a machine-readable manifest side by side

Source inputs:
- `D:\Codex Global\agents`
- `D:\Codex Global\skills`

Runtime and configuration notes:
- `D:\Codex Global\config.toml` and `config.toml` are separate stored configuration sources; neither file is synchronized by this map.
- `skills` and `agents` are junctions to the D: source directories above. A stored config value is not evidence of the model or effort used by the current session.
- `skills\using-superpowers\agent-routing-rules.yaml` is the detailed routing, runtime, risk, evidence, and domain-precedence source. It also defines Jev's optional fail-open advisory preflight; the entry skills and map summarize it.
- `skills\model-routing\model-registry.json` is the single source for stable model roles, latest-compatible selection, and role capability requirements. `scripts\resolve_model.py` resolves each delegated role from the selectable local Codex catalog; packet policy stores the role, while each dispatch records the resolved model ID and catalog timestamp. The catalog check does not replace the runtime's final dispatch-access check.
- Carbon is the effective route, packet-contract, dispatch, and completion-coordination role and final route authority; it does not author substantive delegated technical designs or override acceptance decisions. Neon may produce eligible high-complexity technical analysis, architecture, tradeoff synthesis, decomposition plans, and engineering under Carbon's packet when a canonical complexity signal is recorded. The compatibility path
  `skills\sol-luna-orchestration` retains its name while its content describes Carbon, Hydrogen, Hydrogen, and Neon task orchestration with exactly one independent acceptance owner per delegated packet.
  The canonical `model_effort_policy` sets Carbon medium, Hydrogen medium, complex Neon execution
  medium. The independent acceptance process uses Neon with high default effort; all support low/medium/high/max
  and explicit supported user choices win within contracts.

Primary files:
- `global-agent-skill-relationship-map.md`
- `global-agent-skill-relationship-map.json`

This map is intended for cross-session reuse. If the global agents or global skills change, refresh both files together.

Agent definitions and semantic profile files do not pin runtime models or reasoning effort. Routing policies name stable roles; the model registry and resolver select the current compatible model ID at dispatch and record it on the inherited packet.

Future benchmark/rollback note: compare one model or effort factor at a time with fixed
inputs, tools, dependencies, and verification scope; record artifact digests and environment
fingerprints. Restore exact original bytes from `_rollback\20260908-global-simplification\original`
using `manifest-before.json` when rollback is required. No accuracy, speed, or token claim is
valid without that matched benchmark.
