# A plane-quartic Jacobian with minimal endomorphism ring in every target orbit through 17

[Counting proof](POLARIZED.md) · [Branch quotient](BRANCHES.md) · [Second method](RETURNS.md) · [Results by parity](summary.txt) · [Replay](replay.sh)

**All 1,934 hyperelliptic sign orbits in the frozen population pass a strict counting test for plane existence.** In each we exhibit more distinct principally polarized classes with endomorphism ring $R=\mathbf Z[\pi,\bar\pi]$ than the total number of hyperelliptic classes at the chosen sign. No plane equations or flags enter this test. The result covers all 957 orbits in parity 01 and all 977 in parity 11. [pcc:unverified]

For the remaining 2,156 orbits the hyperelliptic count is zero, so one polarized starting module suffices. The [endomorphism-ring corollary](POLARIZED.md#corollary-on-the-geometric-endomorphism-ring) therefore gives a plane-quartic Jacobian with geometric ring exactly $R$ somewhere in **each of the 4,090 ordinary absolutely simple two-prime genus-three sign orbits** over 5, 7, 11, 13 and 17. The proof does not determine the ring of the particular witnesses from [#7903](https://github.com/isogeny-labs/crypto/pull/7903). The implication over arbitrary fields remains open. [pcc:unverified]

## What the count proves

Write $F$ for the canonical signed Frobenius polynomial. Let $H$ be the number of ground-field polarized hyperelliptic Jacobian classes at $F$. A suitable list of invertible ideals gives distinct principal polarizations on possibly different members of this isogeny class. A trace minimum of six is exactly the test for a duplicate. Once the list exceeds $H$, some member is geometrically nonhyperelliptic. Arithmetic Torelli then gives a plane curve over the original field with polynomial $F(T)$ or $F(-T)$.

| Field | Hyperelliptic orbits | Sum of $H$ | Polarized lower bound | Initial successes | Final successes | Return method alone |
|---:|---:|---:|---:|---:|---:|---:|
|5|[44](counts5.csv)|104|148|43|[44](pred5.csv)|31|
|7|[65](counts7.csv)|241|306|64|[65](pred7.csv)|35|
|11|[360](counts11.csv)|2,784|3,144|359|[360](pred11.csv)|88|
|13|[421](counts13.csv)|4,463|4,884|421|[421](pred13.csv)|73|
|17|[1,044](counts17.csv)|15,956|17,000|1,037|[1,044](pred17.csv)|128|
|Total|1,934|23,548|25,482|1,924|1,934|355|

The inequalities hold **separately for every orbit**. We deliberately stop at $H+1$. The lower bound is neither an estimate of the full class number nor a count of unpolarized varieties.

## Where the first tests stopped

The fixed list through 997 succeeded 1,924 times. The bounded [polarized-quotient test](RETURNS.md) succeeded 355 times, including all 190 earlier certificates. It also handled 7/105. The extended ideal calculation resolves all ten initial misses on its own.

* At 17, IDs 229, 269, 293, 310, 385, 829 and 1379 exhausted the first list. The [extended list](extended17.csv) through 3001 separated 479 classes against 472. No prime above 1543 was needed.
* At 5/100, 7/105 and 11/656 the original counts were 2, 1 and 4 against 3, 1 and 4. [Three explicit multipliers](extra.txt) give new lower bounds 4, 2 and 5. The [independent calculation](multipliers.txt) reconstructs them without the search for multipliers.

The [initial check](verify.txt) repeats 281,079 comparisons using local divisibility, trace powers, the tower determinant and exact completed squares. The [extension](extended.txt) repeats another 17,447. Basis reduction uses floating-point hints. Every accepted decision is checked by integer arithmetic, with overflow checks enabled. The [branch recount](recount.txt) independently changes field arithmetic and performs explicit group actions, including the exceptional characteristic-seven stabilizer.

## Chronology and comparison

The earlier plane coverage and aggregate counts were already public. This is an independent mathematical derivation on the same population, with a computational separation of inputs. It is not a blinded discovery experiment.

1. [Initial freeze](https://github.com/isogeny-labs/crypto/commit/d1b231fbf2a83fd6ffa81469dbfd870b6b4125a0) defined the fields, population, two methods and criteria in [MODEL.md](MODEL.md).
2. [Initial outputs and supplementary freeze](https://github.com/isogeny-labs/crypto/commit/48430654548a5790193eca70891a075413d44130) retained the failures and set the [extension](EXTEND.md) before the added search.
3. [Sealed predictions](https://github.com/isogeny-labs/crypto/commit/6187b89f4c4abe82cf7fb6a793ba08795b5371a3) fixed every result before the signed comparison. The SHA-256 of [PREDICTED.sha256](PREDICTED.sha256) is 780fb17f00f933be124d20dffaca8f8c4894c4be5a65e3bb6beb651148f150cd.
4. [compare.rs](compare.rs) extracted [reference.csv](reference.csv) from [L14 at db6f1cc1](https://github.com/isogeny-labs/crypto/tree/db6f1cc112da625dec8c6d21c334c66e0dc1846f/research/quartic_orbits_20261212) after checking both signed coefficient and order rows. The [comparison](comparison.txt) matches every hyperelliptic flag and every orbit prediction. Of the 1,934 orbits, 36 admit a plane model on just one sign. A same-sign conclusion would fail.

## Replay and data

Run from this directory with 64-bit Rust, sha256sum, cmp and diff. No external crates or network are needed.

~~~sh
sh replay.sh
# Optional full re-extraction when the pinned earlier package is available
sh replay.sh ../quartic_orbits_20261212
~~~

Both paths build fresh executables in an empty directory. Only the protocol and hashes are copied before the computations. The signed reference enters after both prediction checkpoints. The full native replay with rustc 1.100.0 matched every output, including the fresh reference extraction. These are computer-assisted results with written proofs pending review. [pcc:unverified]

* The counts files use $(p,\mathrm{id},a,b,c,H)$ followed by raw model and exceptional counts. IDs match the earlier field-specific enumeration. The prediction files include the original bound, the certificate source (base, more primes or scaled multiplier), final lower bound and successful return primes. Empty return lists are inconclusive.
* The prime files record the number tried, including the identity, and every retained prime label in order. The least eligible root determines the ideal uniquely. [Prime labels at 5](prime5.csv), [7](prime7.csv), [11](prime11.csv), [13](prime13.csv) and [17 part one](prime17.part00) and [part two](prime17.part01) give the initial certificates.
* Concatenate the two numbered parts in order for the 17 prime list and for the [return rows](returns.part00) and [continuation](returns.part01). The replay compares the joined files byte for byte. In the reference masks bit one means plus and bit two means minus, with value three for both. The final column marks previous short-return successes.
