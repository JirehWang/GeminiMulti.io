#!/usr/bin/env python3
"""Read-only smoke test for the Antigravity v2 global routing and validation control plane."""

from __future__ import annotations

import json
import pathlib
import sys
from typing import Any

try:
    import yaml
except ModuleNotFoundError as exc:
    print("FAIL | dependency | PyYAML is required to validate agent-routing-rules.yaml")
    raise SystemExit(2) from exc


ROOT = pathlib.Path(__file__).resolve().parents[3]
RULES_PATH = ROOT / "skills" / "using-superpowers" / "agent-routing-rules.yaml"
MAP_JSON_PATH = ROOT / "global-agent-map" / "global-agent-skill-relationship-map.json"
MAP_MD_PATH = ROOT / "global-agent-map" / "global-agent-skill-relationship-map.md"
CAPABILITY_REGISTRY_PATH = ROOT / "capabilities" / "registry.json"
CAPABILITY_SCHEMA_PATH = ROOT / "capabilities" / "capability-tree.schema.json"
AGENTS_DIR = ROOT / "agents"
ENTRYPOINTS = {
    "antigravity-model-routing": ROOT / "skills" / "antigravity-model-routing" / "SKILL.md",
    "model-routing": ROOT / "skills" / "model-routing" / "SKILL.md",
    "sol-luna-orchestration": ROOT / "skills" / "sol-luna-orchestration" / "SKILL.md",
    "verification-before-completion": ROOT / "skills" / "verification-before-completion" / "SKILL.md",
    "validation-standards": ROOT / "skills" / "validation-standards" / "SKILL.md",
}

CHECKS: list[tuple[str, bool, str]] = []


def check(name: str, passed: bool, detail: str = "") -> None:
    CHECKS.append((name, bool(passed), detail))


def normalize_tier(rules: dict[str, Any], signals: set[str]) -> str | None:
    cfg = rules.get("validation_tier_normalization", {})
    for tier in cfg.get("precedence", []):
        tier_signals = set(cfg.get("overrides", {}).get(tier, {}).get("when_any", []))
        if signals & tier_signals:
            return tier
    return None


def main() -> int:
    for label, path in [
        ("agent-routing-rules.yaml", RULES_PATH),
        ("global-agent-skill-relationship-map.json", MAP_JSON_PATH),
        ("global-agent-skill-relationship-map.md", MAP_MD_PATH),
        ("capabilities/registry.json", CAPABILITY_REGISTRY_PATH),
        ("capabilities/capability-tree.schema.json", CAPABILITY_SCHEMA_PATH),
        *ENTRYPOINTS.items(),
    ]:
        check(f"file exists: {label}", path.is_file(), str(path))

    # Parse YAML rules
    try:
        rules = yaml.safe_load(RULES_PATH.read_text(encoding="utf-8"))
        check("YAML parse", isinstance(rules, dict))
    except Exception as exc:
        check("YAML parse", False, repr(exc))
        rules = {}

    check("runtime platform is antigravity", rules.get("runtime_platform") == "antigravity")
    mr = rules.get("model_routing_policy", {})
    check("model routing SSOT set", mr.get("ssot") == "skills/antigravity-model-routing/SKILL.md")
    check("default runtime is active_ide_model", mr.get("default_runtime") == "active_ide_model")
    check("no forced model switch for routine work", mr.get("never_force_model_switch_for_routine_work") is True)
    check("no legacy CODEX_HOME cache dependency", "models_cache.json" not in RULES_PATH.read_text(encoding="utf-8"))

    # Workflow & validation tiers
    wf_tiers = rules.get("workflow_tiers", {})
    check("three workflow tiers", set(wf_tiers) == {"fast_track", "standard", "governed"}, str(set(wf_tiers)))

    val_tiers = rules.get("validation_policy", {}).get("tiers", {})
    check("four validation tiers", set(val_tiers) == {"basic", "standard", "multi_stage", "high_risk"}, str(set(val_tiers)))
    for sim_signals, expected in [
        ({"documentation"}, "basic"),
        ({"behavior_change", "single_module_feature"}, "standard"),
        ({"api_change", "behavior_change"}, "multi_stage"),
        ({"authorization", "behavior_change"}, "high_risk"),
        ({"api_change", "authorization", "behavior_change"}, "high_risk"),
    ]:
        actual = normalize_tier(rules, sim_signals)
        check(f"tier simulation: {','.join(sorted(sim_signals))}", actual == expected, f"expected={expected} actual={actual}")

    # Evidence & supply-chain policies
    ev = rules.get("evidence_policy", {})
    check("direct tool output required", ev.get("require_direct_tool_output_before_completion_claim") is True)
    check("no self-acceptance on governed high-risk", ev.get("no_self_acceptance_for_governed_high_risk_changes") is True)
    sc = rules.get("supply_chain_policy", {})
    check("pre-install screening required", sc.get("third_party_intake", {}).get("require_pre_install_screening") is True)
    check("corporate data boundary enforced", sc.get("corporate_data_boundary", {}).get("never_send_intranet_urls_or_company_secrets_to_external_cloud_services") is True)

    # Core agents check (8 core agents)
    core_agents = rules.get("core_agents", {})
    disk_agents = sorted(p.stem for p in AGENTS_DIR.glob("*.toml"))
    check("core agents match disk TOMLs", sorted(core_agents.keys()) == disk_agents, f"yaml={sorted(core_agents)} disk={disk_agents}")
    for name, cfg in core_agents.items():
        agent_file = ROOT / cfg.get("file", "")
        raw = agent_file.read_text(encoding="utf-8") if agent_file.is_file() else ""
        check(f"agent TOML valid: {name}", agent_file.is_file() and f'name = "{name}"' in raw and "developer_instructions =" in raw)

    # Relationship map JSON check
    try:
        manifest = json.loads(MAP_JSON_PATH.read_text(encoding="utf-8"))
        check("map JSON parse", isinstance(manifest, dict))
    except Exception as exc:
        check("map JSON parse", False, repr(exc))
        manifest = {}
    check("map core_agents match rules", sorted(manifest.get("core_agents", {}).keys()) == sorted(core_agents.keys()))

    # Capability registry & schema JSON check
    try:
        schema = json.loads(CAPABILITY_SCHEMA_PATH.read_text(encoding="utf-8"))
        registry = json.loads(CAPABILITY_REGISTRY_PATH.read_text(encoding="utf-8"))
        check("capability schema JSON parse", isinstance(schema, dict))
        check("capability registry JSON parse", isinstance(registry, dict))
        caps = registry.get("capabilities", [])
        check("capability registry non-empty", isinstance(caps, list) and len(caps) > 0, f"count={len(caps)}")
        for cap in caps:
            cap_id = cap.get("id", "<unknown>")
            for field in ("skills", "docs", "assets"):
                for rel in cap.get(field, []):
                    check(f"capability {field} exists: {cap_id}", (ROOT / rel).exists(), str(rel))
            disp = cap.get("dispatch", {})
            for rel in disp.get("entry_skills", []):
                check(f"capability entry_skill exists: {cap_id}", (ROOT / rel).exists(), str(rel))
            for field in ("router_asset", "router_doc"):
                rel = disp.get(field)
                if rel:
                    check(f"capability {field} exists: {cap_id}", (ROOT / rel).exists(), str(rel))
    except Exception as exc:
        check("capability JSON parse", False, repr(exc))

    failed = 0
    for name, passed, detail in CHECKS:
        status = "PASS" if passed else "FAIL"
        if not passed:
            failed += 1
        suffix = f" | {detail}" if detail else ""
        print(f"{status} | {name}{suffix}")

    print(f"SUMMARY | total={len(CHECKS)} passed={len(CHECKS) - failed} failed={failed}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
