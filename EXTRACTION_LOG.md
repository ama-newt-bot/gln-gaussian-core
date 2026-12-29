# Extraction log

Commands run and what happened, oldest first. Failures are recorded too. Phases refer
to [the plan](docs/gln_core_extraction_instructions.md).

## 2026-12-29: Preflight and setup (Phase 0)

No upstream Lean code has been built or run yet.

**Source**
- `gh api repos/constantterm/gln/commits/9924a353…`: the pinned commit exists, dated
  2026-12-29T06:49:26Z. GitHub reports the license as Apache-2.0.
- Upstream `lean-toolchain` is `leanprover/lean4:v4.34.1`. The Mathlib revision,
  `d13f23b7…`, is also Mathlib's `v4.34.1` tag.
- Upstream has no `NOTICE` file. `LICENSE` here is now an exact copy of upstream's; the
  previous one differed by a blank line.
- `lakefile.toml` checked for separate options on `GaussianModel` modules. They exist for
  `AbcAndZeta`, `RankTwo.*`, `Signature` and `FormsAsCovers.*`, all outside the
  directories the plan names for the core.

**Local tools**
- elan 4.4.0 with Lean 4.36.0 only. About 15 GB of disk free, 6 GB RAM, no swap.
- Lean 4.34.1 unpacks to 2,926 MiB. Measured by streaming the release archive, without
  installing it. It includes `leanchecker` but not `nanoda_bin`; 4.36.0 has both.
- Standalone `comparator` not found locally. It has been part of Lean since 4.35.0, as
  `lake comparator`.

**Lake configuration test** (three-line toy package, Lean 4.36.0)

| Configuration | Result |
|---|---|
| Entry module as `roots` (original plan) | Failed: imported module not built |
| `roots = ["A"]`, `globs = ["A.Main"]` | Failed: same error |
| `roots = ["A"]`, no globs | Failed: no `A.lean` |
| `roots = ["A"]`, `globs = ["A"]` | Failed: no `A.lean` |
| `roots = ["A"]`, all modules listed in `globs` | Built |
| `roots = ["A"]`, `globs = ["A.+"]` | Built; adopted |

Not yet tested on 4.34.1.

**Decisions**
- The repo stays public, and GitHub Actions is the main build environment.
- `main` holds the unmodified source on Lean 4.34.1. `lean-v4.36.0` will hold a port.

**Not yet checked:** module and line counts, the import closure, and any build.
