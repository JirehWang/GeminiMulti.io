# Global Agent Relationship Map

Workspace-local map of the Antigravity global agents, skills, and capabilities.

## Canonical Sources

- Model & 3-tier workflow SSOT: `skills/antigravity-model-routing/SKILL.md`
- Control-plane rules: `skills/using-superpowers/agent-routing-rules.yaml`
- Specialized capabilities: `capabilities/registry.json`
- Optional Governed orchestration overlay: `skills/sol-luna-orchestration/SKILL.md`
- Core agent definitions: `agents/*.toml` (8 core agents)

## Primary Files

- `global-agent-skill-relationship-map.md` (human-readable)
- `global-agent-skill-relationship-map.json` (machine-readable)

Refresh both files together whenever core agents or capabilities change, then run:

```powershell
python skills/validation-standards/scripts/validate_global_workflow.py
```
