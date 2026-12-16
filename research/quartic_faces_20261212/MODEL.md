# Frozen protocol for the genus-three boundary maps

Follow [#7944](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/README.md). Commit this protocol and digest before numerical studies. Use deterministic Rust with overflow checks and warnings denied. All examples are synthetic. No timings, fitted exponents or randomness. [pcc:unverified]

## Faces and orbit dimensions

Enumerate compatible labelled splits for eight leaves through three edges. Check that the three-edge trees with only one even split map to exactly the two-odd-edge parents with three four-valent vertices. Construct all nine refinements independently by pairing flags. Compare the full sets and verify uniqueness of the relevant parent. Check the possibility of several distinct parents if parity is ignored. For every pair of even splits count the labels in the three regions, including nested and disjoint orientations.

For primes 3 and 5 enumerate projective lines in dimension six. Count joint orbits under two commuting independent squared transvections and separately under one block SL2 by graph traversal. Compare with Burnside counts using fixed lines, including ordered pairs of lines at three. Include a repeated-generator control, and a pair of dependent block directions as a negative control for quadratic saving. Check the integral independence criterion on the alternating braid chain with disjoint even intervals.

## Linear algebra and angles

Form three cusp-to-cohomology maps for punctured spheres using the degree-one localization model (boundary circles modulo global sections). Test the kernel formula for the sum on a triple tensor product by direct modular elimination on explicit small matrices, including nonzero individual kernels, overlapping images, a control that ignores overlap and one case with three-way overlap. Check at least two characteristics. These are tests of the linear algebra, independent of the geometric identification.

For the nine positive roots of type C3 and the Weyl orbit of (3,2,1), compare the count of perpendicular factors to the exact polynomial growth degree of the dimension numerator on shifted rays by finite differences. Enumerate regular dominant translates at frequency cutoffs 8, 16 and 32, compare with a direct dominant chamber scan, and test that extending the seven-factor bound to arbitrary directions fails. Compare the second-moment kernel formula with integer convolution for orders 2 through 32 and include the unsquared Fejér control.

## Powers and replay

Use rational exponents. Test 13 primary factors with inner half-width 1/6000 and outer exponents 0.074 and 0.0795. Use product power 1/8 and angular slope 25/32, angular cost 17/4, strip and residual widths of powers 2/3 and 1/2, mass thresholds of powers 71/500 and 43/50, short hit 1/10000 and box lower limit 0.42. Check both prime lists, gcd-squared costs by direct sums and divisor incidence on all triples from the first eight primes above five, shell powers, trace errors, hit, lattice and box margins, and the conservative split at 1/80. Reject twelve factors, one meridian only, the old angular cost at the new slope, and the former two-center range. Compare bounds with exact integer arithmetic.

Require clean replay through all thirteen directories, with #7944 and its pinned predecessors. The finite tests cannot prove the general cohomological and analytic inputs.
