# The complete three-summand Semaev certificate Hilbert function

**Standing** Written proof and exact producer replay. Independent review and Lean formalization remain pending. [pcc:unverified]

Let \(E/\mathbb F_p\) be nonsingular in short Weierstrass form, with \(p>3\), and let \(R\) be a finite target outside \(E[2]\). Let \(b\ge3\) be the symbolic base degree and \(r=b-2\). Write \(H_b(e)\) for the dimension of the full-chart homogeneous polynomial certificate rows of degree \(e\), linear in the base coefficients and annihilating all degree-\(\le b\) multiples of the target-conditioned norm. Set
\[
s=3(e+2)/2-2(r+1),
\qquad \chi(e)=3\binom{e+2}{2}-r(2e+5).
\]
Then \(H_b(e)=0\) for \(e<0\) or \(s<0\), and \(H_b(e)=\chi(e)\) for \(s>1/2\). The two transition cases are:
\[
\begin{array}{c|c|l}
s&(r,e)& H_b(e)\\\hline
0&(3n-1,4n-2)&
0\ \text{if }N\nmid2n,\quad 1+\lfloor n/N\rfloor\ \text{otherwise}\\
1/2&(3n-2,4n-3)&
n+1\ \text{if }N\nmid2n,\quad
n+1+\lfloor n/N\rfloor-\boldsymbol1_{N\mid n}\ \text{otherwise}.
\end{array}
\]
Here \(n\ge1\) and \(N=\operatorname{ord}([2]R)\). All possible slopes are integral multiples of \(1/2\), so this gives the Hilbert function at every degree. [pcc:unverified]

## 1. The conductor restriction sequence

Use the normalized signed incidence \(f:I=\mathbb P_E(K)\to E\) and conductor \(\Delta\) from [PR #7890](https://github.com/isogeny-labs/crypto/pull/7890). Here \(L=\mathcal O_E(2O+R)\), \(K\) is its evaluation kernel, and \(B=K^\vee\) is stable of rank two and degree three. For \(e\ge0\) put \(j=e+2\). The pulled-back row line on \(I\) is \(\mathcal O_I(j)\otimes f^*\mathcal O_E(-2(r+1)O)\). Restrict to \(\Delta\) and push to \(E\). The exact sequence is
\[
0\longrightarrow W\longrightarrow V\longrightarrow M\longrightarrow0,
\]
where
\[
\begin{aligned}
V&=\operatorname{Sym}^{j}B\otimes \mathcal O_E(-2(r+1)O),\\
W&=\operatorname{Sym}^{j-1}B\otimes L\otimes\mathcal O_E(-2(r+2)O),\\
M&=x^*\mathcal O_{\mathbb P^1}(e-r+1).
\end{aligned}
\]
The first two bundles have slopes \(s\) and \(s-1/2\). Their semistability follows from the elliptic evaluation-bundle argument of [PR #7888](https://github.com/isogeny-labs/crypto/pull/7888). For the restriction bundle \(M\), the doubled point on the conductor graph is forgotten along \(x:E\to\mathbb P^1\). Thus a normalized section descends exactly when its restriction is in the natural \(+\)-eigenspace of \(H^0(M)\) under negation. In particular,
\[
H_b(e)=h^0(W)+\dim\bigl(\operatorname{im}(H^0(V)\to H^0(M))\cap H^0(M)^+\bigr).
\]

For \(s<0\) semistability gives \(H^0(V)=0\). When \(s>1/2\) one has \(H^1(W)=H^1(V)=0\), so restriction is surjective and \(h^0(V)=\deg V\). The anti-invariant part of the restriction has dimension \(e-r\), using \(x_*\mathcal O_E=\mathcal O\oplus\mathcal O(-2)\) and \(e-r\ge0\) in this range. Subtracting from \(\deg V=(e+3)s\) yields \(\chi(e)\). At \(s=0\), the previous cyclic quotient calculation in [PR #7891](https://github.com/isogeny-labs/crypto/pull/7891) gives the displayed formula exactly. For negative degrees the row bundle lies in a sum of negative line bundles on the section plane.

## 2. The half-slope case

Now take \(r=3n-2\) and \(e=4n-3\), so \(M=x^*\mathcal O(n)\). The zero-slope kernel bundle is
\[
W=\bigl(\operatorname{Sym}^{4n-2}B\otimes L^{-(2n-1)}\bigr)\otimes\mu,
\qquad
\mu=L^{2n}(-6nO).
\]
The line \(\mu\) corresponds to \([2n]R\). On the geometric \([2]\)-cover, \(B\) splits as \(A\otimes U\) with \(U\) of dimension two, as proved in #7890. The degree-zero parenthesized bundle splits into 2-torsion character lines. At each nonidentity deck involution, the even symmetric power has \(2n\) even-index monomials and \(2n-1\) odd-index ones. The determinant twist now has odd exponent and reverses the signs, yielding signed dimension \(-1\). Thus the trivial character has multiplicity \(n-1\), and each of the other three has multiplicity \(n\). It follows that \(h^0(W)=0\) if \(N\nmid2n\), and otherwise \(h^0(W)=n-\boldsymbol1_{N\mid n}\). These counts are integer character counts, including in characteristics dividing \(n\).

If \(N\nmid2n\), then \(H^1(W)=0\) by Riemann–Roch at degree zero. The dimension of the descended space is therefore \(h^0(M)^+=n+1\).

If \(N\mid2n\), compare with the zero-slope calculation at parameters \((r+1,e+1)\). Its restriction target is the same bundle \(M=x^*\mathcal O(n)\). On the \([2]\)-cover, write
\[
C=[2]^*\mathcal O_E(2O)\otimes A^{-1},\qquad
D=A^{4n-1}\otimes[2]^*\mathcal O_E((-6n+2)O).
\]
Restriction in the half-slope problem is multiplication of sections of \(D\) by the degree-\((4n-1)\) products of the two pencil sections of \(C\). The ratio \(D/C=A^{4n}\otimes[2]^*\mathcal O_E(-6nO)\) is trivial as a line bundle, since it is \([2]^*\mu\) up to a constant determinant factor. Thus \(D\simeq C\). The pencil on \(C\) is complete, so its two sections span \(H^0(D)\) after this identification. Their products span exactly the pullbacks of all degree-\(4n\) sections from the pencil's projective line. This is the same upstairs restriction image as the zero-slope problem at \((r+1,e+1)\). Both are subspaces of sections of the same pulled-back \(M\); the choices of line isomorphism differ only by scalars. The equality descends to the prime field because the \([2]\)-deck action preserves each image and taking its invariants is exact in odd characteristic.

Therefore the intersection with \(H^0(M)^+\) is the same as in the earlier zero-slope problem. Its dimension there is \(1+\lfloor n/N\rfloor\), since the zero-slope restriction was injective. Adding the half-slope kernel \(h^0(W)\) gives the stated formula.

## Exact replay

The dependency-free Rust checker constructs the full homogeneous coefficient matrix for each supplied curve, target and degree, and computes its kernel by exact prime-field elimination. The curve law generates the doubled target's order independently of the norm computation. Across 20 synthetic fixture sets it compares 77 graded kernel dimensions, covering negative slope, both transition slopes, and degrees above them. At base degree 15 over \(\mathbb F_5\), the half-slope degree 17 has dimension eight when the doubled target has order two and dimension six when it has order five. The latter checks the case in which the characteristic divides the translation order. Two runs reproduce the same CSV. [pcc:unverified] [Fixtures](fixtures.csv) · [Exact kernels](replay.csv).

    rustc --edition 2021 -C opt-level=3 -C overflow-checks=yes -D warnings replay.rs -o /tmp/semaev-hilbert
    /tmp/semaev-hilbert > /tmp/semaev-hilbert.csv
    diff -u replay.csv /tmp/semaev-hilbert.csv

![Recorded graded kernels at base degree 15 in characteristic five. The two curves differ at the half-slope transition.](regularity.svg)

## Scope and prior art

The Hilbert function counts coefficient-linear polynomial rows over the entire affine monic section chart. It determines dimensions in each degree, without determining minimal homogeneous generators or syzygies. Pencil interpolation, solving-degree bounds, and relation-search costs are separate questions. The normalized degree-zero and cyclic quotient calculations are inherited from the preceding drafts. The new step is the half-slope restriction transfer and the resulting complete graded formula. Publication priority remains unverified. [Critical kernel dimension](https://github.com/isogeny-labs/crypto/pull/7891) · [Threshold and conductor](https://github.com/isogeny-labs/crypto/pull/7890).
