---
name: sol-luna-orchestration
description: Optional Governed-tier overlay for multi-model dispatch control (Carbon routing, Hydrogen batch/standard execution, Neon high-complexity design and independent acceptance). Only activate for Governed tasks or when explicit role separation is requested; routine work stays on the active IDE model via antigravity-model-routing.
---

# Optional Multi-Model Orchestration Overlay (Governed Tier)

> **Activation Rule**: Do **not** activate this overlay for routine Fast-Track or Standard tasks (which stay on the active IDE model per [antigravity-model-routing/SKILL.md](../antigravity-model-routing/SKILL.md)). Use this overlay **only** when a Governed task requires explicit separation between control, execution, and independent acceptance, or when the user explicitly requests multi-model orchestration.

## Role Separation

1. **Carbon (Control Plane — `gemini-4-carbon-medium/high`)**:
   - Owns scope boundaries, task packets, acceptance standards, and escalation.
   - Does not self-implement delegated work or override the acceptance owner.
2. **Hydrogen (Execution — `gemini-4-hydrogen-low/medium/high`)**:
   - Handles bounded repeatable batches (e.g., RoHS PDF extraction, email parsing) and targeted retries.
   - Returns artifacts and objective evidence; never self-accepts.
3. **Neon (Deep Design & Independent Acceptance — `gemini-4-neon-medium/high`)**:
   - Handles high-complexity architecture, security/compliance analysis, and **default independent acceptance** when Neon did not execute the packet.
   - If Neon executes a high-complexity design/implementation packet, assign a distinct reviewer before closing.

## Dispatch & Fallback

- Dispatch explicitly via `agy --model <slug> --output-format text --print=...` (see [antigravity-model-routing/SKILL.md](../antigravity-model-routing/SKILL.md) for verified slugs and Windows `< NUL` rules).
- If `agy` CLI is unavailable or blocked, fall back safely to `invoke_subagent` (`inherit`) and disclose the intended role/effort tier.

## Completion Gate

A delegated Governed packet passes only when:
1. The executor returns concrete artifacts and observed verification output.
2. An independent acceptance check verifies the output against the predeclared acceptance standards without self-acceptance.
