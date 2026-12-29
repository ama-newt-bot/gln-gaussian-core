"""Print a nanoda config, or with --list the key theorems to export.

Usage: nanoda_config.py [--forbid AXIOM] EXPORT_FILE [DECLARATION_TO_PRINT...]
       nanoda_config.py --list
"""
import json
import sys

sys.dont_write_bytecode = True
THEOREMS = [
    "GaussianFoundations.Main.riemann",
    "GaussianFoundations.Points.main",
    "GaussianFoundations.Points.scalarsExist",
    "GaussianFoundations.Points.hardExampleExists",
    "audit_categoriesGiveWeil",
    "MainClauses.ArithmeticGeometry.Zeros.presentationsExist_holds",
]
args = sys.argv[1:]
if args == ["--list"]:
    print(*THEOREMS)
    sys.exit()
axioms = ["propext", "Classical.choice", "Quot.sound"]
if args[0] == "--forbid":
    axioms.remove(args[1])
    args = args[2:]
export, shown = args[0], args[1:] or [*THEOREMS, "RiemannHypothesis"]
print(json.dumps({
    "export_file_path": export,
    "use_stdin": False,
    "num_threads": 4,
    "stack_size_bytes": 1 << 30,
    "permitted_axioms": axioms,
    "unpermitted_axiom_hard_error": True,
    "nat_extension": True,
    "string_extension": True,
    "pp_declars": shown,
    "pp_to_stdout": True,
    "pp_options": {"proofs": False},
    "print_success_message": True,
}, indent=2))
