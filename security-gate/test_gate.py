import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
import gate
import intelligence as intel
from unittest.mock import patch

BASE = "CVSS:4.0/AV:N/AC:L/AT:N/PR:L/UI:N/VC:H/VI:H/VA:H/SC:N/SI:N/SA:N"
APPROVAL = dict(owner="owner", reason="mitigated", expires="2099-01-01")


class GateTests(unittest.TestCase):
    def setUp(self):
        self.r = dict(revision="abc", coverage="complete", author="dev", scope="fixture",
                      highRisk=True, checksPassed=True, findings=[],
                      review=dict(reviewer="qa", evidence="review-1"),
                      areas={k:dict(status="pass", evidence="test") for k in gate.AREAS})

    def decision(self):
        return gate.evaluate(self.r, "abc")["decision"]

    def test_cvss(self):
        f = dict(id="F", status="open", evidence="test", vector=BASE)
        self.r["findings"].append(f)
        self.assertEqual(gate.evaluate(self.r, "abc")["findings"], [["F", 8.7, "High"]])
        self.assertEqual(self.decision(), "block")
        f["exception"] = dict(APPROVAL, expires="2000-01-01")
        self.assertEqual(self.decision(), "block")
        f["exception"] = APPROVAL
        self.assertEqual(self.decision(), "allow")
        f["vector"] = BASE.replace("PR:L", "PR:N")
        self.assertEqual(self.decision(), "block")
        f["status"] = "fixed"
        with self.assertRaises(ValueError):
            self.decision()
        f["retest"] = "passed"
        self.assertEqual(self.decision(), "allow")

    def test_grades(self):
        for key, grade, decision in [("logging","A+","allow"),("config","A","allow"),
                                     ("input","B","block"),("access","B","block")]:
            self.r["areas"][key]["status"] = "fail"
            self.assertEqual(gate.evaluate(self.r, "abc")["grade"], grade)
            self.assertEqual(self.decision(), decision)
            self.r["areas"][key]["status"] = "pass"
        self.r["conditional"] = APPROVAL
        self.r["areas"]["access"]["status"] = "fail"
        self.assertEqual(self.decision(), "allow")
        self.r["areas"]["logging"]["status"] = "fail"
        self.assertEqual(self.decision(), "block")
        self.r["areas"]["input"]["status"] = "na"
        self.assertEqual(gate.evaluate(self.r, "abc")["score"], 70.59)

    def test_evidence(self):
        for field, bad in [("coverage","partial"),("revision","old"),("checksPassed",False),
                           ("findings",{}),("scope","")]:
            with self.assertRaises(ValueError):
                gate.evaluate(dict(self.r, **{field:bad}), "abc")
        self.r["review"]["reviewer"] = "dev"
        self.assertEqual(self.decision(), "block")
        self.r["areas"]["data"]["status"] = "unknown"
        with self.assertRaises(ValueError):
            self.decision()

    def test_push(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            def run(*cmd, ok=True):
                p = subprocess.run(cmd, cwd=root, capture_output=True, text=True, errors="replace")
                self.assertEqual(p.returncode == 0, ok, p.stderr)
                return p.stdout.strip()
            run("git","init","-q")
            run("git","init","--bare","remote.git")
            if "--installed" not in sys.argv:
                hook = root / ".git/hooks/pre-push"
                hook.write_text(f'#!/bin/sh\nexec "{Path(sys.executable).as_posix()}" -I "{Path(gate.__file__).as_posix()}" pre-push\n', newline="\n")
                run("git","config","core.hooksPath",hook.parent.as_posix())
            def commit():
                run("git","-c","user.name=QA","-c","user.email=test@example.invalid",
                    "commit","--allow-empty","-m","fixture")
            def push(ref, ok=True):
                run("git","push","remote.git","HEAD:refs/"+ref,ok=ok)
            commit()
            push("heads/dev")
            push("tags/v1.0.0",False)
            cli = [sys.executable,"-I",gate.__file__]
            path = Path(run(*cli,"init"))
            run(*cli,"check",ok=False)
            self.r["revision"] = run("git","rev-parse","HEAD")
            path.write_text(json.dumps(self.r))
            run(*cli,"check")
            push("tags/v1.0.0")
            push("heads/release/test")
            commit()
            push("heads/release/test",False)
            run("git","push","remote.git",":refs/tags/v1.0.0")

    def test_daily(self):
        with tempfile.TemporaryDirectory() as folder, patch.object(intel,"CACHE",Path(folder)):
            with patch.object(intel,"today",return_value="2026-12-01"):
                self.assertEqual(intel.cached("x",lambda:1,[],False),1)
                self.assertEqual(intel.cached("x",lambda:2,[],False),1)
            with patch.object(intel,"today",return_value="2026-12-02"):
                with self.assertRaises(ValueError):
                    intel.cached("x",lambda:3,[],True)
                self.assertEqual(intel.cached("x",lambda:3,[],False),3)

    def test_feed_failures_and_mitigation(self):
        cve = "CVE-2021-44228"
        finding = dict(id="local-1",cves=[cve],status="open")
        self.r["findings"] = [finding]
        with tempfile.TemporaryDirectory() as folder, patch.object(intel,"CACHE",Path(folder)), \
                patch.object(intel,"inventory",return_value={}), \
                patch.object(intel,"download",side_effect=TimeoutError):
            result = intel.assess("abc",self.r)
            self.assertIsNone(result["priority"][0]["kev"])
            self.assertIsNone(result["priority"][0]["epss"])
            self.assertTrue(result["blocks"])
            with patch.object(intel,"catalog",return_value=dict(ids=[cve],version="test")):
                self.assertIn("unmitigated KEV: "+cve,intel.assess("abc",self.r)["blocks"])
                finding["mitigation"] = "fixture retest"
                result = intel.assess("abc",self.r)
                self.assertFalse(result["blocks"])
                self.assertTrue(result["warnings"])

    def test_offline_without_osv(self):
        with tempfile.TemporaryDirectory() as folder, patch.object(intel,"CACHE",Path(folder)), \
                patch.object(intel,"inventory",return_value={"requirements.txt":("100644","abc")}):
            self.assertIn("OSV unknown",intel.assess("abc",self.r,True)["blocks"][0])


if __name__ == "__main__":
    unittest.main(argv=[sys.argv[0]], verbosity=2)
