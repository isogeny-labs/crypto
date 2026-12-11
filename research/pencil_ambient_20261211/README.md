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
