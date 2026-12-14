---
name: codex-security
description: Run and manage Codex Security scans, bulk scans, finding validation, patching, exports (CSV/JSON/SARIF), Git pre-commit hooks, and auth (`codex-security <subcommand>`). Only activate when the user asks to use Codex Security CLI workflows.
---

# Codex Security (Unified CLI Skill)

Use this unified entrypoint for all `codex-security` CLI workflows. Check `Get-Command codex-security` first; if the CLI is not installed, report the missing CLI instead of fabricating scan output.

## Subcommand References (Load On Demand)

- **Scanning**: [references/scan.md](references/scan.md) (`scan`), [references/bulk-scan.md](references/bulk-scan.md) (`bulk-scan`), [references/scans.md](references/scans.md) (`scans`)
- **Validation & Remediation**: [references/validate.md](references/validate.md) (`validate`), [references/patch.md](references/patch.md) (`patch`)
- **Export & Hooks**: [references/export.md](references/export.md) (`export`), [references/install-hook.md](references/install-hook.md) (`install-hook`)
- **Auth & Metadata**: [references/login.md](references/login.md) (`login`), [references/logout.md](references/logout.md) (`logout`), [references/info.md](references/info.md) (`info`)

Pair with `security-scan-contract` for evidence logging, coverage rules, and re-scan verification.
