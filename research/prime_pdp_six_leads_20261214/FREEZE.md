# Freeze record, six-lead wave

The protocol text and the instrument are frozen at the commit that adds this file. Before it, the
only runs were instrument bring-up: the fast point enumeration was checked against the Item C
fixture and reproduces its 4,123 affine points and its counts of 2 non-decomposable at B = 57 and 0
at B = 58 exactly, in 11 ms where the Item C tool needed minutes.

The encoder `tool/src/pdp_cnf.rs` is the Item C encoder with the wave's additions appended, so it
carries the Item C limitation recorded in that study's `ERRATA.md`, E3.

## Hashes at the freeze

| file | sha256 |
|---|---|
| `PROTOCOL.md` | `c58818ad0fec8b6b8c6fdb8fd37b03c13038f5450e22bb283ee06c998d0d477a` |
| `tool/src/main.rs` | `8d74d80bd2000b358045f2637b42c46dd7dd13fbd432197c2bc3501cd0164468` |
| `tool/src/pdp_cnf.rs` | `a0c8a9244799a569408db91a480b104dc35453de9d6a843518141fac68bbf050` |

Solver and checker are the Item C binaries: cadical 3.0.1 `b887b6cdaa52d4fbf250b351c568e17b44a5f905b836a7c798a732e9eeb23865` and drat-trim `90d1ed9ff0a00bf85dece478e1f704b84a2de61f1f5758c52fc61e818ad23cf4`, built in this container as that study records.

## Post-freeze change to the instrument, disclosed after independent validation

`FREEZE.sha256` was written at commit `8a5d4fc4d1`. The L4 projective encoder was then appended to
`tool/src/pdp_cnf.rs` and wired into `tool/src/main.rs` at commit `f29f823169`, after the freeze, and
was not disclosed at the time. Two of the three frozen hashes therefore no longer match the tree.
[FREEZE_HASHES.md](FREEZE_HASHES.md) gives both sets side by side, and `ERRATA.md` E2 says what is
and is not affected: `PROTOCOL.md` is byte-identical to its freeze value, the code change is
append-only and touches no existing function, L1, L2, L3, L5 and L6 ran through code that existed at
the freeze, and L4 is the arm whose instrument did not. The freeze has not been rewritten.
