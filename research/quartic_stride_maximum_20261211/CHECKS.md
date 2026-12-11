# L3 replay and proof map

Read [the model](MODEL.md), [the conditional lower bound](NOTE.md) and [the abstract counterexample](OBSTRUCTION.md) in that order. The model was hashed locally before implementing the checks. This is a reproducibility record, with no external timestamp guarantee.

## Reproduce

Run in a clean copy of this directory with a native 64-bit Rust toolchain. The recorded run used rustc 1.100.0 (0ef1bc386). There are no external crates, data downloads or runtime inputs.

```sh
sha256sum -c SHA256SUMS
sha256sum -c FROZEN.sha256
rustc --edition=2021 -D warnings -C overflow-checks=yes -O check.rs -o check
./check > replay.txt
diff -u finite.txt replay.txt
```

All counts use integer arithmetic. Only the seeded generator for choosing scattered points deliberately wraps. A successful run exits zero and produces no diff. The [transcript](finite.txt) records raw sums over generators, before division by the number of nonzero generators.

## What was checked

* **Maximum over dependent choices.** For cyclic orders 13, 31 and 101, enumerate a base, all its signed sums with a distinguished off-base label and one arbitrary point, apply a fixed filter and deduplicate the support separately for each distinguished label. Compute the incidence energies by counting ordered differences. The four sign and offset patterns here give a four-term majorant. Check the square bound against the exact energy of the unsigned sum multiset. Then enumerate all 5,451 two-element menus across the three examples, including opposite strides. For each generator choose the better stride and check both second-moment inequalities. The largest sum at order 101 was 30,544 against a single-stride sum of 28,332. The small examples exercise the norm inequalities without assuming a character bound.
* **Order of choices.** At order 31 use all nonzero strides, a six-element set with unique nonzero differences and two positions. Enumerating the pair event directly gives 30 hits across 930 starts with the best pre-start choice per generator. Allowing the stride to depend on the start gives 180. This isolates the pair estimate, without simulating graph recovery.
* **Positive spectral control.** At order 65,537 and comparison scale p = 41, construct a scattered 31-element set with unique nonzero differences. For its difference counts D, Parseval gives the sum of twelfth powers of the nontrivial Fourier magnitudes as r times the squared norm of D convolution D convolution D, less 31 to the twelfth power. This sum is at most (16p)^6, certifying the individual bound in (2) for this input. With the first six points as base, check (3) after multiplying through by r and check the incidence bound using direct counts.
* **Negative controls.** The 41 integers 82i + (i² mod 41), for i from 0 through 40, also have unique nonzero differences. Their nontrivial eighth moment exceeds the sufficient threshold. Failure of a sufficient test alone is inconclusive. Independently, each point is below r/16, so the real part of each frequency-one phase is at least 7/8 by cos(x) ≥ 1 − x²/2 and π < 4. Thus the magnitude exceeds 4√41. This shows why unique differences alone do not imply (2). Consecutive points also exhibit the failure of the base energy identity when differences repeat.
* **Abstract block control.** At order 65,537 with 41 labels, six base labels and horizon 16, the common support has size 178. Check its assignment from the ordered slots, the minimum of 11 witnesses at the prescribed differences, and distinctness of 3,195 reduced fractions. The public menu {1, 17, 97, 281, 1021, 4093} covers 16,975 generators by the fraction test. After removing the common factor of 35 off-base labels, the maximum sum is 2,435,206 against 472,590 for one stride. The ratio is about 5.15. The asymptotic assertion uses the written probabilistic argument.

## Proof status

| Claim and hypotheses | Argument | Independent finite coverage |
| --- | --- | --- |
| First link under the L2 cold, persistent, pre-start rules | Conditional union bound (1) and pathwise accounting | Pair timing control here. See also [L2](https://github.com/isogeny-labs/crypto/tree/8a72f285699d3f7522d0e5450cbada3a036fb9d3/research/quartic_linked_bounds_20261211/L2) for history tests. |
| Smooth plane quartic with rational origin and full prime order | Degree-two rigidity, Riemann–Roch, Lang isogeny and Weil zeta theorem for (2) | Abstract sets test the hypotheses separately. No actual curve is asserted for these sets. |
| Signed triple sums, bounded list of offsets, fixed base and public menu | Fourier majorant (3)–(4), Cauchy–Schwarz (5), generator law and truncation in NOTE | Signed filtered supports, energy counts, exhaustive menus and spectral controls |
| Unrestricted triple assignments, uniform nonzero generator | Block construction and random public menu in OBSTRUCTION | One explicit finite instance |

All mathematical statements have written arguments only. No Lean declarations or kernel checks are supplied. The finite checks are synthetic consistency tests. They neither certify the asymptotic theorem nor measure running time or the probability of successful recovery. [pcc:unverified]
