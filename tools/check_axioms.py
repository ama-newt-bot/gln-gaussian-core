"""Check `#print axioms` output from CoreAudit. Usage: check_axioms.py audit.log"""
import re
import sys

ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
EXPECTED = {
    "GaussianFoundations.Main.riemann",
    "GaussianFoundations.Points.main",
    "GaussianFoundations.Points.scalarsExist",
    "GaussianFoundations.Points.hardExampleExists",
    "audit_categoriesGiveWeil",
    "MainClauses.ArithmeticGeometry.Zeros.presentationsExist_holds",
}
text = open(sys.argv[1], encoding="utf-8").read()
found = {n: set() for n in re.findall(r"'([^']+)' does not depend on any axioms", text)}
for name, axioms in re.findall(r"'([^']+)' depends on axioms:\s*\[([^\]]*)\]", text):
    found[name] = {a.strip() for a in axioms.split(",") if a.strip()}
bad = {n: a - ALLOWED for n, a in found.items() if a - ALLOWED}
missing = EXPECTED - set(found)
for name in sorted(found):
    print(name, sorted(found[name]))
if bad or missing:
    sys.exit(f"FAILED: disallowed={bad} missing={sorted(missing)}")
print("OK: only the three standard axioms are used")
