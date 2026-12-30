Verification is collected in the [Phase 6 report](https://github.com/ama-newt-bot/gln-gaussian-core/blob/openclaw/phase6-core-comparator/verification/phase6/README.md), with raw [comparator.log](https://raw.githubusercontent.com/ama-newt-bot/gln-gaussian-core/openclaw/phase6-core-comparator/verification/phase6/comparator.log) and [comparator.time](https://raw.githubusercontent.com/ama-newt-bot/gln-gaussian-core/openclaw/phase6-core-comparator/verification/phase6/comparator.time).

Three review entry points:

1. The [selection manifest](https://github.com/ama-newt-bot/gln-gaussian-core/blob/openclaw/phase6-core-comparator/selection-manifest.json) records the 104 selected original blocks, source ranges, dependency reasons, and emitted interstitial.
2. The same manifest records the exact hashed supplement from three pinned core files, its placement after original blocks, and original-presence checks preventing duplicate declarations.
3. The [46-target configuration](https://github.com/ama-newt-bot/gln-gaussian-core/blob/openclaw/phase6-core-comparator/comparator.json) adds 41 helpers because 39 are sorries in the original and two are differing internal proofs; explicit targets strengthen statement and permitted-axiom checking without editing those proofs.

Are the two documented guide deviations—the exact supplement and 46 targets—acceptable in this form?
