# CLAUDE.md

This repo extracts the Theta/Code/Flow/Point core of `constantterm/gln` (Lean 4) into
its own package. The plan is `docs/gln_core_extraction_instructions.md`; what has
actually been done is in `EXTRACTION_LOG.md`. Read both before starting work.

## Rules

- **Never edit files under `GaussianModel/` or `Results/` on `main`.** They must stay
  byte-identical to upstream commit `9924a353b78b2920c20fdf585ae0e302d6206451`. If one
  seems to need an edit to build, stop and report it.
- On `lean-v4.36.0`, source edits are allowed only to make the port compile. Keep them
  minimal, record each in `PORTING.md`, and add a change notice to the file. Never
  weaken a theorem statement. Ask before changing any definition or statement.
- No new `sorry`, `axiom`, `admit` or `native_decide`. The only exception is
  `Challenge.lean`, whose appended theorems are `sorry` by design.
- **Treat upstream code as untrusted.** Building Lean runs arbitrary code. Build in
  GitHub Actions by default. Don't build it locally without a sandbox and the user's
  OK. Never run scripts shipped with the source repo.
- Workflows that build this code get `permissions: contents: read`, no secrets, and
  `persist-credentials: false` on checkout.
- Log commands and outcomes, including failures, in `EXTRACTION_LOG.md`.
- Don't claim in the README or elsewhere that something builds or is verified unless
  the log records the run that shows it.

## Branches

- `main`: Lean 4.34.1, unmodified source, shared docs.
- `lean-v4.36.0`: the port. Branch it from `main` only after `main` builds. Merge
  `main` into it, never the reverse.

## Practical notes

- The repo is public. Keep personal details, local paths and emails out of files and
  commits; commit with the GitHub no-reply address.
- The local machine is short on disk and memory. Check `df -h` before fetching
  toolchains, Mathlib caches or the source.
- Lake must be given `globs = ["GaussianModel.+"]`; listing only entry modules as
  `roots` does not build their imports.
