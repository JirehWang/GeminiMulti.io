"""Public fixtures only. No remote repository or installed vulnerable package."""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

cli = [sys.executable, "-I", str(Path(__file__).resolve().with_name("gate.py"))]
with tempfile.TemporaryDirectory() as folder:
    root = Path(folder)
    def run(*cmd):
        return subprocess.check_output(cmd, cwd=root, text=True).strip()
    run("git","init","-q")
    (root/"requirements.txt").write_text("requests==2.25.0\n", encoding="ascii")
    run("git","add","requirements.txt")
    run("git","-c","user.name=QA","-c","user.email=qa@example.invalid","commit","-qm","public fixture")
    path = Path(run(*cli,"init"))
    report = json.loads(path.read_text())
    report.update(author="fixture", scope="test", highRisk=False, coverage="complete",checksPassed=True,
                  findings=[dict(id="CVE-2021-44228",status="open",evidence="synthetic",
                  vector="CVSS:4.0/AV:N/AC:H/AT:P/PR:H/UI:A/VC:L/VI:N/VA:N/SC:N/SI:N/SA:N")])
    for row in report["areas"].values():
        row.update(status="pass",evidence="synthetic")
    path.write_text(json.dumps(report))
    (root/"requirements.txt").write_text("changed working tree")
    checked = subprocess.run([*cli,"check"],cwd=root,capture_output=True,text=True)
    print(checked.stderr[:700])
    assert checked.returncode == 1
    result = json.loads(checked.stderr)
    assert result["decision"] == "block" and "unmitigated KEV: CVE-2021-44228" in result["reasons"]
    intel = result["intelligence"]
    assert intel["scans"][0]["issues"][0]["version"] == "2.25.0"
    assert any(i["kev"] and i["epss"] for i in intel["priority"])
    replay = subprocess.run([*cli,"scan","--offline"],cwd=root,capture_output=True,text=True)
    saved = json.loads(replay.stdout)
    assert replay.returncode == 1 and saved["priority"] == intel["priority"]
    assert saved["blocks"] == intel["blocks"] and all(t[1]=="cached" for t in saved["cache"])
    print("PASS live OSV / KEV / EPSS / committed snapshot / offline replay")
    lock = dict(name="fixture",lockfileVersion=3,packages={
        "":dict(name="fixture",dependencies={"is-number":"7.0.0"}),
        "node_modules/is-number":dict(version="7.0.0",
        resolved="https://registry.npmjs.org/is-number/-/is-number-7.0.0.tgz")})
    (root/"package-lock.json").write_text(json.dumps(lock))
    run("git","rm","--cached","requirements.txt")
    run("git","add","package-lock.json")
    run("git","-c","user.name=QA","-c","user.email=qa@example.invalid","commit","-qm","npm fixture")
    report.update(revision=run("git","rev-parse","HEAD"), findings=[])
    Path(run(*cli,"init")).write_text(json.dumps(report))
    run(*cli,"check")
    print("PASS npm release check")
