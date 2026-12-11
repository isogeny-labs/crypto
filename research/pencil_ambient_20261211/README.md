# Recovering a rigid pencil from arbitrary coordinates

[Frozen question](QUESTION.md) · [Lean](proof/Frame.lean) · [PR #7851](https://github.com/isogeny-labs/crypto/pull/7851)

## Recovery argument

Write P=(F,G). In the unknown old variables let A and B be the two
homogenized trinomials with constants u,v. Compute the kernel of

    (q,r) ↦ D_q F + D_r G

on two three-component directions. The four derivatives A_X,A_Z,B_Y,B_Z
are independent by the respective monomials X^(d−1), XZ^(d−2), Y^(d−1),
YZ^(d−2). Thus in the hidden coordinates the two Z components of any
relation vanish by invertibility of the generator matrix. For rows
(a,b),(c,e), the pairs (c e_X,−a e_X) and (e e_Y,−b e_Y) are relations.
The components of a kernel basis therefore span exactly the hidden
plane H given by Z=0. This works even when an entire projection has
smaller rank than H.

For a basis h,k of H solve DP(h)z=DP(k)z=0 for a nonzero z. After
undoing the mixing in the analysis, each test on a plane vector l
reads d l_X^(d−1) z_X = d l_Y^(d−1) z_Y = 0. Hence the solution line
is the third axis. Take the first free variable equal to one. Normalize
hidden coordinates in the proof so z=(0,0,1), absorbing the common
degree-d scalar into the unknown mixing N.

On H the Jacobian J=DP(z)|H is −N. Solve Jw=P(z) and Jt=−P(w).
In the hidden plane these vectors are (u,v) and (u^d,v^d). The constants
are obtained from d,p by the public least-residue construction, charged
from scratch. With U=u^(d−1) and V=v^(d−1) recover

    x = (t−Vw)/(u(U−V)),     y = (t−Uw)/(v(V−U)).

Both denominators are nonzero. The columns x,y,z give the inverse
ambient substitution up to a common scalar. Neither generator has
been changed by a row operation. Transform both arrays, reverse and
compare. Verify the five-term template with its two leading coefficient
columns independent. On any failed test use the supplied inputs and
charge the attempt. This branch is unreachable on the promised orbit.

**Shortcut control.** With T and M both identity the kernel consists
of pairs (q_Y e_Y,r_X e_X). Projecting onto the first component alone
produces a line. Using both components gives H.

## Scope

The distribution is on presentations of the explicit #7844 pencil.
The comparison requires actual normalized pivot computation. The direct
formula for its Hilbert dimensions is cheaper. No benchmark or single-target
claim follows. The audit in [#7834](https://github.com/isogeny-labs/crypto/pull/7834)
remains pending checkpoint access.

## Full-space bound

For d ≥ 4 and p > 24d prime the ratio of supplied to recovered field
work is at least **d⁴/3,932,160 with probability ≥ 1−12d/p**.
It is at most 6d⁴ on every input. Recovery succeeds on the entire orbit.
The probability qualifier concerns the cost of the original presentation.

Put X=1. Let A',B' denote the transformed trinomials before mixing
and f,g the supplied pair. Require nonzero constants of A',f,g and
both first derivatives of B'/A' at the origin. The three constant
tests and the two cleared derivative tests are nonzero polynomials
of total degrees d,d+1,d+1,2d,2d in the matrix entries. The shear
(X,X+Y+Z,Z) with identity mixing witnesses all five. Before conditioning
on invertibility their combined failure probability is ≤ (7d+2)/p.

Each of L=binom(d+2,2) coefficients of f is a nonzero polynomial
of degree d+1. To witness this, specialize the first hidden variable
to X+Y+Z, the third to zero and the first mixture row to (1,0).
The witness for polynomial nonvanishing need not be invertible.
The expected number of zeros is ≤ L(d+1)/p. Losing over half costs
at most 2(d+1)/p in probability. Conditioning all these estimates
on the two determinants therefore costs at most (9d+4)/(p−5) in total.

Now fix a good T, requiring only the tests on A' and B'/A'. Write
R=B'/A', r=R(0), D=R−r and h=a+br. Among first rows with h nonzero,
β=b/h ranges uniformly over the field. For a monomial of total
degree m in 1,…,d−2, its coefficient in g/f equals det(M)/h²
times its coefficient in the sum of (−β)^(j−1)D^j for 1 ≤ j ≤ m.
This last coefficient has degree exactly m−1 in β because both
linear terms survive. Thus each potential positive-degree hit is
lost with probability at most (d−3)/p. Do not condition on support.

The sum of potential hit counts over degrees is H=binom(d+3,5).
The probability of losing over H/2 positive-degree hits is at most
2(d−3)/p by expectation. The separate g(0) test secures the constant
layer. Adding the bounds gives ≤12d/p. Every surviving hit visits all
entries of its first pivot at two operations each. This forces at
least LH/2 ≥ d⁷/960 field operations. The recovery budget including
the sparse kernel is 4096d³. Details and checks follow in the paper.

[Illustrated paper](../../papers/ambient-pencil-gap/ambient.pdf) ·
[Build and claim map](../../papers/ambient-pencil-gap/README.md) ·
[Self-review](REVIEW.md) · [Formal scope and receipts](proof/README.md)
