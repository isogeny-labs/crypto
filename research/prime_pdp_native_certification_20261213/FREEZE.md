# Freeze record

**Protocol text** frozen at commit `2df1e05311`, which added `PROTOCOL.md` and predates every cell
record of this study. The text has not been edited since, and `FREEZE.sha256` pins it.

**Instrument** frozen at commit `e001a71053`. Between the two commits the encoder was repaired twice
during bring-up, and both repairs were found by the instrument's own exhaustive gates, not by any
cell outcome:

1. The two clauses that force the unselected branch's high bits to vanish in the conditional
   subtraction were swapped. The exhaustive circuit value gate caught it: at p = 61 addition
   conflicted on 3,544 of 3,721 input pairs and subtraction on all 3,721, while multiplication was
   already correct on all of them.
2. The two-stage fold reducer returned a word wider than the field, which the DIMACS header test
   caught as a width mismatch.

After the repairs all twelve gates pass: three operations, two multipliers, two reducers, every one
of the 3,721 input pairs at p = 61, with no wrong value, no conflict and nothing left unsettled.

**Order of work**, recorded so the freeze can be audited: the protocol text was committed, then the
gates were written and the two bugs found and fixed, then the first cell data was produced. The
p = 61 solve that disagreed with the census before the fix is bring-up, not data, and is reported in
the write-up as such.

## Hashes at the freeze

| file | sha256 |
|---|---|
| `PROTOCOL.md` | `a5346248d1edf6de98ee0bd0b2260d49bacd8a65d1972e3e366d10ec11f38e52` |
| `NOTES_SETUP.md` | `1e4a0da48108522b62d04b645956383823a1e4aafe8fd8017f88411a3fb6a666` |
| `tool/src/main.rs` | `c5b86579147a4e3d0e805081e2fec52e71824e4abeeeffab3940c9213b892517` |
| `src/cryptanalysis/pdp_cnf.rs` | `7467e0f5ddbf7b6fe65cbc3a2d3ef041558d7bc692e941d50c36eac54fa31bcf` |

## Binaries

| binary | sha256 | provenance |
|---|---|---|
| `pdp-native-cert` | `07c3928fca5ae3b9ed963bf7af1465dd9252f8402ad8a84dd687fdbc9d5de823` | built from the frozen sources above |
| `cadical` 3.0.1 | `b887b6cdaa52d4fbf250b351c568e17b44a5f905b836a7c798a732e9eeb23865` | built from the sources vendored in `cadical-sys` 0.8.0 |
| `drat-trim` | `90d1ed9ff0a00bf85dece478e1f704b84a2de61f1f5758c52fc61e818ad23cf4` | compiled from upstream source `d834b649f437e091597f5347f259b9f681087f89ca0844d0cee250a1a1a0c2ee` |

The solver and checker binaries live in this container's scratch space, not in the repository, so
they are pinned by hash and by the provenance above rather than committed.
