#!/usr/bin/env bash
# Heavy-runner only: run the comparator's suite, then prove two bad inputs fail.
# Usage: COMPARATOR_SRC=/path/to/comparator tools/heavy_comparator_selftests.sh
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
: "${COMPARATOR_SRC:?set COMPARATOR_SRC to the pinned comparator checkout}"
[ -f "$COMPARATOR_SRC/runtests.lean" ] || { echo "missing $COMPARATOR_SRC/runtests.lean" >&2; exit 2; }
command -v comparator >/dev/null || { echo "comparator is not on PATH" >&2; exit 2; }

(
  cd "$COMPARATOR_SRC"
  lean --run runtests.lean
)

run_dir=$(mktemp -d "${TMPDIR:-/tmp}/gln-phase6-selftests.XXXXXXXX")
trap 'rm -rf -- "$run_dir"' EXIT

make_project() {
  local project=$1
  mkdir -p "$project"
  cp "$repo/lean-toolchain" "$project/lean-toolchain"
  cat > "$project/lakefile.toml" <<'TOML'
name = "phase6Negative"

[[lean_lib]]
name = "Challenge"

[[lean_lib]]
name = "Solution"
TOML
}

write_config() {
  local project=$1 theorem=$2
  python3 - "$project" "$theorem" <<'PY'
import json
from pathlib import Path
import sys
root = Path(sys.argv[1])
config = {
    "challenge_module": "Challenge",
    "solution_module": "Solution",
    "theorem_names": [sys.argv[2]],
    "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"],
    "enable_nanoda": True,
}
(root / "comparator.json").write_text(json.dumps(config, indent=2) + "\n", encoding="utf-8")
PY
}

# Each case is a distinct Lake project. The comparator's own lake build therefore
# resolves Challenge and Solution without external olean files or search-path overrides.
wrong="$run_dir/wrong-project"
make_project "$wrong"
write_config "$wrong" Core.phase6_wrong_statement
cat > "$wrong/Challenge.lean" <<'LEAN'
theorem Core.phase6_wrong_statement : False := sorry
LEAN
cat > "$wrong/Solution.lean" <<'LEAN'
theorem Core.phase6_wrong_statement : True := trivial
LEAN

disallowed="$run_dir/disallowed-project"
make_project "$disallowed"
write_config "$disallowed" Core.phase6_disallowed_axiom
cat > "$disallowed/Challenge.lean" <<'LEAN'
theorem Core.phase6_disallowed_axiom : True := trivial
LEAN
cat > "$disallowed/Solution.lean" <<'LEAN'
axiom Phase6Disallowed : True

theorem Core.phase6_disallowed_axiom : True := Phase6Disallowed
LEAN

run_comparator() {
  local project=$1 log=$2
  (cd "$project" && lake env comparator comparator.json) > "$log" 2>&1
}

check_infrastructure() {
  local log=$1
  if grep -Eiq 'must be contained in root directory|unknown (module|package)|module .*not found|no such file|error:.*(root|module|package)' "$log"; then
    echo "comparator negative case had an infrastructure/module failure: $log" >&2
    cat "$log" >&2
    exit 1
  fi
}

if run_comparator "$wrong" "$run_dir/wrong.log"; then
  echo "comparator accepted a wrong statement" >&2
  exit 1
fi
if grep -qx 'Your solution is okay!' "$run_dir/wrong.log"; then
  echo "comparator reported success for a wrong statement" >&2
  exit 1
fi
cat "$run_dir/wrong.log"
check_infrastructure "$run_dir/wrong.log"
grep -Eq 'Core\.phase6_wrong_statement|False|True' "$run_dir/wrong.log" || {
  echo "wrong-statement rejection did not identify the test statement" >&2
  exit 1
}
grep -Eiq 'different|mismatch|not.*(equal|same)|statement do not match|type' "$run_dir/wrong.log" || {
  echo "wrong-statement rejection did not report a statement/type mismatch" >&2
  exit 1
}

if run_comparator "$disallowed" "$run_dir/disallowed.log"; then
  echo "comparator accepted a disallowed axiom" >&2
  exit 1
fi
if grep -qx 'Your solution is okay!' "$run_dir/disallowed.log"; then
  echo "comparator reported success for a disallowed axiom" >&2
  exit 1
fi
cat "$run_dir/disallowed.log"
check_infrastructure "$run_dir/disallowed.log"
grep -q 'Phase6Disallowed' "$run_dir/disallowed.log" || {
  echo "disallowed-axiom rejection did not identify Phase6Disallowed" >&2
  exit 1
}

echo "OK: comparator own suite passed; wrong statement and disallowed axiom were rejected"
