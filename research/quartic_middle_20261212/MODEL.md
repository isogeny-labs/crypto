# Frozen angular extension checks

Follow [#7950](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/README.md). Commit this protocol with its hash before measurement. Run deterministic Rust with overflow checks enabled and warnings denied. Use exact arithmetic and synthetic examples only. No timings or fitted exponents. [pcc:unverified]

## Local complexes

For one, two and three independent nontrivial Jordan blocks acting on separate tensor factors, compare the ordinary torus cochain dimensions and the image-subcomplex cohomology with the one-factor tensor predictions. Use lengths 2 and 3 in all combinations. Add a semisimple sign in a separate coordinate, and a finite three-cycle tensored with unipotent motion on one coordinate. Compare by modular elimination in characteristics 101 and 1009. Exhibit positive higher cohomology in the image subcomplex for two identical unipotent directions. This is a check on the local algebra, not a derivation of the middle-extension theorem.

## Curves with angular motion

For thrice- and four-punctured spheres combine dihedral permutations of 3, 5 and 7 labels with two-dimensional nonconstant triangular motion. Use two initial involutions in the first family and four in the second. Check the parabolic cocycle dimension by independent Euler characteristic and direct elimination with the product relation. Require vanishing in the three-cusp case and a bound by four times the angular dimension per permutation orbit in the four-cusp case. Include a higher-complexity negative control by adding another cancelling pair of involutions.

On the two-torus use independent cyclic shifts on squares of side 2, 3 and 5 tensored with commuting unipotent matrices. Compare direct cellular ranks with the single-cover prediction and the rank bound per component. Show that counting all sheets as separate components can overestimate the result. Use the same two characteristics throughout.

## Exponent budget

Verify all inequalities with rational powers. Use $Y=p^{3/22}\tau^{7/8}$, $\tau\ge p^{-77/500}$, the fourteen-prime band of #7950, mean 21/10 and angular cost 21/5. Check the two trace errors, shell endpoints and residual powers. Test both lists, the four lattice terms including the 133/100 global moment, the three incidence costs with tiny mass cutoff 43/50 and short hit 1/10000, and the two-center inequalities with formal box lower exponent 0.37. Verify the moment test independently by every subset of consecutive root gaps including both endpoints and by all 24 gap orderings, and include a divergent endpoint control at excess 1/3. Reject the earlier 131/100 moment at the selected cutoff, the old formal box threshold, the earlier squared gcd cost and a choice of slope that loses all product growth.

Require an isolated native replay of fifteen packages through #7950. Keep the finite controls separate from all general geometric, comparison and asymptotic claims.
