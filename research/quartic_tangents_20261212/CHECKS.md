# Independent synthetic controls

The [design](MODEL.md) and its hash were frozen at 9b1c2827 before measurement. The tests are deterministic. They check algebra, finite examples and controls. The analytic statements, uniform error estimates and geometric inputs require independent mathematical review. [pcc:unverified]

## Correlated derivatives

[correlation.rs](correlation.rs) integrates polynomials on $[0,1]$ with common denominator 360360. Set $u=x(1-x)$, $P=1+ku$ and $\psi=-\log P$. The periodic flux $J=10+Pu(2x-1)$ has
$$
 \int J\psi'=k\int u(2x-1)^2=k/30
$$
even though $\int\psi'=0$. This is an example for the averaging step alone. For every tested linear combination of $J$ and $x$, written $H$, compare $\int PH\psi'$ with $\int PH'-[PH]_0^1$. All [756 comparisons](correlation.txt) passed. Omitting the boundary fails for nonzero linear terms. Replacing the weight by its square fails for nonzero periodic terms. The same $P$ is used for the full family at each $k$.

## Weighted boxes and metrics

[boxes.rs](boxes.rs) uses four kinds of positive weights, including oscillatory weights and a large final layer, across six nested-square sizes. Summing the fractions of new mass in successive enlarged squares is bounded by the log of the mass ratio. The program uses the bit length as an upper bound. [Six outer boundaries](boxes.txt) contain over half the mass although a better intermediate choice exists. The one-dimensional restriction of the changing metric example is checked on 64 scales by direct triangle comparisons. The rescaled values at one and two are two and three.

## Stress region

[feasible.rs](feasible.rs) compares the determinant of the explicit three-by-three trace-free quadratic with the compressed formula and the completed square. It tests the clipped optimum on the ordered grid with step $1/100$. Of 5,151 gradients, 2,334 pass and 2,817 fail. The [206,040 determinant comparisons](feasible.txt) include 40 velocity choices at each gradient. The example $(0.85,0.05)$ passes the axis-only comparison and fails the full one.

## Moving flux

[tube.rs](tube.rs) computes in $\mathbf Z[Z]/(Z^4+4Z-4)$, rechecking the earlier dual equations and the new characteristic slope and first derivative cancellation in both flux entries. The signs use a rational bracket on the positive root. The program compares the unnormalized stress evaluated at the moving parameter with the separately expanded residual for $L=16,32,64,128$ and integer transverse coordinates in $[-2L,2L]$. All [1,928 rows](tube.txt) agree. An outward interval check gives an absolute residual at most $500/L^2$ on these samples. The continuum estimate uses bounded polynomial coefficients. The program also checks the dyadic drift and iterated square-root rates with a constant drift as a failed control.

An initial expansion used $-1$ in place of $-2$ for the second quadratic coefficient. The direct calculation rejected it. After correction, a power-basis interval bound exceeded the checked integer range for large coefficients. The final sign test uses Horner evaluation with downward rounding at each step, retaining checked overflow and the original cap.

## Native replay

Run `sh replay.sh` here for the four local programs. The script verifies both manifests, compiles with warnings denied and overflow checks enabled, and compares the transcripts. For the full chain put [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/CHECKS.md) and its pinned predecessors in adjacent directories, using separate checkouts as needed. The isolated replay with rustc 1.100.0 matched all 31 summaries. The scripts use a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_contact_20261212 ../quartic_wall_20261212 ../quartic_strips_20261212 ../quartic_ranks_20261212 ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
