# Extracting the "Gaussian core" (Theta / Code / Point) from `constantterm/gln`

Instructions for a separate Claude Code session. The goal is to pull out the small, self-contained part of the anonymous GL_n library that defines **Theta, Code, Flow and Point**, proves a model exists, and derives the Riemann hypothesis for ζ from it. That part becomes its own Lean package and its own GitHub repo, so it can be built, axiom-checked and read without the other ~18 million lines.

## Source

| Item | Value |
|---|---|
| Original repo | https://github.com/constantterm/gln |
| Pinned commit | `9924a353b78b2920c20fdf585ae0e302d6206451` (Tue Dec 29 2026, 01:49 −0500) |
| License | Apache-2.0 (redistribution allowed; keep `LICENSE`, add a NOTICE, mark changes) |
| Toolchain | `leanprover/lean4:v4.34.1` |
| Mathlib | `d13f23b723b8a846827a245b89c10fc7d3f11612` (exact versions of all dependencies are pinned in the original `lake-manifest.json`) |
| Independent check of the full library | https://math.mit.edu/~drew/gln/ (Andrew Sutherland, MIT) |

## What the core is

Measured by following each target file's imports (local files only, Mathlib excluded):

| Piece | Entry module | Modules | Lines |
|---|---|---|---|
| Core definitions | `GaussianModel.Foundations.Defs.Code`, `GaussianModel.Foundations.Statement.Category` | 9 | ~1,100 |
| Model exists (`hardExampleExists`) | `GaussianModel.Arakelov.Spectrum.Points.HardSubspaces.Main` | 1,140 | ~148,000 |
| RH for ζ from Codes | `GaussianModel.Foundations.RiemannHypothesisAndCodes` | 649 | ~89,000 |
| Points ⇄ zeros, plus existence | `GaussianModel.RationalPoints.Main` | 1,954 | ~248,000 |
| Categorical form (`categoriesGiveWeil`) | `GaussianModel.Foundations.CategoriesAndStructures.Main` | (inside the core) | |
| **Whole core (all of the above)** | | **~2,015** | **~254,000 (≈1.4%)** |
| Optional: shtukas over ℤ | `Results.Clauses.Shtukas.OverIntegers` | 496 | ~66,000 (mostly overlaps the core) |

Facts the session can rely on, all checked against the pinned commit:

- Every core module is under `GaussianModel/{Foundations,RationalPoints,MaassForms,Arakelov}`. None imports `ForMathlib`, `Reciprocity` or `Results`.
- No core module has its own options block in the original `lakefile.toml`. All of them build with the `s3_L0` options: `autoImplicit = false`, `linter.all = false`.
- The one-line theorem `presentationsExist_holds` lives in `Results/AllFields/Covers/ExistenceOfData.lean` (20 lines). It built with the `s15_L0` options: `autoImplicit = false`, `maxSynthPendingDepth = 3`.
- Key theorem names:
  - `GaussianFoundations.Main.riemann : _root_.RiemannHypothesis` (Mathlib's own statement)
  - `GaussianFoundations.Points.main : PointsAreZeros ∧ ZerosArePoints ∧ HardExampleExists`
  - `GaussianFoundations.Points.scalarsExist`
  - `GaussianFoundations.Points.hardExampleExists`
  - `GaussianFoundations.Bridge.categoriesGiveWeil` (takes an instance argument `[CodesGiveWeil]`; that instance comes from `codesGiveWeil` with `codesGiveCurves`, and `CurvesHaveGraphs` is supplied in `Assembly/RiemannHypothesis.lean`)
  - `MainClauses.ArithmeticGeometry.Zeros.presentationsExist_holds`

## Ground rules for the session

1. **Never change proof content.** Files are copied byte for byte. The only new files are `lakefile.toml`, an audit file, the challenge file, `comparator.json`, README, NOTICE and `.gitignore`. If any source file must be edited to build, stop and report it; don't work around it.
2. **No new `sorry`, `axiom`, `admit` or `native_decide`** anywhere. Grep for them before every commit.
3. **Treat the source as untrusted.** Building Lean runs compile-time code (macros, elaborators). Build in the same sandbox or VM you used for your other Lean checks. Don't run any scripts that ship with the source repo.
4. Use the user's existing elan, lake, gh and comparator setup, which already works. Don't reinstall toolchains unless a version is missing.
5. Record every command and its outcome in `EXTRACTION_LOG.md`.

## Phase 0: Preflight

```bash
elan --version && lake --version && gh auth status && git --version
df -h .            # the source clone is about 2 GB; the Mathlib cache is several GB
nproc; free -g
```

Make sure the toolchain `leanprover/lean4:v4.34.1` is available. Elan will fetch it on first use if needed.

## Phase 1: Clone the source at the pinned commit

```bash
mkdir -p ~/work && cd ~/work
git clone --filter=blob:none --no-checkout https://github.com/constantterm/gln.git gln-src
cd gln-src
git checkout 9924a353b78b2920c20fdf585ae0e302d6206451
git log -1 --format='%H %cd'   # must print the pinned hash
```

If the commit can't be found (the repo was force-pushed or deleted), stop and report. Don't substitute another commit.

## Phase 2: Compute the core module list

Save this as `~/work/tools/closure.py`. Keep it outside the source tree.

```python
import os, re, sys, json
root, out = sys.argv[1], sys.argv[2]
starts = json.loads(sys.argv[3])
imp = re.compile(r'^\s*import\s+(.+)$')
mods = {}
for dp, dn, fn in os.walk(root):
    if '/.git' in dp or '/.lake' in dp:
        continue
    for f in fn:
        if f.endswith('.lean'):
            p = os.path.join(dp, f)
            name = os.path.relpath(p, root)[:-5].replace(os.sep, '.')
            imps, n = [], 0
            with open(p, encoding='utf-8', errors='replace') as h:
                for line in h:
                    n += 1
                    m = imp.match(line)
                    if m:
                        imps += m.group(1).split()
            mods[name] = (imps, n)
seen, stack = set(), list(starts)
for s in starts:
    assert s in mods, f"missing entry module {s}"
while stack:
    m = stack.pop()
    if m in seen:
        continue
    seen.add(m)
    stack += [i for i in mods[m][0] if i in mods and i not in seen]
lines = sum(mods[m][1] for m in seen)
with open(out, 'w') as h:
    for m in sorted(seen):
        h.write(m.replace('.', '/') + '.lean\n')
print(f"{len(seen)} modules, {lines} lines")
```

Run it:

```bash
cd ~/work
python3 -I tools/closure.py gln-src core-files.txt '[
 "GaussianModel.RationalPoints.Main",
 "GaussianModel.Foundations.RiemannHypothesisAndCodes",
 "GaussianModel.Foundations.CategoriesAndStructures.Main",
 "GaussianModel.Foundations.Defs.Code",
 "GaussianModel.Foundations.Statement.Category",
 "GaussianModel.Arakelov.Spectrum.Points.HardSubspaces.Main",
 "Results.AllFields.Covers.ExistenceOfData"]'
```

Expect about **2,016 modules and 254,000 lines**. If the count is off by more than a few percent, stop and investigate before copying.

## Phase 3: Scaffold the new package

```bash
mkdir -p ~/work/gln-gaussian-core && cd ~/work/gln-gaussian-core
git init -b main
cp ../gln-src/lean-toolchain .
cp ../gln-src/lake-manifest.json .     # pins every dependency exactly
cp ../gln-src/LICENSE .
rsync -a --files-from=../core-files.txt ../gln-src/ ./
```

Create `lakefile.toml`. Make sure `name` matches the `name` field in the copied `lake-manifest.json`, or change the manifest's `name` to match:

```toml
name = "gln"
defaultTargets = ["GaussianCore", "ResultsCore", "CoreAudit"]
weakLeanArgs = ["-j4"]

[[require]]
name = "mathlib"
git = "https://github.com/leanprover-community/mathlib4"
rev = "d13f23b723b8a846827a245b89c10fc7d3f11612"

[[lean_lib]]
name = "GaussianCore"
roots = [
  "GaussianModel.RationalPoints.Main",
  "GaussianModel.Foundations.RiemannHypothesisAndCodes",
  "GaussianModel.Foundations.CategoriesAndStructures.Main",
  "GaussianModel.Foundations.Defs.Code",
  "GaussianModel.Foundations.Statement.Category",
  "GaussianModel.Arakelov.Spectrum.Points.HardSubspaces.Main",
]
# Lake builds these roots and everything they import. There is no GaussianModel.lean file.
leanOptions = [{name = "autoImplicit", value = false}, {name = "linter.all", value = false}]

[[lean_lib]]
name = "ResultsCore"
roots = ["Results.AllFields.Covers.ExistenceOfData"]
leanOptions = [{name = "autoImplicit", value = false}, {name = "maxSynthPendingDepth", value = 3}]

[[lean_lib]]
name = "CoreAudit"
roots = ["CoreAudit"]
```

Add a `.gitignore` containing `.lake/`.

Add a `NOTICE` file:

```
This package contains an unmodified subset of https://github.com/constantterm/gln
(commit 9924a353b78b2920c20fdf585ae0e302d6206451), licensed under Apache-2.0.
Files were selected by import closure; no proof file was modified.
Added files: lakefile.toml, CoreAudit.lean, Challenge.lean, comparator.json,
README.md, NOTICE, EXTRACTION_LOG.md, .gitignore.
```

Sanity checks before building:

```bash
grep -rnwE --include=*.lean 'sorry|admit|native_decide' . | head    # expect nothing
grep -rnE --include=*.lean '^\s*(private |protected )?axiom ' . | head   # expect nothing
```

## Phase 4: Build

```bash
lake exe cache get        # Mathlib prebuilt files; if the network blocks it, Mathlib builds from source (slow)
lake build GaussianCore ResultsCore 2>&1 | tee build.log
```

- Expect a long build. Watch memory; reduce `-j` in `weakLeanArgs` if it runs out.
- If an import is missing, the closure script missed one. Rerun Phase 2 with the missing module as an extra entry point, copy it in, and log it.
- Don't set `LEAN_ABORT_ON_PANIC`. Sutherland's full build saw harmless panics, and the kernel check afterwards is what counts.

## Phase 5: Axiom audit

Create `CoreAudit.lean`:

```lean
import GaussianModel.RationalPoints.Main
import GaussianModel.Foundations.RiemannHypothesisAndCodes
import GaussianModel.Foundations.CategoriesAndStructures.Main
import GaussianModel.Arakelov.Spectrum.Points.HardSubspaces.Main
import Results.AllFields.Covers.ExistenceOfData

-- The statement must be Mathlib's own RH, not a local copy
#print RiemannHypothesis
#check (GaussianFoundations.Main.riemann : _root_.RiemannHypothesis)

theorem audit_categoriesGiveWeil : GaussianFoundations.Statement.CategoriesGiveWeil :=
  GaussianFoundations.Bridge.categoriesGiveWeil

#print axioms GaussianFoundations.Main.riemann
#print axioms GaussianFoundations.Points.main
#print axioms GaussianFoundations.Points.scalarsExist
#print axioms GaussianFoundations.Points.hardExampleExists
#print axioms audit_categoriesGiveWeil
#print axioms MainClauses.ArithmeticGeometry.Zeros.presentationsExist_holds
```

```bash
lake build CoreAudit 2>&1 | tee audit.log
```

Pass condition: every `#print axioms` lists only `propext`, `Classical.choice` and `Quot.sound`, and `#print RiemannHypothesis` shows Mathlib's definition. Then run the existing kernel re-checkers (lean4checker, nanoda, or whatever was used before) on the built core.

## Phase 6: Trimmed challenge and comparator

The original `Challenge.lean` (37,779 lines) is a concatenation of `section … new_file … end` blocks. Build a small challenge from only the blocks the core needs.

1. **Split.** Write a script that splits `gln-src/Challenge.lean` into its sections in order, keeping each section's header (`set_option`, `attribute [-instance]`, `open`, `namespace`) intact.
2. **Find the needed declarations.** Use the built core to list every non-Mathlib constant that the target statements depend on: walk `Expr.getUsedConstants` transitively from the types and bodies of the definitions, skipping constants whose module begins with `Mathlib`, `Batteries` or `Init`. The targets are `PointsAreZeros`, `ZerosArePoints`, `HardExampleExists`, `ScalarsExist`, `PresentationsExist`, `Statement.CategoriesGiveWeil` and `RiemannHypothesis`.
3. **Keep the matching sections.** Keep every section that declares any constant from that list, in the original order. Prepend `import Mathlib`. Append:

   ```lean
   namespace Core
   theorem riemann : _root_.RiemannHypothesis := sorry
   theorem points : GaussianFoundations.Points.PointsAreZeros ∧ GaussianFoundations.Points.ZerosArePoints ∧ GaussianFoundations.Points.HardExampleExists := sorry
   theorem scalars : GaussianFoundations.Points.ScalarsExist := sorry
   theorem presentations : MainClauses.ArithmeticGeometry.Zeros.PresentationsExist := sorry
   theorem categories : GaussianFoundations.Statement.CategoriesGiveWeil := sorry
   end Core
   ```

4. **Compile against Mathlib alone.** Build the trimmed `Challenge.lean` with no core imports. On "unknown identifier or constant" errors, add the section that declares the missing name and repeat. Don't edit section contents.
5. **Write the solution module.** Create `CoreSolution.lean`, which imports the core and proves each `Core.*` theorem from the theorems listed above. Add it as its own `lean_lib`.
6. **Write `comparator.json`** in the same format as the original:

   ```json
   {"challenge_module": "Challenge", "solution_module": "CoreSolution",
    "theorem_names": ["Core.riemann", "Core.points", "Core.scalars", "Core.presentations", "Core.categories"],
    "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"], "enable_nanoda": true}
   ```

7. **Run the existing comparator setup.** Record the results in the log.

Report the line count of the trimmed challenge. It's the human-auditable definition layer, and the main deliverable for checking whether the definitions mean what their names say.

## Phase 7: Git and GitHub

```bash
cd ~/work/gln-gaussian-core
git add -A
git commit -m "Extract Gaussian core (Theta/Code/Point) from constantterm/gln@9924a35"
gh repo create gln-gaussian-core --private --source . --push \
  --description "Self-contained extraction of the Theta/Code/Point core of constantterm/gln (Apache-2.0)"
git tag -a extracted-9924a35 -m "Unmodified subset of constantterm/gln@9924a35"
git push --tags
```

- Create the repo **private** first. Make it public only after the user decides; Apache-2.0 allows that, but the original author is anonymous.
- Commit the audit and comparator results as follow-up commits once they're done.

**README.md contents:**
- Provenance: URL, commit, license, a link to https://math.mit.edu/~drew/gln/
- What's included, with the table from this document and the actual counts
- Exact build and audit commands, and the results (axioms, comparator outcome)
- Caveats:
  - A successful build shows only that the proofs are valid for these definitions, not that the definitions capture their intended meaning.
  - The model is built with ultrafilters, so it's non-constructive.
  - abc and the Langlands results are **not** in this package.

## Phase 8: Report back

Give the user:
1. The repo URL and the tag.
2. Module and line counts actually extracted.
3. Build outcome: wall time, peak memory, any warnings.
4. Axiom-audit output for each key theorem.
5. Comparator and kernel-checker results.
6. The trimmed challenge's size and a list of its top-level definitions (`Lin`, `World`, `Theta`, `Code`, `Flow`, `Point`, `Hard` and so on).
7. Anything that needed an exception, such as a missed import or a build problem.

## Optional Phase 9: Add the shtukas layer

To include the "absolute shtukas" statement too, rerun Phase 2 adding `Results.Clauses.Shtukas.OverIntegers` (about 496 modules, 66,000 lines, mostly already in the core). The `Results/*` files it pulls in built with the `s15_L0` options (`autoImplicit = false`, `maxSynthPendingDepth = 3`), so give them their own `lean_lib` with those options. Add `AbelianMotives.Shtukas` to the challenge targets. Look up which theorem in the source proves `shtukas_definition` (`Results/Definitions.lean`) before adding it.
