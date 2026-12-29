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

## 2026-12-29: Extraction (Phases 1 to 3)

- Sparse clone of upstream at the pinned commit: 432 MB, 59 s.
- `tools/closure.py`: **2,016 modules, 254,486 lines**. The only external imports are from
  Mathlib. By directory: `Foundations` 1,121, `RationalPoints` 759, `MaassForms` 123,
  `Arakelov` 12, `Results` 1.
- All 2,016 copies match the source by SHA-256.
- No `sorry`, `admit`, `native_decide`, `sorryAx` or `axiom` declarations.
- No `#eval`, `run_cmd`, `IO`, `initialize`, `unsafe`, `implemented_by`, `extern`, kernel
  bypass options or `Lean.Meta`/`Lean.Elab` code. There are tactic macros and notation.
  This was a text search, not a proof of safety.

## 2026-12-29: First builds and timings (Phase 4)

**Core definitions on Actions: passed.** `Defs.Code` and `Statement.Category`, 9 modules,
1,083 lines, Lean 4.34.1
([run](https://github.com/ghgit/gln-gaussian-core/actions/runs/52555990361)). This confirms
the glob configuration on 4.34.1.

**Core definitions locally: failed (timed out).** Stopped after 420 s with no module built.

| | GitHub Actions | Local |
|---|---|---|
| Machine | 4 CPUs, 16 GB RAM | 10 CPUs, 6 GB RAM, no swap |
| Queue and startup | 13 s | none |
| Clear disk space | 157 s (step since removed) | none |
| Install Lean | 13 s, every run | 232 s, once (alongside the source clone) |
| Get Mathlib | 92 s, every run | 416 s, once |
| Build 9 modules | **32 s** | **not finished in 420 s** (3 threads, sandboxed) |
| Peak memory used | 3,963 MiB | 1,640 MiB |
| Total | 317 s; about 160 s without the disk step | |

Why local is slow:
- Mathlib's compiled files are 6.1 GB. Locally the file cache stays at about 2 GB even with
  3.9 GB free, so files are evicted and re-read continuously (about 170 MB/s).
- It is not the sandbox: a bare `import Mathlib` outside it didn't finish in 200 s, twice.
- No cgroup limit is set. The cause is probably the host VM reclaiming memory; unconfirmed.
- A small import (`Mathlib.Data.Nat.Basic`) takes 7.6 s the first time and 1.6 s after.

**Which to use:** Actions for anything that builds the core. Local for editing, scanning,
and Lean files with small imports.

Other notes:
- The runner had 86 GB free before any cleanup, so the cleanup step was removed.
- The first local attempt failed because Lake writes hash files beside its dependencies.
  `tools/sandbox_build.sh --prepare` now does that once, building only Mathlib.

**Still to record:** the full build and axiom audit
([run](https://github.com/ghgit/gln-gaussian-core/actions/runs/52555996729), in progress), and
a second full run with `resume` on, to measure what the build cache saves.

**Local cleanup:** removed Lean 4.34.1, its Mathlib (`.lake`) and the matching download
cache, since local builds of the core aren't practical. This freed about 11 GB.
