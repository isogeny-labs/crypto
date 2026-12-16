# Use the budget gap inside the price combination

Let c=H/M with M=1.998055962. Work with costs multiplied by c.
For a chart multiplier vector λ, the uncorrected combined residual
at these scaled costs is c times its original value minus

    (c−1) S (Σ_A λ_i + Σ_J x_j λ_j).

Therefore for a box with #8457 centered penalty P, one can add
cP minus the minimum of this expression to each corner objective.
The subtraction is valid before interpolation, even if the penalty
becomes negative. The minimum is attained at the parameter corners
by separate affinity in p,t²,w² and x. One can do better by
maximizing the combined expression at those same corners, since
the negative term is affine separately and hence does not spoil
the perspective convexity of the heavy penalty.

First start from #8458, then use the #8325 checker with this
adjustment at U≤10⁻⁷. The initial triangle uses x₄≥23/64,
x₆≥11/64 and ordering. Its vertices in units of 1/128 are
(46,41,41), (46,60,22), (84,22,22).
