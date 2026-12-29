# gln-gaussian-core

A self-contained extraction of the "Gaussian core" (the definitions of **Theta**,
**Code**, **Flow** and **Point**, and the results built directly on them) from the
anonymous Lean 4 library [`constantterm/gln`](https://github.com/constantterm/gln).

The aim is a package small enough to build, axiom-check and read without the rest
of the original library, which is about 18 million lines.

> **Status: first build in progress.** The Lean sources are in place, identical to the
> original. The core definitions (9 modules) build on Lean 4.34.1. The full build and the
> axiom audit have not finished yet. Progress is recorded in
> [EXTRACTION_LOG.md](EXTRACTION_LOG.md).

## Provenance

| | |
|---|---|
| Source | https://github.com/constantterm/gln |
| Pinned commit | `9924a353b78b2920c20fdf585ae0e302d6206451` |
| License | Apache-2.0 (see [LICENSE](LICENSE) and [NOTICE](NOTICE)) |
| Independent check of the full library | https://math.mit.edu/~drew/gln/ |

This repository is not affiliated with the original author.

## Branches

| Branch | Lean | Mathlib | Contents |
|---|---|---|---|
| `main` | 4.34.1 | `v4.34.1` (`d13f23b7`) | Source files byte-for-byte identical to the original |
| `lean-v4.36.0` (planned) | 4.36.0 | `v4.36.0` (`fc4f59e5`) | Port; any changes to source files are listed in `PORTING.md` |

## Contents

The whole-core row is measured; the others are estimates from the plan.

| Piece | Modules | Lines |
|---|---|---|
| Core definitions | 9 | ~1,100 |
| Model exists (`hardExampleExists`) | 1,140 | ~148,000 |
| Riemann hypothesis for ζ from Codes (`Main.riemann`) | 649 | ~89,000 |
| Points ⇄ zeros, plus existence (`Points.main`) | 1,954 | ~248,000 |
| **Whole core** (the pieces overlap) | **2,016** | **254,486** |

## What a successful check would and would not show

- It would show that the proofs are valid *for these definitions*. It would not show
  that the definitions mean what their names suggest; that takes human reading, which
  the planned trimmed `Challenge.lean` is meant to make practical.
- The model is built with ultrafilters, so it is non-constructive.
- The original library's abc and Langlands results are **not** in this package.

## Documentation

- [Extraction plan](docs/gln_core_extraction_instructions.md)
- [Extraction log](EXTRACTION_LOG.md)

Build and audit instructions will be added once they have been run successfully.
