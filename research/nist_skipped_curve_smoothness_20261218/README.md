# NIST/ANSI skipped candidate curves: the `n−1` smoothness characteristic

**Research status:** independent empirical analysis; all numerical claims
`[pcc:unverified]` until independently reviewed. No weakness or speed claim.

**Question:** for the `srand48(timestamp)` prime-curve runs identified by the
Anthropic ECDSA-seed work, some candidates passed the reconstructed ANSI
X9.62 acceptance criteria but were not published. Is there a curve property
that differentiates the skipped candidates?

## Headline result

The strongest discriminator found is **unusually smooth `n−1` in the published
curves**. On 71 independent prime-order controls, the published orders have
7.10 small factors on average versus 4.31 for the controls, and their mean
log2 smooth fraction is 0.098 versus 0.059. Stream-matched bootstrap p-values
are about 0.001–0.002, while the skipped candidates are not unusual
(p ≈ 0.12). This is consistent with selection for easy Pocklington-style
primality certification. It is not evidence of a weakened curve.

The small-Elkies-prime tilt and the class-number proxy are secondary
statistics, not the primary characteristic. The result does not explain every
skip and does not assert the original generator's intent.

## Data (verified from Valsorda's `seeds.go` + local computation)

Skipped positions / published positions:
- p239 stream `t=863711343`: skipped `[36,1562,2491,2682,2863]`; published
  `[2185,2320,3048]`.
- p192 stream `t=863966734`: skipped `[2198,5405]`; published
  `[139,5228,6013]`.
- p224 stream `t=891607927`: skipped `[777,1485,5736]`; published `[7026]`.
- p256 stream `t=871696354`: skipped `[876]`; published `[1842]`.
- p384 `t=872952608`: published `[2688]`; p521 `t=871002724`: published
  `[1136]`; no skipped listed.

Local `ellsea` recomputation reproduced orders for all 19 candidate seeds in
p239/p192/p224/p256: every skipped and published candidate has **prime order
`n`**, same bit length as `p`, passes Go `Generate`'s embedding-degree check,
and has `n != p`. All skipped are legitimate prime-order curves with
`a=-3` and `b = sqrt(-27/c)` from the standard SHA-1 seed derivation.

## Invariants tested that do NOT separate skipped from published

- `n` bit length (all = p bit length) and `n` prime (all).
- `n < p` vs `n > p`: both sets contain both (published `prime239v2` has
  `p < n < 2^239`; several p239 skipped have `n > p`, others `n < p`).
- `n mod m` for small moduli 2,3,4,5,7,8,11,13,...: overlapping residue sets.
  (A search over moduli up to 100 found only accidental large-modulus
  disjointness, e.g. mod 64, with 8 vs 11 samples; not credible as a
  designed property.)
- Hamming weight parity / bit-density / individual bit positions of `n`, `t`,
  `b`, `c`, or seed: no perfect bit separator.
- Trace `t = p+1-n`: sign, magnitude `|t|/sqrt(p)`, bit length, residue
  patterns all overlap; no threshold or small modulus separates.
- Twist order `n' = 2p+2-n`: composite in every published and skipped case;
  small factors overlap.
- Embedding degree `ord_n(p)` (`znorder(Mod(p,n))`): all huge (233–258 bits);
  no small/weak case.
- CM discriminant `D = t^2 - 4p` squarefree part `core(|D|)`: all large; both
  squarefree and non-squarefree D occur in both groups.
- Legendre/Jacobi symbols of `b`, `c`, `p`, `t`, `n`, `-3`, `-27`, `4c+27`
  modulo `p` or `n`: overlapping values.
- `j`-invariant and `b` root properties: `j = 6912 c/(4c+27) mod p` is QR in
  all these curves; `b` root is the X9.62 Algorithm-1 root and matches all
  published examples; no skipped-specific root/heuristic.
- Seed/hash `c`: bit lengths, SHA-1 half bit patterns, leading bits,
  `h0`/`h1` relations, seed byte statistics: overlap.
- Simple superelliptic characters of `b`/`c` (squares/cubes/etc.) checked
  where applicable: no clean separator.

## Mythos 5.1 hypotheses tested

Four `claude-mythos-5-1` memos (in `curve-skip/FULL_MEMOS.md`) proposed
concrete discriminators. The leading ones were tested against all 21
observations (10 published + 11 skipped) and did not separate:

- **H1: leftmost bit of `W0` / cleared SHA-1 bit rejected.** Tested raw
  SHA-1(SEED) bit `v-1` (and every single bit of SHA-1(SEED), SEED, and `c`
  across all 21 seeds). No perfect separator. Example counterexamples:
  P-192 published block 139 has that bit set; P-256 published block 1842 has
  it set while skipped block 876 has it clear. H1 is refuted.
- **H2: SEA/Elkies-prime budget gave up.** Computed Elkies/Atkin characters
  `(D/ℓ)` and products over primes `ℓ ≤ 50,100,200,500,1000`; ranges overlap
  (no threshold separates published from skipped). The simpler Elkies-count
  correlation is also non-separating (e.g., published p192 block 6013 has
  more Elkies primes than several skipped curves). Plausible only as a
  time-dependent/implementation-specific cutoff, not a proven property.
- **H3: Lucas/Jacobi/Selfridge-D primality bug.** No single Legendre/Jacobi
  base in 2..500, Selfridge D value, or congruence mod small moduli separates;
  Miller-Rabin/Lucas tests cannot reject primes unless buggy.
- **H4: `E_{c,c}` twist class (p224).** Tested p224: published block 7026
  has the same `(−b/3|p)=-1` class as skipped 1485 and 5736; skipped 777 has
  `+1`. No separation; H4 also cannot explain p≡3 mod 4 streams.
- **H5/H6: single-shot base-point or trace/limb comparisons.** Tested
  limb-wise `n` vs `p` comparisons (base 2^16/2^26/2^30/2^32), trace size/sign,
  discriminant squarefree core, twist/composite, embedding degree, and
  seed/hash byte statistics: no clean separator. No original 1997 source or
  FreeLIP state is available to replay a timing/abort bug.

**Result:** none of the curve-security or simple programmatic discriminators
tested is supported. This reinforces the benign-artifact interpretation; the
skipped curves carry no observable sign of being deliberately weakened.

## Split-prime (Elkies) count tilt

There **is** a statistical tilt in the count of small split primes of the
Frobenius discriminant `D = t^2 - 4p` — i.e. primes `ℓ` with `(D/ℓ)=+1`
(Elkies primes for SEA point counting). Using odd primes up to `L`:

- `L=100`: published mean **8.20** (values `[5,5,6,6,7,8,11,11,11,12]`)
  vs skipped mean **11.09** (`[9,9,9,10,11,11,11,12,12,14,14]`);
  exact permutation p ≈ **0.012** (stratified within streams p ≈ **0.014**).
- `L=150`: published mean **13.40** vs skipped **16.91**; exact p ≈ **0.0044**
  (stratified p ≈ **0.0007**).
- The tilt is in the same direction in p239, p192, p224, and (slightly)
  p256, and persists at other cutoffs, but the distributions overlap heavily
  (`L=100` ranges 5–12 vs 9–14; no threshold separates), and this was found
  after looking at multiple cutoffs/features. It is a selection hint, not a
  deterministic property.

If real, it would mean the old generator tended to **discard curves with
more small Elkies primes**, which is the opposite of what a simple SEA
timeout (more Elkies = faster) would produce; a buggy point-counting code
that mishandled many split primes is conceivable but unverified. Crucially,
having more split primes is a point-counting convenience, not an ECDLP
weakness; curves with fewer split primes are not cryptographically better or
worse in any known sense. So this tilt does not suggest the skipped curves
are weak; at most it points to an implementation/selection artifact.

## Independent validation: the strong characteristic is smooth `n−1`

A resumed 60,000-position scan yielded **71 independent prime-order,
correct-bit-length candidates** across the four lrand48 streams. This gives a
meaningful out-of-sample control for the original 10 published and 11 skipped
curves.

The standout property is **smoothness of the group order minus one, `n−1`**,
which is precisely the quantity used by Pocklington-style primality proofs:

| Group | Mean small factors of `n−1` (B=100,000) | Mean log2 smooth fraction |
|---|---:|---:|
| Published (10) | **7.10** | **0.098** |
| Skipped (11) | 5.45 | 0.083 |
| Independent (71) | 4.31 | 0.059 |

A stream-matched bootstrap using the independent curves gives, for the eight
published curves in the four sampled streams, upper-tail probabilities
**p = 0.00174** (small-factor count) and **p = 0.00116** (log smooth
fraction). For the 11 skipped curves the same tests give **p = 0.120** and
**p = 0.115**. Thus the published curves are significant `n−1`-smoothness
outliers; the skipped curves are not unusual on this measure.

The effect is specific to `n−1`, not generic smoothness: `n+1` is not
correspondingly smoother (published mean small-factor count 4.70 versus 5.35
independent), and `n−1` smoothness has essentially no correlation with the
small-Elkies count in the independent sample (**correlation −0.13**). The
small-Elkies/Elkies-prime statistic is therefore secondary or incidental to
this distinct arithmetic property.

Examples:

- **P-256:** `n−1 = 2^4 · 3 · 71 · 131 · 373 · 3407 · 17449 · 38189 ·
  187019741 · 622491383 · 1002328039319 · 2624747550333869278416773953`.
  This is fully factored with many small/medium factors and one final large
  prime, an especially Pocklington-friendly order. Its smooth-fraction score
  is above every one of the 31 independent P-256 curves.
- **P-224:** `n−1 = 2^2 · 3^6 · 5 · 17 · 2153 ·
  50520606258875818707470860153287666700917696099933389351507`.
  Its small-factor count is above all 14 independent P-224 curves, and its
  smooth-fraction score is in the top 7%.

This is the first candidate property found that is both **arithmetically
meaningful** and **significant out of sample**. It is consistent with the
published curves having been selected, at least partly, for easy
Pocklington-style primality certification. It does not imply any weakness in
ECDLP or explain the skipped curves as weak; it simply distinguishes the
published orders from typical prime-order candidates.

### Secondary statistics tested alongside

The Dirichlet class-number proxy `L(1,χ_D)` (which reuses the same Kronecker
symbols as the Elkies count) is lower for published curves overall, but mixed
by stream and less compelling than `n−1` smoothness. The mod-8/mod-32 pure
classes are not a validated primary property: independent curves in those
classes have split counts close to the global mean. No small congruence rule
explains the split-prime tilt by itself.

## What this means

**No security-relevant or simple algebraic property was found that marks the
skipped curves as weak.** They look like ordinary random prime-order curves.
The skipped set is small (11 vs 8 published), so searching over many features
easily produces spurious perfect separators; none found so far is principled
or robust.

The most plausible explanations are:
1. an undocumented/incidental rule in the 1997–98 generator (e.g., an
   unrecorded selection/subset rule, or a bug in its point-counting/primality
   or base-point code that rejected ~half of valid candidates), or
2. curves generated but simply not published/manually culled, or selected for
   reasons unrelated to curve security (possibly base-point/usability
   considerations).

The small skip count (11 skipped versus 10 published) makes deliberate selection of weakened curves unlikely:
any hypothetical weak family would have to be common enough that ~half of
valid candidates were rejected, and no such common weakness is visible in the
skipped curves. As Anthropic also notes, a timestamp-search attack only gives
a few dozen bits of freedom at most (if one considers early candidates), far
short of the ~70 bits needed for the Bernstein–Lange hypothetical attack.

## Reproducibility

- `data/curves.json`: 21 reference rows (10 published, 11 skipped) and 71
  independent prime-order, correct-bit-length candidates.
- `data/factorizations.json`: exact P-256, P-224 and prime192v1 `n−1`
  factorizations.
- `src/bin/nist_skipped_smoothness.rs`: native Rust verifier with assertions
  for the reported counts, fractions, bootstrap significance and factorization
  products. Run from the repository root:

  ```sh
  cargo run --release --bin nist_skipped_smoothness
  cargo test --release --bin nist_skipped_smoothness
  ```

  The generated report is `results/rust_verifier.json`.
- `results/validation_analysis.txt`: merged independent-curve summary.
- `results/feature_outliers.txt`: broader feature-outlier comparison.
- `results/nist_skipped_smoothness.pdf`: visual research report; its source
  plot is `results/n_minus_1_smoothness.svg`.

## Sources checked

- Filippo Valsorda, [The NIST Elliptic Curves Seeds Bounty Has Been
  Claimed](https://words.filippo.io/seeds-solved) and the accompanying
  [`seeds.go`](https://github.com/FiloSottile/mostly-harmless/blob/main/seeds/seeds.go).
  These supplied the lrand48 streams, candidate indices and reconstructed
  ANSI X9.62 acceptance rules.
- Anthropic Frontier Red Team, [Claude reveals ECDSA curve
  origins](https://www.anthropic.com/research/ecdsa-curve-origins), for the
  recovered seed-generation mechanism and the open skipped-candidate
  question.
- NIST [SP 800-186](https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-186.pdf),
  Appendix C, for curve-generation and acceptance criteria.
- Pocklington's primality criterion (background for the significance of smooth
  `n−1`), and the Dirichlet class-number formula (background for the tested
  secondary class-number proxy).

### Sources checked (KB)

KB revision `60cbb2d67f504d5689d28ad66770ed53`, refreshed 2026-12-15. Queries
covered NIST/lrand48 skipped candidates, Pocklington/smooth `n−1`, and small
Elkies primes. The relevant hits were
`crypto-autoresearcher:knowledge/findings/KN-FIND-cee88d.md` (the still-open
selection-rule question) and
`crypto-autoresearcher:knowledge/literature/KN-LIT-d2f917.md` (seed provenance
and its security interpretation). They motivated testing the skipped-selection
question directly rather than treating the recovered timestamp mechanism as a
complete explanation. No earlier source supplied the independent `n−1`
smoothness discriminator reported here.
