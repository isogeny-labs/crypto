# Audit of the frozen linked collector

The [theorem](NOTE.md) uses the [L1 specification](MODEL.md). The signed arm is the only eligible method among the five in the December 11 comparison. Of 60 archived runs, 12 use this path. The 24 fixed and adaptive projection runs can accept three off-base points, use periodic target steps and do not require a linked row. The 24 Pollard rho runs use a different walk. Inclusion depends on the method, never the outcome.

## Independent checks and evidence scope

From this directory run the standalone checker with Rust 1.100 or compatible.

```sh
rustc --edition=2021 -O src/bin/check.rs -o /tmp/quartic-graph-check
/tmp/quartic-graph-check > /tmp/quartic-finite.txt
diff -u finite.txt /tmp/quartic-finite.txt
```

The [per-case audit](audit.csv) is derived from the historical panel in [#7807](https://github.com/isogeny-labs/crypto/pull/7807). The original logs, jet audit code and scalar records are in the separate local archive `quartic-linked-barrier.tar.gz`, SHA-256 `2d637647ccb0dbd2cc3c5d99ab01a5f28ff0fd7035bcac51dee51df1f79307a2`. The checkout supports replay of the finite counting tests. Reconstructing the per-case audit from raw observations requires the archive. The counts below are scoped to that sample. [pcc:unverified]

## Checks against the source and records

| Premise | Evidence and limitation |
| --- | --- |
| Prime field, full prime subgroup | Each public order equals r with cofactor one. The audit checks both primes with deterministic 64-bit Miller–Rabin, checks the Hasse–Weil interval for N and matches curve, origin, counts and generator back to the archived fixtures. It takes the archived curve smoothness and exact group and point counts as supplied. |
| Fixed base and line order | The original fixture driver at `plane-quartic-pairs/panel.py` line 79 sets `nb = isqrt(9*p)+1` and the line ceiling to 240p. The Rust base sampler at `quartic_ladder.rs` line 2062 derives its fibre order from the field, then tests secants through the origin and collects base pairs in a fixed order. The base has B = nb + 1 entries including the origin. The recorded `fb_cols` also equals B because it replaces the omitted origin variable with the canonical column. |
| Generator and walk distribution | The generator code at lines 1363 and 1453 sums three samples with replacement and rejects zero. For cofactor one the projection is trivial. The fixture generator uses a deterministic stream derived from the curve seed. The solver uses the supplied walk seed. The audit checks all 12 walk seeds against the protocol. The start and generator atom bounds are idealizations. A fixed list of seeds cannot establish conditional independence. |
| First link | The signed arm in `compare.py` lines 76–77 disables projection. The Rust adapter at `src/main.rs` lines 89–102 chooses linked descent with four linked rows. The admission code at `quartic_ladder.rs` lines 2255–2287 skips the origin, accepts up to two off-base entries and rejects a third. At lines 2403–2524 the walk starts at aG + bT. Connectivity is tested before insertion. The first target increment requires an already linked row. Before that point the increment is G. The ordinary and signed triples give at most two class interpretations per ordered triple. No transcript of every attempted triple is present. |
| Costs and retries | Lines 2533–2556 record the first gate. The audit checks its threshold B + 1 + 8 + floor((B+1)/100), connected vertex and cycle counts, total lines, the decomposition ceiling 4096 + 64N, and four linked rows per solve attempt. Graph checks and matrix work are charged by the process timing. A solve retry happens after linkage. No record tests a pre-link restart policy. |
| Recovery | Each of 25 successful method and case pairs has a matching saved scalar replay with the same order and planted value. The replay uses another scalar multiplication order with the original group arithmetic. This is a record reconciliation. The independent jet calculation below concerns generator geometry. |

All Rust line references above are within the annotated target panel, under `quartic-reuse-growth/target-panel/src/cryptanalysis` unless otherwise indicated. The point-class sign convention appears in `plane_quartic_pic.rs` lines 1157–1165.

## Observed sizes and work

Each row summarizes three distinct curves. The two count columns for lines and trials are medians, the core columns give ranges, and the last column lists individually reconstructed square dimensions. All three signed runs in every field returned a certified scalar. The graph gate met its threshold exactly in each case.

| p | B | Root cycles required | First-gate lines | Descent trials | Peeled rows | Peeled columns | Final square widths |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | :--- |
| 4,099 | 194 | 204 | 6,294 | 281 | 196–198 | 152–159 | 126, 124, 129 |
| 16,411 | 386 | 398 | 22,923 | 774 | 376–384 | 285–293 | 231, 239, 234 |
| 65,537 | 770 | 786 | 85,250 | 2,129 | 746–756 | 537–553 | 454, 450, 455 |
| 131,101 | 1,088 | 1,107 | 164,509 | 3,018 | 1,051–1,072 | 749–755 | 163–755, 632, 622 |

The two core ranges describe the surviving matrix after leaf removal and before additional sparse elimination. The source at lines 2590–2597 overwrites these values at every solve attempt. The raw rows in [audit.csv](audit.csv) give each final core, full line counts, trial counts, cumulative linear-algebra multiplications and additions, and cold CPU nanoseconds. The archived inputs were checked in a new process for each method. The CPU counts include setup and certification. They exclude fixture generation and the separate replay. The proof uses a count of work units, with no conversion from seconds into asymptotic operations.

### Reconstruction of square widths

In the selected coordinate path with fallback disabled, the reduced square of dimension d generates exactly 2d+2 matrix-vector products. Every call adds a fixed number of additions and multiplications to the product counters. Thus both entries of `la_spmv` are divisible by 2d+2. The first gives the total number of non-unit coefficient multiplications and the second gives the total number of stored terms processed. The recurrence length returned by Berlekamp–Massey cannot exceed d by Cayley–Hamilton. Its contribution is recorded by `la_vec[1]`. For a single successful attempt, enumerate integers from that lower bound through `core_cols` and require both divisibilities. Each of the 11 single-attempt cases admits exactly one d. This also yields the number of stored terms in the square.

For `p131101-c53-t0` the counters combine two attempts. The first dimension is at most B+1 = 1,089. The aggregate recurrence count of 1,252 therefore implies the final dimension is at least 163, and the last peeled core bounds it above by 755. The CSV leaves the square entry count empty. The first gate used 164,774 lines, and the retry raised the total to 164,871. Eight linked rows were recorded. The ledger cannot isolate the per-attempt costs.

These deductions use `quartic_ladder.rs` lines 2687–2712 and 3082–3117 and `genus_ladder.rs` lines 537–541. The protocol records the latter file's SHA-256 as `07bc4e1ef2a48e612b82516e07b095dff5952f2a7a2ec314bace5a97c2e740e6`.

## Generator geometry checked independently

The archived typical generator is encoded by the three conics through a degree-three divisor D, with G represented by D − K + P₀. The possible special fibre in the proof concerns **G + 3P₀**, a different translate. By Riemann–Roch it is special exactly when there is a section of 2K − D − 4P₀. Sections of 2K are plane conics, since a plane quartic has no degree-two defining equation and both spaces have dimension six. Thus check whether a conic from the given net vanishes four more orders at the origin.

The Rust module `src/jets.rs` works independently of the producer's group arithmetic. It solves the local quartic equation in a smooth affine chart through order six by successive coefficient cancellation. It restricts each conic to this power series. With e the minimum order of the three restrictions, the four coefficients of orders e through e+3 form a three-by-four matrix. The common base divisor of the net is D. In fact all 12 origins have e = 0. The three-by-three minor obtained by omitting coefficient zero is nonzero for all 12 inputs. The `minor` column gives the residues. A tangent squared supplies a negative control because it vanishes to order at least four. These checks exclude special fibres for these specific inputs, conditional on the supplied net representation. They do not bound the fixed-generator correlation sum for any one input.

## Independent finite checks

The separate Rust checker implements connectivity by repeated graph traversal. It enumerates all 1,024 simple starting graphs on four off-base vertices plus the root, then all possible continuations through four admitted rows up to the first link, including loops. Non-admissions can be omitted because they leave the graph unchanged. Among 910,200 first-link histories, 169,344 used a label outside the entire starting dictionary. Every one of those shared a label with a preceding descent row. A test restricted to the initial root component failed in 88,704 histories. These are enumeration counts with repeated prefixes, with no probabilistic interpretation.

For cyclic groups of prime orders 3, 5, 7, 11 and 13, the checker uses every label-incidence subset, every prefix length from two to r−1, every start and every nonzero stride. It counts repeated hits directly and separately counts lag incidences. Both exact identities hold in 109,288 subset-length cases. A fixed stride can exceed the average. For example, modulo five a set containing zero and one admits the pair (0,1) at stride one, whereas the mean number of directed hits at lag one is only 2/4. The finite tests guard the logic and constants. The general proof is in the note.

The record audit and the finite checks provide independent ways to inspect the assumptions. They supply no measurements on larger curves and no general lower bound for unrestricted algorithms.
