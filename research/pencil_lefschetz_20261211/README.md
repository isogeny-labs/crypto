# The frame and the mixture in a Lefschetz pencil

[Frozen question](QUESTION.md) · [Lean](proof/Lefschetz.lean) · [PR #7861](https://github.com/isogeny-labs/crypto/pull/7861)

## Geometric argument for review

Write n=d−1 and N=3n². Use the 24 independent coefficients frozen in
the protocol. On the affine chart Z=1 write x=X/Z and y=Y/Z. For finite t
the vertical derivative of A+tB is

    H = d x^n + 1 + t n x^(n−1)y.

At a singularity x is nonzero. The incidence H=0 has dimension two
in (x,y,t). Vanishing of the value and y derivative imposes two more
independent linear conditions on C. A singularity on the base requires
also B=0, independent through D. For a degenerate Hessian, when H_x
is nonzero, the second y derivative of C imposes one more independent
condition. When H_x=0 the mixed derivative n t x^(n−1) is nonzero,
so the Hessian is already nonsingular. Thus each bad incidence projects
into a subset of dimension at most 23.

For two singularities at distinct y, fixed t and two vertical equations
leave dimension three. Two values and two first derivatives impose four
independent conditions by cubic interpolation. At the same y, equality
of the y derivatives gives t x^n=t r^n at the two vertical coordinates
x,r. Thus x^n=r^n, using the vertical equations if t=0. Subtracting
the two values and the two vertical equations multiplied by their own
coordinates gives (x−r)(x^n+1)=(x−r)(d x^n+1)=0. Hence x=r.

At Z=0, Y=1 the vertical equation is x^(n−1)(d x+nt)=0, now with
x=X/Y. This locus has dimension one and two independent conditions
remain from the constant and linear terms in Z/Y. The last point
[1:0:0] is absent for finite t. B is smooth for squarefree D with
D(0,1) nonzero, by its X derivative and the Y derivative at [1:0:0].
These are nonempty open conditions. This proves generic transversality
and at most one ordinary node in each singular fibre.

The reduced discriminant of plane forms has degree N. Its binary
restriction is squarefree on the preceding open set since a unique
node off the base is a transverse crossing. Conversely squarefreeness
excludes collisions, degenerate singularities and singular base points.
The binary discriminant test costs at most 2N(N−1) in coefficient
degree. Add the rank and nonzero tests described below for a uniform
finite-field estimate. Geometry and input sampling are outside the
charged array-to-output calculation.

## Intrinsic frame

On third symmetric directional derivatives the joint annihilator is

    span{u²w, u h w, u h²}

in hidden direction variables u,h,w for X,Y,Z. Require the four order
three derivatives of D to be independent, witnessed by the monomial
Y³ Z^(d−3). The B component then separates the four binary cubics and
the u³, u²h terms. The A component separates u w². This leaves the
three displayed monomials. The two linear relations among them have
columns (h,−u,0) and (0,h,−w). Their signed minors recover the three
quadrics after division by u, up to one scalar, in any kernel basis.
Recover u by the common linear multiplier. Multiplying u into the
quadratic space identifies the line w. Multiplying w gives the plane
spanned by u,h. Intersecting its symmetric square with the quadrics
recovers the line h² and differentiation gives h.

Every projectivity of the reduced complete-intersection base preserves
its degree-d pencil and hence each axis. Diagonal substitution keeps
A and B separately by their X-leading coefficients. Nonzero coefficients
of Z^d and Y Z^(d−1) in C force the Y and Z scales equal, and XZ^(d−1)
forces the X scale equal too. Also require D's Y^d coefficient nonzero
for the kernel. The extra tests cost at most seven in degree.

No measurements. The finite audit in [#7834](https://github.com/isogeny-labs/crypto/pull/7834)
remains separate and pending checkpoint access.

## Sharp costs

For d ≥ 14, p > 2E prime and E=2N(N−1)+7, at most E/p of coefficient
tuples are excluded. On every certified pencil and for every fixed
invertible generator matrix, the following orders hold with probability
at least 1−3d²/p over the uniform ambient matrix.

| Policy | Field work | Supplied divided by policy |
|---|---|---|
| Supplied | Θ(d⁷) | 1 |
| Recovered axes, both first-row entries nonzero | Θ(d⁴) | Θ(d³) |
| Recovered axes, one first-row entry zero | Θ(d³) | Θ(d⁴) |
| Recovered axes and ordered generators | Θ(d³) | Θ(d⁴) |

The last three costs are deterministic on this orbit. Two of the p+1
first directions are exceptional. In the identity control the quartic
ratio needs only a coordinate change. For generic mixtures an extra
power of d persists in the same recovered frame. This distinguishes the
roles of the policies. No optimality over every possible frame is claimed.

[Paper](../../papers/lefschetz-pencil-gap/lefschetz.pdf) ·
[Build and sources](../../papers/lefschetz-pencil-gap/README.md) ·
[Self-review](REVIEW.md) · [Proof boundary and receipts](proof/README.md)
