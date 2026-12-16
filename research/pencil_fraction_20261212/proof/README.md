# Rational contour estimates in §§6–7

Use Lean 4.34.1 and its bundled Std. From this directory run

```sh
dest=$(mktemp -d)
lean -o "$dest/Fraction.olean" Fraction.lean
LEAN_PATH="$dest" leanchecker --fresh -v Fraction
```

From root run
`tools/lean/proof-gate.sh research/pencil_fraction_20261212/proof/Fraction.lean`.
[Checks](checks.txt) include the toolchain, axioms, replay and hash.
The gate also audits generated declarations.

* `linearTail` bounds every partial sum of (k+i)(3/4)^i, scaled by
  4^n, by induction. `third` takes k=6 and includes both endpoints
  and the circuit counting factor 4/375. Divide by 375·4^(6+n)
  and 1000 to obtain the bound 69/1000 in §7.
* `step` controls the squared successive-width ratio for k≥6.
  `squareTail` bounds partial sums of (k+i)^2 (81/400)^i, scaled
  by 400^n, using the factor 25/18. `square` combines the four
  short box counts and that tail after replacing 9+i by 9 in the
  denominator. Divide by 9·20^18·400^n and 10^8 to get 23/10^8 in §6.
* Passing to the infinite sums uses monotonicity. The geometric counts
  giving these weights, coupon probabilities, expectation and cost
  comparisons are written proofs. No simulated sampling or numerical
  search enters the inequalities.
