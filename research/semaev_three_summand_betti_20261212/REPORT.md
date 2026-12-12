# Minimal graded generators of three-summand Semaev certificates

**Standing** The two transition classes have complete Betti formulas. Exact replay identifies simultaneous generator and syzygy terms in the remaining slope-one class. Its general square-map rank is open. [pcc:unverified]

Let \(S=k[u,v,w]\) be the homogeneous section ring with \(k=\mathbb F_p\), \(p>3\), and let \(M\) be the full-chart certificate module of base degree \(b\ge3\) at a finite target \(R\notin E[2]\) on a nonsingular curve. Write \(r=b-2\), \(N=\operatorname{ord}([2]R)\), and \(H(e)=\dim M_e\). Use \(s(e)=3(e+2)/2-2(r+1)\) from the Hilbert function proof. [Hilbert function](https://github.com/isogeny-labs/crypto/pull/7893).

## The resolution window

The four norm quadrics have no common projective zero. Indeed \(q_3=u^2\), \(q_2=2uv-w^2\), and \(q_1=v^2+2y(R)uw-3x(R)w^2\). The transpose of multiplication by a nonzero binary cubic is surjective on every fiber. With the shift convention \(S(2)_e=S_{e+2}\), the norm matrix therefore gives
\[
0\longrightarrow M\longrightarrow S^{r+3}\longrightarrow S(2)^r
\longrightarrow C\longrightarrow0,
\]
with \(C\) of finite length. Dimension shifting in \(\operatorname{Tor}\) shows that \(M\) has projective dimension at most one. In particular, its first syzygy space in degree \(e\) is the socle of \(C\) in degree \(e-3\), by the degree-three Koszul differential. If \(g_e\) and \(t_e\) denote the two Betti rows, then
\[
\begin{aligned}
g_e &=H(e)-\operatorname{rank}(S_1\otimes M_{e-1}\longrightarrow M_e),\\
g_e-t_e&=H(e)-3H(e-1)+3H(e-2)-H(e-3).
\end{aligned}
\]

Put \(a=\lceil(4r-2)/3\rceil\) and \(d=\lceil4r/3\rceil\). The previously proved Hilbert function gives \(M_e=0\) for \(e<a\) and \(C_e=0\) for \(e\ge d\), by taking the degree-\(e\) Euler characteristic of the displayed sequence. For the sheaf \(G=\widetilde M\) on the section plane, \(H^1(G(e))=C_e\) by line-bundle cohomology, and \(H^2(G(e))=0\) for \(e\ge-2\). Thus \(G\) is \((d+1)\)-regular. Since \(M=H^0_*(G)\) by taking the kernel of the sheafified norm matrix, the generators are in degrees \(a\) through \(d+1\). The socle formula bounds syzygies above by \(d+2\). For \(r=3n-2\), write \(h=H(a)-n-1\); when \(h=0\) we have \(C_a=0\) as well and can replace \(d\) by \(a\). For \(r=3n-1\), put \(t=H(a)\).

The following rows are the coefficients of the Hilbert numerator at \(a,a+1,a+2,a+3\). Later coefficients vanish.

| \(r\) | \(a\) | \(a\) coefficient | \(a+1\) coefficient | \(a+2\) coefficient | \(a+3\) coefficient |
|---|---:|---:|---:|---:|---:|
| \(3n\) | \(4n\) | \(3n+3\) | \(0\) | \(-3n\) | \(0\) |
| \(3n-2\) | \(4n-3\) | \(n+1+h\) | \(4n-1-3h\) | \(3h-5n+3\) | \(-h\) |
| \(3n-1\) | \(4n-2\) | \(t\) | \(5n+3-3t\) | \(3t-4n-1\) | \(1-n-t\) |

In the last two rows the coefficient at \(a+1\) is positive and those at \(a+2,a+3\) are nonpositive. These inequalities follow from \(N\ge2\), \(0\le h\le \lfloor n/2\rfloor\), and \(0\le t\le 1+\lfloor n/2\rfloor\), with \(h=0\) for \(n=1\).

## Injectivity at the first degree in the two transition classes

Suppose \(r=3n-1\) or \(3n-2\), so that \(s(a)=0\) or \(1/2\), respectively. The normalization exhibits \(M_a\) as a subspace of sections on \(I=\mathbb P_E(K)\), where \(K\) is the evaluation kernel for \(L=\mathcal O_E(2O+R)\). Over an algebraic closure, pull back along \([2]:E'\to E\). The pullback of \(B=K^\vee\) is \(A\otimes U\), with \(A\) a degree-six line and \(U\) a constant two-dimensional space. The projective deck action on \(\mathbb P(U)\) is faithful and the induced projective representation has no common invariant line, by the theta-group commutator pairing used in the critical-dimension proof. On \(I'\simeq E'\times\mathbb P^1\), the normalized row line in degree \(a\) is \(D\boxtimes\mathcal O(a+2)\), with \(\deg D=4s(a)\). [Doubling cover and descent](https://github.com/isogeny-labs/crypto/pull/7891).

Evaluate a putative linear relation among normalized rows at a point \(z\) of the projective line. The three coordinates of the section plane restrict to a surjection \(\mathcal O_{E'}^3\to A\) up to a constant line, and the relation gives a section of its kernel tensored with \(D\). Choose \(z\) fixed by a nonidentity deck involution. The surjection then descends to the degree-two elliptic quotient of \(E'\) by that involution, where its target has degree three. The three sections downstairs are independent. A constant vector giving zero upon projection to \(z\) also gives zero upon projection to every deck translate of \(z\), since its section of \([2]^*B\) is invariant. At least one translate is distinct, and the two distinct quotient lines detect every vector in \([2]^*B\). The original constant vector is therefore zero, since \(k^3\to H^0(E,B)\) is injective by the evaluation sequence.

The surjection downstairs is consequently the complete degree-three evaluation map on an elliptic curve. Its kernel is stable of slope \(-3/2\), by the elliptic evaluation-bundle argument, and the pullback kernel at \(z\) is semistable of slope \(-3\). After tensoring with \(D\) it has negative slope because \(\deg D\in\{0,2\}\). There are no sections on this fiber. Upper semicontinuity gives the same vanishing on a dense open of the projective line. A global multiplication relation is zero there and hence zero on the product. The descended multiplication map \(S_1\otimes M_a\to M_{a+1}\) is injective as well.

## Surjectivity after the transition degrees

The kernels \(K_z\) of the three-coordinate evaluation maps on \(E'\) are semistable at every pencil point \(z\). The deck eigenlines were treated above. At a point with trivial deck stabilizer, a fiber of the map \(E'\times\{z\}\to\mathbb P^2\) has length at most three. To see this, take the signed incidence fiber over the given divisor on the section plane. It is the divisor itself and has length three. The base-changed fiber over it is étale of degree four, and above each geometric support point the four lifts have distinct pencil coordinates. The chosen slice meets at most one of them. Its local length is bounded by the length at the corresponding point of the signed incidence fiber.

If \(K_z\) had a destabilizing saturated subline, its degree would be at least \(-2\). The three coefficients of a subline of degree at least \(-1\) in \(\mathcal O^3\) would be proportional since a line of degree at most one has at most one section. This would give a constant linear relation among the three coordinates, which is excluded by the deck-translate argument above. A subline of degree \(-2\) gives coefficients in the complete pencil of a degree-two line \(J\). After a constant basis change they are \((s_0,s_1,0)\). In the resulting relation \(s_0t_0+s_1t_1=0\) the pencil has no base point. Thus \((t_0,t_1)=(-s_1,s_0)q\) for a section \(q\) of \(A\otimes J^{-1}\). Its zero divisor has length four and lies in a single fiber of the plane map, a contradiction. The remaining deck stabilizers have order two since there is no common invariant line.

Write \(\Omega_1=\Omega^1_{\mathbb P^2}(1)\). On the cover, the normalized row line with the conductor removed, in row degree \(e\), has form \(D_0\boxtimes\mathcal O(e+1)\), where \(\deg D_0=4s(e)-2\). Tensor by the pullback of \(\Omega_1\), which is the kernel of the three-coordinate evaluation map on the product. For \(d_0=\deg D_0\in\{4,6\}\), semistability of \(K_z\) gives \(H^1(K_z\otimes D_0)=0\) on every fiber. Push to the pencil line to obtain a bundle \(T\) with
\[
0\longrightarrow T\longrightarrow \mathcal O^{3d_0}
\longrightarrow \mathcal O(1)^{d_0+6}\longrightarrow 0.
\]
Here \(H^0(T)=0\): a relation constant in the pencil coordinates lies in \([2]^*L^{-1}\otimes D_0\) on \(E'\), a negative-degree line, by the pulled-back evaluation sequence. Hence every splitting summand of \(T\) has degree at most \(-1\). Since the rank is \(2d_0-6\) and the degree is \(-d_0-6\), every summand has degree at least \(-(13-d_0)\). It follows that \(H^1(T(e+1))=0\) for \(e+1\ge12-d_0\). The same vanishing holds on the original incidence by the degree-four trace splitting.

The conductor quotient of the descended row line is its invariant restriction, which pushes to \(\mathcal O_{\mathbb P^1}(e-r+1)\) on the conductor line in the section plane. Tensoring with \(\Omega_1\) restricts there as \(\mathcal O\oplus\mathcal O(-1)\). Its first cohomology vanishes for \(e\ge r-1\). The conductor exact sequence now gives \(H^1(G(e)\otimes\Omega_1)=0\) whenever the vanishing above applies. The Euler sequence then gives surjectivity of \(S_1\otimes M_e\to M_{e+1}\).

Take \(e=a+1\). In the half-slope class \(d_0=6\); the bound applies for \(n\ge2\), and \(h=0\) for \(n=1\) already gives the stronger regularity bound. In the zero-slope class \(d_0=4\) and \(e+1=4n\); the bound applies for \(n\ge2\). For \(n=1\), only the target case \(N=2\) needs a separate calculation since for other targets \(C_a=0\).

### Base degree four at an order-four target

Translate the abscissa to put \(R=(0,s)\) and scale its tangent slope to one. The tangent slope is nonzero since the point \([2]R\) has ordinate zero and \(s\ne0\). The equation becomes \(y^2=(x+s)(x^2+x+s)\), since the tangent \(y=x+s\) meets the curve at \((-s,0)\) after its double intersection at \(R\). Nonsingularity is equivalent to \(s(4s-1)\ne0\). Using the shift \(v\mapsto v+w\), the norm coefficient quadrics become
\[
(2svw,\ v^2+2vw+2suw-sw^2,\ 2uv+2uw-w^2,\ u^2).
\]
The symbolic endpoint certificate checks eight integral polynomial vectors against the degree-three equations and verifies a multiplication minor of size 19 with determinant \(-2^{20}5^3 s^{24}(4s-1)\). Thus the rank is at least 19 for \(p\ne5\). For \(p=5\) the three admissible parameters \(s=1,2,3\) all have rank 19 by exact elimination. Since \(H(4)=19\), the map is surjective in every case. [Symbolic endpoint check](endpoint.py).

## Resulting Betti formulas

For \(r=3n-2\) and \(r=3n-1\), the positive entries in the numerator table are exactly the generators and the absolute values of its negative entries are exactly the first syzygies. For \(r=3n\), the numerator still gives \(3n+3\) generators at \(a\) and \(3n\) syzygies at \(a+2\). A rank defect of size \(\delta\) in the square map \(S_1\otimes M_a\to M_{a+1}\) contributes \(\delta\) generators and \(\delta\) syzygies at \(a+1\).

## Exact rank replay

The checker reconstructs and verifies homogeneous kernel bases, then eliminates their products by the three section coordinates. The main CSV covers 92 degrees on 27 synthetic fixture sets. Over \(\mathbb F_7\) on \(y^2=x^3+3x+1\) at \(R=(2,1)\), the doubled target has order six. Base degree five gives a square rank of 17 out of 18, and base degree 17 gives a square rank of 52 out of 54. The corresponding simultaneous Betti counts are one and two. Controls with doubled-target orders 12 and 18 show that the rank defect can appear when the base degree increases at fixed target.

A second sweep checks the square maps at base degrees five and eight on all admissible pairs over \(\mathbb F_5,\mathbb F_7,\mathbb F_{11},\mathbb F_{13}\), up to coordinate scaling and target negation. It uses 672 fixture pairs and finds 24 defects, all of size one at doubled-target order six. These observations leave the general slope-one rank formula open. [Exact ranks](replay.csv) · [Extra fixtures](extra-fixtures.csv) · [Checker](replay.rs) · [Small-field sweep](sweep.py).

    rustc --edition 2021 -C opt-level=3 -C overflow-checks=yes -D warnings replay.rs -o /tmp/semaev-betti
    /tmp/semaev-betti > /tmp/semaev-betti.csv
    diff -u replay.csv /tmp/semaev-betti.csv
    python3 endpoint.py
    python3 sweep.py | /tmp/semaev-betti --square-sweep > /tmp/semaev-square.csv

![Exact Betti counts over F5 at base degree 15 for two doubled-target orders.](betti.svg)
