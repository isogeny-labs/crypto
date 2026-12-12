# Verification and limitations

The [protocol](MODEL.md) was frozen at 4ff8298a before measurement. These are deterministic checks of formulas and finite examples. The asymptotic estimates, cohomology inputs and geometric conclusions require independent mathematical review. [pcc:unverified]

## Controls

* [levels.rs](levels.rs) builds integral symplectic block examples by determinant-one shears and modular inverses. Both unipotent signs occur, six examples require mixed local signs and one has trace four with a nonzero determinant at that sign. It computes actual principal differences and compares repeated weights on [2,250 ordered pairs](levels.txt). Dropping the shared factor fails 1,480 times.
* [angular.rs](angular.rs) computes 96 triangular convolutions and their first differences. It generates positive roots and signed permutations and finds [558 regular dominant shifts](angular.txt) at bandwidth 64. It checks the strip and core exponents including the proximity branches and the insufficient squared tail estimate.
* [boxes.rs](boxes.rs) uses moduli 129 and 141, common divisor three, with both shears one. It enumerates cyclic lifts, solves for first residues and checks the determinant. Of [six close off-diagonal lifts](boxes.txt), four require the shear. A deliberately excessive shear in a modular determinant example violates the width test. Independent enumeration of positive products agrees with the squarefree sum. The mesh and prime band controls use both cutoffs.
* [budget.rs](budget.rs) brackets $C$ to within $10^{-9}$ using the polynomial $4w^2-5w-25$ with $w=C(C-2)$, increasing near this root. It rounds the reciprocal and scaled gain outwards and checks both endpoints under positive denominator clearing. The 14-prime lower band comparison was rewritten with a common denominator to remove integer truncation, with unchanged output. It checks the two gcd exponents, cusp costs, both lists, power and log balances, incidence and the extreme boundary. The current line bound fails at $v=2.501$. The general eight estimate without packing fails at $\eta=0.327$.

## Two trials

Both use near slope $333/250$, intermediate exponent $0.142-0.85t$ and extreme threshold $0.862$. For each row use $b=(3/2)/(11-v\delta)$ and $\kappa=1/(11-v\delta)$. The margins in the [transcript](budget.txt) are lower bounds in millionths of an exponent, measured above the corresponding $b$.

| $v$ | $\eta$ | First join | Short boundary | $b$ rounded | Eight | Bridge | Intermediate mean | Short | Extreme |
|---|---|---|---|---|---|---|---|---|---|
| 2.38 | 0.273 | 0.01775 | 0.1653 | 0.14677625 | 122 | 25 | 1223 | 157 | 2557 |
| 2.5 | 0.327 | 0.0205 | 0.1659 | 0.14734353 | 850 | 69 | 656 | 123 | 1989 |

The first row uses only the trace-square bound on general returns at eight. The second needs the local sign packing. The earlier extreme cutoff fails for both. The two active near terms have zero power margin at $t=0$ and are balanced in logs. The table measures no running times.

## Native replay

Run `sh replay.sh` here to verify both manifests, recompile with overflow checks and warnings denied and compare the four transcripts. For the full replay put [#7987](https://github.com/isogeny-labs/crypto/blob/3ecc04377271414c1c2aab173479afe96c67e3a9/research/quartic_ranks_20261212/CHECKS.md) and its pinned predecessors in adjacent directories using separate checkouts as needed. The isolated replay matched all 28 summaries with rustc 1.100.0. Tools include a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_ranks_20261212 ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
