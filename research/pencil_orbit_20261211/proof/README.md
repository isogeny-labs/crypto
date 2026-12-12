# Checking the sequence argument

[Orbit.lean](Orbit.lean) uses Lean 4.34.1. From this directory run

```sh
dest=$(mktemp -d)
lean -o "$dest/Orbit.olean" Orbit.lean
LEAN_PATH="$dest" leanchecker --fresh -v Orbit
```

From the repository root with the pinned toolchain on PATH run

```sh
tools/lean/proof-gate.sh research/pencil_orbit_20261211/proof/Orbit.lean
```

[Check summary](checks.txt) records the source hash, proof gate and fresh
replay. Of the 11 declarations audited, four are defining equations.

## How Section 2 uses noGap

Shift the start of the proposed zero interval to index zero. On all
natural indices extend the exponential-polynomial formula for the sum
of mixed terms as g. Compare it to the actual normalized coefficients
only inside the interval. Let f be one shifted summand of frequency r,
n = 6 and xs list each other frequency six times.

* **away** follows from distinct frequencies.
* **jet** holds since six differences with multiplier r annihilate f.
* **live** follows from the nonzero polynomial of degree at most five,
  nonzero r and six distinct arguments in the field.
* **separated** follows by linearity and commuting differences, since
  each other summand is annihilated by its own six differences.

The formal argument shows that removing xs preserves a nonzero sequence
in the generalized r eigenspace. A zero prefix would shorten by at most
the length of xs, then the recurrence would force total vanishing.
Thus some index below n + length(xs) ≤ 18 survives. The specialization,
verification of the four hypotheses for these polynomials, pivot counts,
geometry and cost estimates are written mathematics outside this check.
