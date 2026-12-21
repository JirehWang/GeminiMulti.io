"""Collect release evidence from committed manifests and public feeds."""
import datetime as dt
import hashlib
import json
import os
import re
import subprocess
import tempfile
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent
CACHE = ROOT / "cache-v1"
SCANNER = ROOT / "vendor/osv-scanner-2.8.0.exe"
DIGEST = "ab2fb619a98d3288f99d275e4076054abf70d0acdc79b27a88c083533d2aed47"
KEV = "https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json"
EPSS = "https://api.first.org/data/v1/epss?cve="
CVE = re.compile(r"CVE-[0-9]{4}-[0-9]{4,}")
LOCKS = set(("package-lock.json npm-shrinkwrap.json pnpm-lock.yaml yarn.lock "
             "uv.lock poetry.lock Pipfile.lock Cargo.lock go.mod composer.lock "
             "Gemfile.lock packages.lock.json gradle.lockfile").split())
MANIFESTS = {"package.json": {"package-lock.json","npm-shrinkwrap.json","pnpm-lock.yaml","yarn.lock"},
             "pyproject.toml": {"uv.lock","poetry.lock","requirements.txt"},
             "Pipfile": {"Pipfile.lock"}, "Cargo.toml": {"Cargo.lock"},
             "composer.json": {"composer.lock"}, "Gemfile": {"Gemfile.lock"}}


def today():
    return dt.datetime.now(dt.timezone.utc).date().isoformat()


def cached(key, fetch, trace, offline):
    CACHE.mkdir(exist_ok=True)
    path = CACHE / (hashlib.sha256(key.encode()).hexdigest() + ".json")
    day = today()
    try:
        entry = json.loads(path.read_bytes())
        if entry["day"] == day and entry["key"] == key:
            trace.append([key, "cached", day])
            return entry["data"]
    except (OSError, ValueError, TypeError, KeyError):
        pass
    if offline:
        raise ValueError("no current cache")
    data = fetch()
    with tempfile.NamedTemporaryFile(dir=CACHE, delete=False, mode="w", encoding="utf8") as fp:
        json.dump(dict(day=day, key=key, data=data), fp)
    os.replace(fp.name, path)
    trace.append([key, "updated", day])
    return data


def download(url):
    with urllib.request.urlopen(url, timeout=15) as response:
        return json.loads(response.read(16_000_000))


def catalog():
    doc = download(KEV)
    ids = [v["cveID"] for v in doc["vulnerabilities"]]
    if not ids or len(ids) != doc["count"] or not all(CVE.fullmatch(i) for i in ids):
        raise ValueError("incomplete KEV catalog")
    return dict(version=doc["catalogVersion"], ids=ids)


def probabilities(ids):
    doc = download(EPSS + ",".join(ids))
    if doc["status"] != "OK" or len(doc["data"]) != doc["total"]:
        raise ValueError("incomplete EPSS response")
    scores = {}
    for row in doc["data"]:
        p = float(row["epss"])
        age = (dt.date.fromisoformat(today()) - dt.date.fromisoformat(row["date"])).days
        if row["cve"] not in ids or not 0 <= p <= 1 or not 0 <= age <= 2:
            raise ValueError("invalid or stale EPSS response")
        scores[row["cve"]] = dict(probability=p, date=row["date"], model="v5 (expected)")
    return scores


def evidence(value):
    return isinstance(value, str) and bool(value.strip())


def scan_blob(oid, name):
    if hashlib.sha256(SCANNER.read_bytes()).hexdigest() != DIGEST:
        raise ValueError("scanner integrity failure")
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / name
        content = subprocess.check_output(["git","cat-file","blob",oid])
        path.write_bytes(content)
        partial = False
        if name.endswith(".txt"):
            for line in content.decode("utf-8-sig").splitlines():
                line = line.strip()
                if line and not line.startswith("#") and not re.fullmatch(
                        r"[\w.-]+(?:\[[\w.,-]+\])?\s*==\s*[\w.+!-]+(?:\s+#.*)?",line):
                    partial = True
                if line.startswith(("-r", "-c", "--requirement", "--constraint")):
                    raise ValueError("use a flattened pinned requirements file")
        proc = subprocess.run([str(SCANNER),"scan","source","--no-resolve","--all-packages",
                               "--format","json","--lockfile",str(path)], cwd=folder,
                              capture_output=True, timeout=120)
        if proc.returncode not in (0,1):
            raise ValueError("OSV exit " + str(proc.returncode))
        results = json.loads(proc.stdout)["results"]
        packages = [p for result in results for p in result["packages"]]
        if not packages:
            raise ValueError("no resolved packages")
        issues = []
        for p in packages:
            pkg = p["package"]
            if not pkg.get("version"):
                raise ValueError("missing package version")
            for v in p.get("vulnerabilities", []):
                ids = [v["id"], *v.get("aliases", [])]
                issues.append(dict(package=pkg["name"], version=pkg["version"],
                                   advisory=v["id"], cves=sorted(set(filter(CVE.fullmatch, ids)))))
        if proc.returncode and not issues:
            raise ValueError("unparsed findings")
        return dict(packages=len(packages), issues=issues, partial=partial)


def inventory(revision):
    entries = subprocess.check_output(["git","ls-tree","-rz","--full-tree",revision])
    files = {}
    for row in entries.split(b"\0"):
        if row:
            info, path = row.split(b"\t",1)
            mode, _, oid = info.decode().split()
            files[path.decode("utf8")] = (mode,oid)
    return files


def assess(revision, report, offline=False):
    trace, blocks, scans, warnings = [], [], [], []
    files = inventory(revision)
    opened = {}
    for finding in report.get("findings", []):
        if finding["status"] == "open":
            aliases = finding.get("cves", [])
            if not isinstance(aliases, list) or any(not CVE.fullmatch(i) for i in aliases):
                raise ValueError("invalid CVE aliases")
            for key in [finding["id"], *aliases]:
                if key.upper().startswith("CVE-") and not CVE.fullmatch(key):
                    raise ValueError("invalid CVE ID")
                opened.setdefault(key, []).append(finding)
    ids = set(filter(CVE.fullmatch, opened))
    for path,(mode,oid) in files.items():
        prefix, _, name = path.rpartition("/")
        if name in MANIFESTS:
            folder = prefix
            while not any((folder + "/" if folder else "") + lock in files for lock in MANIFESTS[name]):
                if not folder:
                    warnings.append("verify dependency coverage manually: " + path)
                    break
                folder = folder.rpartition("/")[0]
        if name not in LOCKS and not re.fullmatch(r"requirements(?:[-_.][a-zA-Z0-9_-]+)?\.txt",name):
            continue
        try:
            if mode not in ("100644","100755"):
                raise ValueError("nonregular manifest")
            data = cached("osv-2.8.0-v2:"+oid+":"+name, lambda: scan_blob(oid,name), trace, offline)
            if data["partial"]:
                warnings.append("verify unpinned or conditional requirements: "+path)
            scans.append(dict(path=path, **data))
            for issue in data["issues"]:
                ids.update(issue["cves"])
                matches = opened.get(issue["advisory"], [])
                for cve in issue["cves"]:
                    matches = matches + opened.get(cve, [])
                if not matches:
                    blocks.append("review required: "+issue["advisory"]+" "+path)
                for finding in matches:
                    for cve in issue["cves"]:
                        if finding not in opened.setdefault(cve, []):
                            opened[cve].append(finding)
        except Exception as exc:
            blocks.append("OSV unknown: "+path+" "+str(exc))
    if warnings and not evidence(report.get("dependencyReview")):
        blocks.append("manual dependency evidence required")
    scores, known, version = {}, None, None
    if ids:
        try:
            feed = cached("kev",catalog,trace,offline)
            known, version = set(feed["ids"]), feed["version"]
            if not known:
                raise ValueError("empty catalog")
        except Exception as exc:
            known = None
            blocks.append("KEV unknown: "+str(exc))
        ordered = sorted(ids)
        for start in range(0,len(ordered),50):
            batch = ordered[start:start+50]
            try:
                scores.update(cached("epss:"+",".join(batch), lambda: probabilities(batch),trace,offline))
            except Exception as exc:
                warnings.append("EPSS unknown: "+str(exc))
    priority = []
    for cve in sorted(ids):
        hit = cve in known if known is not None else None
        if hit and (not opened.get(cve) or any(not evidence(f.get("mitigation"))
                                              for f in opened[cve])):
            blocks.append("unmitigated KEV: "+cve)
        priority.append(dict(cve=cve, kev=hit, epss=scores.get(cve)))
    priority.sort(key=lambda x: (bool(x["kev"]), (x["epss"] or {}).get("probability",-1)),reverse=True)
    return dict(revision=revision, scans=scans, kevVersion=version, priority=priority,
                warnings=warnings, blocks=blocks, cache=trace, day=today())
