# A zero-count prefix for the P-61 interval counter

[PR #8412](https://github.com/isogeny-labs/crypto/pull/8412) · [Proof map](PROOF_MAP.md) · [Axiom audit](controls.log) · [pcc:unverified]

**A prefix starting with `111` has count zero, regardless of the remaining bits.** The seven-letter [interval definition](https://github.com/kaarelkaarelson/fast-ecdlp/blob/d1deb5abe008e981206ed58cbd83012b6afc3740/v2/lean/ECDLPv2/L109_CountChallenge.lean#L20-L46) uses a nine-bit big-endian coordinate followed by one sign bit for each letter. The first three set bits would require $x \ge 256+128+64=448$. Every coordinate must be below 421. [EmptyCount.lean](EmptyCount.lean) proves the result for every choice of coefficients, target and suffix over this modulus. [pcc:unverified]

The [public point](../p61_dickson_m7_20261127/REPORT.md) satisfies the [P-61 testbed](../../docs/curves/testbed/testbed.json) equation with nonzero discriminant. Increasing its $y$ by one breaks the equation. [FieldChecks.lean](FieldChecks.lean) verifies primality by Lucas–Lehmer and the root $420^7 < p < 421^7$ through the published integer routine. Thus the prefix length limit is 70 bits. [Fixture.lean](Fixture.lean) verifies the public point and the formulas for the input and frame lengths. [pcc:unverified]

## What the controls distinguish

For the public point the five numbers occupy 302 bits. With $j$ prefix bits the outer encoding has length $L=307+j$. The reduced frame length is $303+j$. [PR #8410](../p61_compiler_20261215/REPORT.md) gives the recoding term $5L-5$ outside the simulator. [pcc:unverified]

| All-one prefix | Wire length | Within limit | Frame length if prepared | Recoding term |
|---:|---:|:---:|---:|---:|
| 3 | 310 | Yes | 306 | 1,545 |
| 69 | 376 | Yes | 372 | 1,875 |
| 70 | 377 | Yes | 373 | 1,880 |
| 71 | 378 | No | — | — |

The [independent Rust check](fixture.rs) reads the pinned public model, checks the point against the published record, enumerates all 421 possible coordinate integers and counts the input handling events. [Its log](fixture.log) omits the overhead on the out-of-range case. These calculations do not execute the counter. [pcc:unverified]

**Open step.** A 70-bit all-one prefix is within the public length limit and still has no matches. A 71-bit prefix is over the limit. To charge the actual lookup on the first case, prove both flags and the prepared frame value for the published commands and match the wrapped program to the explicit machine. The full dependency build was interrupted before that step could be checked. No timing or family complexity conclusion follows from the controls. [pcc:unverified]

## Replay

Run from this directory on GNU/Linux with Rust 2021 support. The first command needs only the bundled sources. The remaining two commands require Git, Lean 4.35.0 and a one-time download of the pinned public packages and Mathlib cache. Keep the sibling compiler study at its existing path. No S3 access is needed. [pcc:unverified]

```sh
./replay.sh --fixture
lake exe cache get
./replay.sh --controls
```

The [script](replay.sh) checks hashes, compares the Rust output, builds three Lean modules, checks their transitive axioms and replays them with the kernel checker. The [upstream challenge statement](https://github.com/kaarelkaarelson/fast-ecdlp/blob/d1deb5abe008e981206ed58cbd83012b6afc3740/v2/lean/ECDLPv2/L109_CountChallenge.lean#L65-L72) contains an admission. The seven audited results use only the standard Lean axioms. None depends on that admission. [pcc:unverified]
