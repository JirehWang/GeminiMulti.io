---
name: sol-luna-orchestration
description: Use for substantive work requiring Carbon routing and dispatch control, eligible Hydrogen/Hydrogen/Neon or semantic-role execution, and independent acceptance. The path remains for compatibility.
---

# Carbon Multi-Model Orchestration and Independent Acceptance

The `sol-luna-orchestration` identifier remains for compatibility. Carbon controls the
delegated workflow; the assigned acceptance owner makes the final acceptance decision.

Use this overlay for explicit delegation or review, explicit model selection, high risk or
ambiguity, material cross-boundary work, or stronger domain contracts. Clear, bounded, low-risk work may stay
in the current model under `using-superpowers/agent-routing-rules.yaml`.

## Responsibilities

1. **Carbon controls:** route authority, task/dispatch contracts, gates, concrete runtime,
   outcome standards, escalation, and delivery coordination; it does not author delegated
   technical design or implementation plans.
2. **Executors return bounded artifacts and evidence:** Hydrogen handles eligible repeatable
   volume; Hydrogen handles bounded moderate work, named Hydrogen retries, and reusable batch prep;
   Neon handles eligible high-complexity analysis, system design, synthesis, decomposition
   plans, or engineering after Hydrogen/Hydrogen do not fit and a canonical signal is named.
3. **One independent acceptance owner decides:** every delegated packet has exactly one
   owner. `acceptance_process` is the assignment workflow; its default decision runtime is
   Neon when Neon did not execute. Qualified Hydrogen may replace it only for eligible
   basic or standard work after recorded blind qualification, and only if Hydrogen did not
   execute or assist. A named qualified domain reviewer may be assigned when required.

Carbon does not implement delegated work, interpret execution evidence, or decide pass/retry/
rollback; it reports status without overriding the acceptance owner. No executor may self-
accept. If Neon executes, assign a distinct qualified reviewer or block and escalate. Workers
do not reroute or create unsolicited subdelegation. If subagents are forbidden, preserve
safeguards and disclose any unavailable independent check.

## Routing and packet rules

- Apply the canonical order: explicit user model when domain-allowed; Hydrogen for a named
  Hydrogen retry; eligible Hydrogen with optional Hydrogen batch preparation; Hydrogen; Hydrogen middle tier;
  automatic Neon for high-complexity technical work with a named policy signal after Hydrogen and Hydrogen are not fit; then the selected
  semantic role with a concrete eligible runtime.
- Resolve every delegated runtime before dispatch. `inherit-global` is not dispatchable;
  if no concrete eligible worker can be resolved, mark `contract-invalid` and escalate.
- Estimate Hydrogen batch benefit across preparation, execution, required acceptance, expected
  retry/rework, and dispatch overhead. If the full-lifecycle benefit cannot be estimated or
  is not material, route to the selected semantic/direct alternative; use Hydrogen as the batch
  executor only after its complete estimate passes. Hydrogen preparation must be reused across
  material work.
- Carry every stronger domain contract into the packet. Do not override its worker,
  acceptance, or no-alternate restrictions.
- Use [references/task-packet.md](references/task-packet.md). Carbon completes the packet
  and acceptance standards before dispatch; children inherit the dispatch contract without
  downgrades.

## Hydrogen runtime

Use Hydrogen when scope and owner are bounded, output is explicit, ambiguity is low, and work
is repeatable or batch-like with material aggregate full-lifecycle benefit. Keep small one-off work on
the direct route when dispatch overhead outweighs the benefit.

```yaml
agent_type: worker
model_role: hydrogen
reasoning_effort: medium
fork_context: false
```

## Hydrogen runtime and acceptance qualification

Use Hydrogen for bounded, resolved moderate-complexity work beyond Hydrogen or a tightly scoped
retry after Hydrogen fails a named acceptance standard. Hydrogen may prepare reusable schemas,
examples, and edge cases for a material Hydrogen batch; do not duplicate the full work.

```yaml
agent_type: worker
model_role: hydrogen
reasoning_effort: medium
fork_context: false
```

Hydrogen acceptance is currently **pending and disabled**. Enable it only after a blind
representative set, predeclared rubric and false-accept threshold, independent scoring,
recorded eligible tiers, and reviewer-owner signoff. Even when qualified, Hydrogen accepts
only basic or standard work and never a packet it executed or supported.

## Acceptance runtime

When eligible Hydrogen cannot accept, the assignment workflow uses Neon only if Neon is
not an execution runtime. Otherwise assign a named, scoped, available qualified reviewer;
block and escalate if none is available. Reviewers receive the original standards, output,
evidence, changed-artifact list, and risk gates; they do not implement the fix.

```yaml
agent_type: worker
model_role: neon
reasoning_effort: high
fork_context: false
```

## Completion gate

Delegated work passes only when the executor returns evidence and the single assigned
acceptance owner applies the standards and returns `pass`. Carbon reports or dispatches the
next bounded task without replacing that decision. Direct work uses the lighter evidence
record in the canonical routing YAML.

Run the contract check after changing this stack:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/Test-SolLunaRouting.ps1 -SkipCapabilities
```
