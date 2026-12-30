# Phase 6 verification

`lake env comparator comparator.json` checked all 46 targets (five main statements
and 41 helper theorems) with Lean 4.34.1 and Comparator v4.34.0 in an isolated
networkless container. It exited 0 after **38:37.68** wall time; maximum RSS was
**11,975,480 KB**.

```text
nanoda kernel accepts the solution
Lean default kernel accepts the solution
Your solution is okay!
```

Permitted axioms were `propext`, `Quot.sound`, and `Classical.choice`.

Raw evidence:

- [comparator.log](comparator.log), 15,416 bytes, SHA256
  `9594b94c1410238bed27ddbaec9c26315010652259313294431e82d7881bde02`.
- [comparator.time](comparator.time), 782 bytes, SHA256
  `c6ddfa049fae5583f46b80a357dda4bf523e0f1e6a74e9d8bed4f716eb6484d9`.
- [stand.txt](stand.txt), 608 bytes, SHA256
  `cd255cbfdb3e7fbeb1bd3a2780f15025fcfa06df82101b35131569ad5daf695e`.

Challenge SHA256 was
`e373cc2b6ef1afb75e8aa8bc21aba1d2cb3b1de0d60419537c4430fdafbdaf0e`;
CoreSolution SHA256 was
`a70b340c826a0e9bc5d35f40b5018aab1b524f9094834c4ab5c4c25eff4dbf73`.
`stand.txt` records textual comparator.json differences but semantic equivalence
(`config inhaltsgleich: True`); byte equality of comparator.json is not claimed.

Preceding checks recorded a Challenge build of 121 s, 561/561 definitions equal
to the core, and explicit negative controls exiting 0 in 3 min 14 s. The raw
negative-control log is not included because it was not retained.

These are technical checks only, not a semantic or mathematical endorsement of
what the definitions mean.
