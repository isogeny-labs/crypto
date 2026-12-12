# Replay and audit notes

[Protocol](MODEL.md) fixed in [77425201](https://github.com/isogeny-labs/crypto/commit/774252011c0d427c05945f8fbb3457828f20f4f3) before computing targets. The prior [L12 examples](https://github.com/isogeny-labs/crypto/blob/072e9d10d458792637fb07092e8e2055856492d3/research/quartic_parity_20261211/GEOMETRY.md) were known. The [proof of coverage](COVERAGE.md) specifies which negative conclusions follow from the search.

## Reproduce the census

The package uses native Rust with no dependencies, network access, external inputs or random sampling. Use a 64-bit host with rustc (tested with 1.100.0, 0ef1bc386), a POSIX shell, sha256sum, cmp and diff. Run from this directory.

```sh
sha256sum -c SHA256SUMS
sh replay.sh
```

The script checks the frozen model and native file manifests. It builds each binary with warnings denied and overflow checks enabled in a temporary directory. It regenerates both signed lists there, compares them byte for byte, runs the separate verifier against the **regenerated** list, decodes the examples and compares all five reference outputs. A fresh extraction reproduced every file. [pcc:unverified]

## Audit trail

| Output | What to check |
|---|---|
| [counts.txt](counts.txt) | Frozen scans, prefix counts, prior examples and parity summaries |
| [cross.txt](cross.txt) | Supplemental alternate extension bases and complete external grid at 7 |
| [signs.csv](signs.csv) | All 618 signed targets with one equation or an absence marker per type |
| [verified.txt](verified.txt) | Independent equation evaluation, smoothness checks and branch-factor census |
| [examples.txt](examples.txt) | Readable equations for both signs of three selected orbits |

The primary scan uses [check.rs](check.rs), [targets.rs](targets.rs), [field.rs](field.rs), [plane.rs](plane.rs), [hyper.rs](hyper.rs) and [smooth.rs](smooth.rs). The [roots](roots.rs) and [powers](powers.rs) modules are unchanged from L12. They are exercised over the small primes with direct variation and degree checks. [show.rs](show.rs) only decodes equations.

| Field | External forms | Marked forms | Monic branch polynomials | Plane witnesses | Hyperelliptic witnesses |
|---:|---:|---:|---:|---:|---:|
|5|9,765,625|484,375|468,750|203|88|
|7|201,768,035|6,705,993|6,588,344|342|130|

Plane pass counts are numbers left after one, two and three point-count filters. The frozen external run at 7 includes the zero-point restriction in its first filter. The hyperelliptic pass column counts monic matches before gcd and duplicate suppression. A single smooth monic equation supplies two signed hyperelliptic witnesses. For each parity and total, the nine entries in order are

1. number of sign orbits,
2. signed plane successes,
3. signed hyperelliptic successes,
4. orbits with a plane model,
5. orbits with two plane signs,
6. orbits with both curve types,
7. signed polynomials realized by both types,
8. orbits with hyperelliptic models only,
9. orbits with neither type.

The final two columns vanish in this census. The assertion in the driver that every orbit has at least one realization checks the search output after enumeration. It is never used to assign a sign or to stop the grids.

## Independent checks and their limits

The primary field arithmetic uses convolution and reduction modulo irreducibles of degree up to three. The supplementary scan selects different irreducibles and also counts every positive first count on the external grid at 7. It verifies that the marked and external membership flags agree for every positive first count. The supplemental scan reuses the driver and smoothness routine.

[verify.rs](verify.rs) is standalone and imports no search code. It constructs its own fields by finding a relation for which multiplication by the generator cycles through every nonzero vector. It evaluates each displayed plane polynomial at all projective points, or counts square fibers for each displayed hyperelliptic equation including infinity. It does this over all three extension degrees. It checks geometric smoothness again in degree eight or by a Sylvester determinant, independently reconstructs $a,b,c$, checks the sign pairing and tests both orders by trial division.

The verifier checks the base-field order again as
$$
 \binom{N_1+2}3+N_1(N_2-N_1)/2+(N_3-N_1)/3-pN_1 .
$$
The first three terms count effective degree-three divisors by degree partition. Riemann–Roch gives one divisor in a generic rational degree-three class and $p+1$ in each of the $N_1$ classes $K_C-P$ for rational points $P$. The degree-three Picard torsor has the same number of rational points as the Jacobian by Lang's theorem, including when the curve has no rational point. For hyperelliptic twists the opposite sign is checked by the same formula. A second hyperelliptic exhaustion using normalized irreducible factors matches every signed flag. It finds the expected 624 and 11,160 irreducibles of degrees five and seven at 5, and 3,360 and 117,648 at 7.

An initial development build caught a byte overflow in an unused zero-polynomial fiber at extension size 343. The final table uses 16-bit counters and explicitly checks that fiber. The complete outputs come from reruns with overflow checking enabled.

These are finite computer-assisted results. The target characterization relies on Honda–Tate and the L12 extension criterion. Normal-form coverage, geometric smoothness and the order identity are justified in writing, with native checks and no Lean certification. The execution path had no Lean compiler. None of these finite tests validates an asymptotic assertion.
