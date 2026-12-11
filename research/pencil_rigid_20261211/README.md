# A quartic sparse gap on a projectively rigid base

[Question frozen before the proof](QUESTION.md) · [Lean source](proof/Density.lean) · [PR #7844](https://github.com/isogeny-labs/crypto/pull/7844)

**Analytic result for review.** For every d ≥ 4 and prime p > 4d there
is a plane pencil for which at least **one quarter** of the frozen
presentations have given/centered field cost at least **d⁴/9600**.
The universal upper bound is 6d⁴. The full unordered geometric base
has trivial projective stabilizer. Constants are conservative.

## Witness and certificate

Write h_c(T) = T^d−T−c. Choose the first nonzero residue u for which
h_u is separable. Choose the first nonzero v for which h_v is separable
and (v/u)^(d−1) ≠ 1. Each of at most d−1 critical points rules out one
value. The ratio test rules out at most d−1 more. Apply these tests over
the algebraic closure, or check separability by polynomial gcd over the
prime field. The inequality on p leaves both choices available.

Use the homogenizations A(X,Z) and B(Y,Z). Their base in Z=1 is a
Cartesian product of two simple d-element root sets S and T. There is
no point at infinity. A map x ↦ ax+b from S onto T would imply

    h_v(ax+b) = a^d h_u(x).

The degree d−1 coefficient forces b=0, then a^(d−1)=1 and v=au.
This contradicts the ratio test. For a map from either factor to itself
the constant comparison forces a=1. The reasoning works over the
algebraic closure, including transformations not defined over the
input field.

Any nonaxis line containing d grid points would give precisely such
an affine bijection. Thus the only d-secants are rows and columns.
Their two concurrency points, each incident to d of those lines, are
intrinsic. A projectivity must preserve the line joining them and hence
be affine. Its linear part is diagonal or antidiagonal. The factor tests
rule out every transformation except the identity.

**Control.** If v=u both factor sets are individually rigid under affine
maps. No nonidentity diagonal symmetry survives. Swapping the factors
still preserves the entire base. This is the weakness of a diagonal screen.

## Presentation density

Use every shear Y ↦ Y+rX+sZ and every left matrix with rows (a,b),(c,e)
as in the frozen question. In the count below retain only r,s,a,b,e,
a+b r^d and c+e r^d nonzero, charging all other choices as potential
failures. Given the shifts, the first row avoids three projective
directions and the second avoids two more besides that first row.
The retained count is (p−1)^4(p−2)^2 out of p²(p²−1)(p²−p).

For each nonzero shear the slope β=b r^d/(a+b r^d) is uniform outside
0 and 1 among retained presentations. In the first block, truncated
division of the second input by the first gives a coefficient of each
positive layer m that is a nonzero factor times a polynomial of degree
m−1 in β. Therefore at most d−3 of the p−2 eligible slopes lose any
particular potential hit. No independence assumption is necessary.

For each shear let the columns of a binary incidence matrix correspond
to eligible slopes and its rows to H=binom(d+3,5) possible first-block
hits across degrees. Each row contains at most d−3 zeros. Counting
ones in two ways shows that at least half the columns retain at least
H/2 hits. Each such hit visits at least binom(d,2) entries. In the
centered frame the second generator needs at most one hit per multiple.
The generator matrix is identical in both arms. No unmixing is free.

## Scope

This is density within one explicit shear and generator distribution,
not a prevalence estimate over all varieties. The sparse elimination
rule is part of the claim. Returning dimensions from the complete
intersection formula alone is cheaper. No time comparison or single-target
complexity conclusion follows. The finite audit in [#7834](https://github.com/isogeny-labs/crypto/pull/7834)
still requires checkpoint access. No research cohort is used here.

[Paper and figure](../../papers/rigid-pencil-gap/rigid.pdf) ·
[Build](../../papers/rigid-pencil-gap/README.md) ·
[Self-review](REVIEW.md) · [Lean replay and scope](proof/README.md)
