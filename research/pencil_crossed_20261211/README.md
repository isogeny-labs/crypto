# A quartic gap with every member integral

[Frozen protocol](QUESTION.md) · [Lean](proof/Crossed.lean) · [PR #7856](https://github.com/isogeny-labs/crypto/pull/7856)

## Geometric certificate

Put n=d−1, E=(d²−1)(1+(d−2)²). For d ≥ 4 and prime p > 24d,
at most E nonzero v fail the following sufficient tests. In particular
more than half pass for p > max(24d,2E+1). All roots and incidences
in the tests are geometric.

* Require the polynomial b(X)=(−1)^d X^(d²)+X+v to have simple roots.
  There are at most d²−1 excluded v from the derivative. The base lies
  on y=−x^d, with coordinate ring the quotient by b and no point at infinity.
* For t nonzero and finite, a singular point of A+tB has t=−d x^n,
  r=xy with r^n=d^(−2), and
  **dn x^(d+1)+d²v x^d−nr=0**. Conversely these equations suffice.
  Each of the n choices of r gives d+1 distinct nonzero roots. Indeed
  a repeated root makes the derivative of the critical value vanish.
  This derivative equals B times dt/dx at the critical point. As dt/dx
  is nonzero this contradicts base transversality.
* Exclude collisions in t. A second point would be (αx,βy) with
  α^n=β^n=1. Subtracting the two critical equations gives
  d(α−1)x^(d+1)=r(β−1). Both ratios differ from one. This leaves at
  most n(n−1)²(d+1) choices of (r,α,β,x), each determining one v.
  It is safe to exclude all these values, even if some repeat or lie
  outside the prime field.

Thus there are d²−1 distinct interior singular members. Each has a
single ordinary node by its nonsingular diagonal Hessian. A reducible
member would have intersecting components of total intersection length
at least d−1, impossible at a single transverse node. A repeated component
would give a curve of singularities. Both endpoints are irreducible by
their affine graph equations and absence of a line component at infinity.
Each has one unibranch singularity of type (d−1,d) at infinity.

The degree-d forms vanishing on the base span exactly A,B. Substitute
y=−x^d and subtract a multiple of B to kill b. Among degree-at-most-d
monomials the only equal substituted exponents are those of X^d and Y.
The kernel is therefore spanned by A. Every projectivity of the base
preserves the pencil, hence the unordered pair of endpoints, distinguished
by multiplicity at least three. It preserves their singular points as a
pair and is affine diagonal or antidiagonal up to translation. Comparing
degree d−1 forces zero translation. Swapping is then impossible since
only B has a nonzero constant. Diagonal comparison forces both scales
one. A line with d base points would make the two binary restrictions
dependent and split a member, which is impossible.

## Scope

This is an analytic argument for a specified family. There is no new
cohort or single-target complexity conclusion. The separate finite audit
in [#7834](https://github.com/isogeny-labs/crypto/pull/7834) is still
pending checkpoint access.

## Stronger integrality and discriminant result

In fact no exclusions are needed for integrality when v is nonzero.
Use y=−tx−dtv/n in y^n+1/(td) and subtract (−t)^n(x^n+t/d).
The resulting polynomial of degree n−1 has leading coefficient
n(−t)^(n−1)(−dtv/n), nonzero. This bounds even coincident nodes
by d−2, still too few for a split. For a negative control v=0 and
t=−1 give the line X=Y as a component.

On the certified parameters the discriminant orders are n(n−1) at
each endpoint and one at each interior singular member. They sum to
3n². See [formal scope and replay](proof/README.md).

## Full-coordinate result

The two components of one nonzero relation among the six derivatives
span the hidden plane. After normalizing a transverse vector z and
writing J for the restricted Jacobian there, solve Jw=P(z), Ju=P(w).
In the normalized hidden coordinates w=(v,0) and u=(0,v^d). The three
columns w,u,z recover a sparse frame without v. Its leading keys after
one possible cancellation are X^d and XZ^(d−1), disjoint in multiples
through degree 2d−2.

On each certified pencil the supplied/recovered field-work ratio for
the frozen kernel is at least **d⁴/3,932,160** with probability at least
**1−12d/p**, including setup and reversal. The universal ceiling is
6d⁴. This is the full presentation distribution of one pencil at a
time. Direct Hilbert formulas bypass the required computation.

[Illustrated proof](../../papers/crossed-pencil-gap/crossed.pdf) ·
[Build](../../papers/crossed-pencil-gap/README.md) · [Self-review](REVIEW.md)
