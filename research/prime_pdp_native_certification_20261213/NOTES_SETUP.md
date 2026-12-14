# Item C bring-up notes (not the protocol; written before any data)

## Why this directory exists

Item C of the pinned closure program asks to push prime-field PDP UNSAT certification above
the bit-blast wall. The lane's certification chain (F1b/F1c, tranches 1 to 6) is recorded in
[`research/notes/index-calculus/RESEARCH_PRIME_FIELD_PDP_SAT_SMT_CERTIFICATION.md`](../notes/index-calculus/RESEARCH_PRIME_FIELD_PDP_SAT_SMT_CERTIFICATION.md).
That note is an accounting note: it says so in its own header, and every number in it is quoted
from a receipt in a separate workspace, `~/work/ecdlp-sat-smt`, described there as a local git
repository with no remote.

**That workspace is not on this host, and the certificates are not in this repository.** The note
pins its artifacts by SHA-256 only and says they "will be pushed to the store when credentials
allow"; the store credentials are recorded as invalid. So from the repository alone, none of the
lane's certificates can be re-checked, the CNF emitter cannot be re-run, and the fixture for the
p = 1021 cells (its curve coefficients) is not recorded here at all. The p = 4093 fixture is the
one that is pinned in the repository: a = 3493, b = 1541, with the B = 20 census-UNSAT target
Q = (2415, 3424).

This is a custody gap, not a claim about whether the measurements are right. Under the
repository's "sabotage is assumed" rule a result is only as good as what someone else can
re-check, so Item C is taken here as: build the chain natively in this repository, on the fixture
the repository pins, and push it as far as this container reaches.

## Toolchain established here, before any data

- **Solver.** CaDiCaL 3.0.1, built from the C++ sources vendored in the `cadical-sys` 0.8.0 crate
  in the local cargo registry. The lane used CaDiCaL 2.1.3, so the solver version differs and any
  wall-time comparison with the note's numbers carries that difference.
- **Proof checker.** `drat-trim` (Heule and Wetzler, last edit 2024-04-21), fetched as a single
  source file from its upstream raw source and compiled here with `cc -O2`. Source sha256
  `d834b649f437e091597f5347f259b9f681087f89ca0844d0cee250a1a1a0c2ee`, 1,501 lines. It was read for
  risky calls before compiling: the only one is a `remove()` of the proof file under the
  `-d` flag, which this work does not pass. The checker is independent of the solver, which is
  what the Item C line requires.
- **No solver or checker is installed in this container otherwise**: `cadical`, `kissat`,
  `cryptominisat`, `drat-trim`, `cvc5` and `z3` are all absent from the path, so the Z3 arm of the
  lane's comparison cannot be reproduced here at all. That is recorded as a gap, not worked around.
- Machine: 4 cores, 15 GB RAM, 34 GB free disk. The lane's proof artifacts run to 1.25 GB, so disk
  is a real constraint on how many cells can be kept.

## What the encoder has to reproduce

From the note, the encoding family is fixed and this work mirrors it rather than choosing an
easier one: membership disjunctions over distinct factor-base x-values, on-curve constraints on
each y, strict x-ordering, the Jacobian addition chain, cross-multiplied equality with the
target and no inversions, with the field arithmetic bit-blasted. The two encoding levers the lane
found are carry-save partial products and the c-fold reduction for p = 2^w - c, which together cut
the clause count by 77.5 % and moved the p = 1021 boundary from timeout to certified.

The factor base is the set of affine curve points with x < B, which matches every count the note
gives: at p = 1021, B = 20 has 7 on-curve x values and |FB| = 14.
