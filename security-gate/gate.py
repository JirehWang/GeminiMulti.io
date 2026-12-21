"""Local release decision from reviewed evidence. Run with python -I."""
import datetime as dt
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

WHEEL = Path(__file__).resolve().parent / "vendor/cvss-3.6-py2.py3-none-any.whl"
if hashlib.sha256(WHEEL.read_bytes()).hexdigest() != "e342c6ad9c7eb69d2aebbbc2768a03cabd57eb947c806e145de5b936219833ea":
    sys.exit("CVSS dependency failed integrity check")
sys.path.insert(0, str(WHEEL))
from cvss import CVSS4
sys.path.insert(0, str(Path(__file__).resolve().parent))
from intelligence import assess

# Internal weights and ASVS 5.0.0 chapter references. Zero means local control.
AREAS = {
    "access": (20, "V6 V7 V8 V9 V10"),
    "data": (15, "V11 V13.3 V14"),
    "input": (15, "V1 V2 V5"),
    "dependencies": (15, "V15 + local SCA"),
    "network": (10, "V3 V4 V12"),
    "config": (10, "V13"),
    "logging": (5, "V16"),
    "verification": (10, "local tests and revalidation"),
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def filled(obj, *keys):
    return all(isinstance(obj.get(k), str) and obj[k].strip() for k in keys)


def exception(obj):
    return (filled(obj, "owner", "reason", "expires")
            and dt.date.fromisoformat(obj["expires"]) >= dt.date.today())


def evaluate(report, revision):
    require(report["revision"] == revision, "stale report")
    require(report["coverage"] == "complete" and report["checksPassed"] is True,
            "incomplete coverage or failed checks")
    require(filled(report, "scope", "author") and type(report["highRisk"]) is bool,
            "missing scope, author or risk assessment")
    require(type(report["findings"]) is list and set(report["areas"]) == set(AREAS),
            "invalid findings or missing areas")
    total = earned = 0
    for name, (weight, _) in AREAS.items():
        row = report["areas"][name]
        require(filled(row, "evidence"), name + " needs evidence or exclusion rationale")
        if row["status"] == "na":
            require(name != "verification", "verification required")
            continue
        require(row["status"] in ("pass", "fail"), name + " unverified")
        total += weight
        if row["status"] == "pass":
            earned += weight
    require(report["areas"]["verification"]["status"] == "pass", "verification failed")
    score = 100 * earned / total
    grade = next(g for t, g in [(95,"A+"),(90,"A"),(80,"B"),(70,"C"),(0,"D")] if score >= t)
    reasons, vulnerabilities, seen = [], [], set()
    review = report.get("review", {})
    independent = (filled(review, "reviewer", "evidence")
                   and review["reviewer"].strip().casefold() != report["author"].strip().casefold())
    if report["highRisk"] and not independent:
        reasons.append("independent review required")
    if score < 80 or (score < 90 and not exception(report.get("conditional", {}))):
        reasons.append("score below 80 or missing conditional approval")
    for finding in report["findings"]:
        require(filled(finding, "id", "vector", "evidence", "status")
                and finding["id"] not in seen, "invalid or duplicate finding")
        seen.add(finding["id"])
        vector = finding["vector"]
        require(vector.startswith("CVSS:4.0/") and len(vector.split("/")) == 12,
                "supply CVSS 4.0 base metrics only")
        value = CVSS4(vector).scores()[0]
        severity = next(s for t, s in [(9,"Critical"),(7,"High"),(4,"Medium"),(.1,"Low"),(0,"None")] if value >= t)
        vulnerabilities.append([finding["id"], value, severity])
        if finding["status"] == "fixed":
            require(filled(finding, "retest"), "missing retest")
            continue
        require(finding["status"] == "open", "unresolved validation")
        if value >= 9 or (value >= 7 and not (independent and exception(finding.get("exception", {})))):
            reasons.append(finding["id"] + " " + severity)
    return dict(revision=revision, score=round(score, 2), grade=grade, findings=vulnerabilities,
                decision="block" if reasons else "allow", reasons=reasons)


def git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()


def location(ref):
    revision = git("rev-parse", "--verify", "--end-of-options", ref + "^{commit}")
    return revision, Path(git("rev-parse", "--git-common-dir")) / "security-reviews" / (revision + ".json")


def check(ref, path=None, scan=False, offline=False):
    revision, default = location(ref)
    source = path or default
    report = {} if scan and not source.exists() else json.loads(source.read_text(encoding="utf-8-sig"))
    intel = assess(revision, report, offline)
    if scan:
        print(json.dumps(intel, indent=2))
        return int(bool(intel["blocks"]))
    result = evaluate(report, revision)
    result["intelligence"] = intel
    result["reasons"].extend(intel["blocks"])
    if result["reasons"]:
        result["decision"] = "block"
    print(json.dumps(result), file=sys.stderr)
    return int(result["decision"] == "block")


def main(args):
    if args in (["scan"], ["scan","--offline"]):
        return check("HEAD", scan=True, offline="--offline" in args)
    if args == ["pre-push"]:
        for line in sys.stdin:
            _, oid, remote, _ = line.split()
            if set(oid) == {"0"}:
                continue
            if re.match(r"refs/(tags/(v?[0-9]+\.[0-9]+|release[-/])|heads/release/)", remote):
                if check(oid):
                    return 1
        return 0
    if args == ["init"]:
        revision, path = location("HEAD")
        path.parent.mkdir(exist_ok=True)
        report = dict(revision=revision, scope="", author="", highRisk=True, coverage="unknown",
                      checksPassed=False, dependencyReview="", review=dict(reviewer="", evidence=""), findings=[],
                      areas={k:dict(reference=v[1], status="unknown", evidence="") for k,v in AREAS.items()})
        with path.open("x", encoding="utf8") as stream:
            json.dump(report, stream, indent=2)
        print(path.resolve())
        return 0
    if args in (["check"],) or (len(args) == 2 and args[0] == "check"):
        return check("HEAD", Path(args[1]) if len(args) == 2 else None)
    raise ValueError("use init | scan [--offline] | check [report.json] | pre-push")


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except Exception as error:
        print("Security gate blocked:", error, file=sys.stderr)
        sys.exit(2)
