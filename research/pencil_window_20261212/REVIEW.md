# Self-review and counterexamples

Independent mathematical review is pending. Section numbers refer
to the [manuscript](../../papers/pencil-window/window.pdf).

| Risk | Test or qualification |
|---|---|
| Declaring the first pencil complete | §2 gives strictly smaller success than dropping the first Poisson intensity. At y=0, full success at the boundary tends to exp(−1) rather than exp(−1/2). |
| Missing rare equal coefficients | The first two agree with probability 1/p. Their conditional deficit is at least (p−1)/2. Ignoring them loses 1/2 in limiting expected deficit and one unit of the logarithmic delay coefficient. |
| Ignoring the target location | Conditional on distinct coefficients the random affine normalization moves the original pair to uniform distinct path positions. This is a symmetry of the input law. No target was selected after sampling. |
| Independently redrawing the third shift | §4 conditions on one cut. The second survival moment exceeds the square of the first by a positive variance. |
| Using a convergence result for growing horizons | §§6–7 control every sequence j growing with j/p tending to zero. The finite-step limiting tail follows by a diagonal choice. The reverse inference from fixed j alone would be invalid. |
| Losing narrow components | At k cuts a short spacing has density k at zero, for each of k+1 pieces. It affects full rank even when neither target lies in it. For fixed k two such gaps have negligible probability at the scale 1/j. |
| Interchanging limits and means | §5 bounds near-period counts, §6 provides a summable bound after averaging the cut count, and §8 separates exact zero defects. The limiting delay has infinite mean. A limit of means was not inferred from weak convergence. |
| Losing the third repeat contribution | A repeated first coefficient restores only its own matching. Remaining lost edges from the other color still obstruct the target when they separate the endpoints. |
| Ignoring later attempts | Expected residual cost after block three is bounded using the count of surviving cuts and an independent restart for each. Conditional on repeated first coefficients a separate bound applies. |
| Treating the finer estimates as runtimes | §10 charges polynomial access, failed draws, setup, path construction, memory and independent checks. Order comparisons are in the stated word model. The asymptotic constants concern attempts. |
| Exact threshold equality | The continuous early formula does not determine integer rounding. At a jump limit the stated bracketing and finite matrix rule apply. At the two-block boundary the remaining asymptotic band is O(log p). |

The [formal map](proof/README.md) records which steps were checked.
The near-period lemma takes an explicit growth inequality. Its application
via the prime-field sumset estimate is written mathematics. No timing,
experiment or checkpoint exception was used.
