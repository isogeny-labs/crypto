# Minimal graded generators of three-summand Semaev certificates

**Standing** The two transition classes have complete Betti formulas. In the slope-one class, explicit polynomial rank conditions determine the resolution at every target. There are universal tables at doubled orders six, twelve, eighteen and twenty-four and generic tables at doubled orders thirty, thirty-six, forty-two and forty-eight. The transport trace is universal at doubled orders two through sixty-one and in residues one, two and three at every order. This settles the full Betti table at the checked orders away from the remaining higher multiple-of-six cases. The first three initial defects are classified at every target. The exact witness replay constructs and verifies the minimal maps in six prime-field cases. [pcc:unverified]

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

## Finite recovery of the square-map defects at a fixed target

Use the norm surface \(Y\subset\mathbb P^1_x\times\mathbb P^2\). Write \(\mathcal L=\mathcal O_Y(-3,4)\) and \(\mathcal B=\mathcal O_Y(-1,2)\otimes\pi^*\Omega_1\), where \(\pi\) is the section-plane projection. The square-map defect for \(r=3n\) is
\[
\delta_n=h^0(Y,\mathcal B\otimes\mathcal L^n).
\]
Indeed finite duality identifies the row sheaf with the pushforward of \(\mathcal O_Y(-r-1,e+2)\), and the Euler sequence identifies the kernel of multiplication with its tensor by \(\Omega_1\).

The critical-degree calculation of [PR #7891](https://github.com/isogeny-labs/crypto/pull/7891) gives a basepoint-free pencil for \(\mathcal L^N\). At critical index \(N\), the line on the final negation quotient has degree one and all four branch signs are positive. Its two sections generate on the conductor. On the doubled normalization they are polynomials in the single pencil coordinate \(z\), and the conductor surjects onto \(\mathbb P^1_z\). They generate there as well, hence generate on \(Y\). Let \(f:Y\to\mathbb P^1\) be this pencil, so \(\mathcal L^N=f^*\mathcal O(1)\). On the doubled normalization it is the composite of projection to \(\mathbb P^1_z\) with a degree-\(4N\) map \(h:\mathbb P^1_z\to\mathbb P^1\); on the conductor line its degree is \(N\).

For \(0\le j<N\), let \(\mathcal E_j=f_*(\mathcal B\otimes\mathcal L^j)\). The conductor sequence expresses it as the kernel of a map \(A_j\to B_j\) of bundles on the pencil base. Here \(A_j\) is the normalized pushforward and \(B_j\) is the conductor anti-invariant pushforward. Explicitly, \(B_j\) is the pushforward of \(\mathcal O(j-1)\oplus\mathcal O(j-2)\) along the degree-\(N\) conductor map. The normalized bundle on the doubling cover is the evaluation kernel on the product tensored with a degree-four line on \(E'\) and \(\mathcal O(4j+2)\) on \(\mathbb P^1_z\). It has no higher direct image along the elliptic fibers by the semistability proof above. Consequently \(A_j\) is a direct summand of \(h_*T(4j+2)\), where \(T\) is the rank-two bundle of degree \(-10\) from the pencil evaluation calculation at \(d_0=4\). The summand follows from trace along the degree-four doubling cover. Higher direct images also vanish downstairs by the same trace splitting.

Every summand of \(A_j\) and \(B_j\) has degree at most zero. Indeed their twists by \(\mathcal O(-1)\) have no sections. For \(A_j\) this follows from the bound \(-1\) on the largest summand degree of \(T\), since \(4j+2-4N-1<0\). For \(B_j\), the two conductor-line degrees become \(j-1-N\) and \(j-2-N\). Both bundles have rank \(2N\) and degree \(2j-1-2N\). For \(A_j\), use the Euler sequence and normalized row Euler characteristics \(4n+3\) and \(10n+10\) in the two adjacent row degrees. The result is \(\chi(A_j(k))=2(j+kN)-1\). For \(B_j\) the same polynomial follows directly from its two conductor-line degrees.

Write \(\mathcal E_j=\bigoplus_i\mathcal O(c_{ji})\). Each \(c_{ji}\le0\) since \(\mathcal E_j\) injects into \(A_j\). Projection gives
\[
\delta_{j+kN}=\sum_i\max(0,k+c_{ji}+1),\qquad k\ge0.
\]
The bounds below show that three consecutive exact degrees in each residue class determine every term.

### Generic gluing along the cycle

In the signed incidence, mark one point of a sum-\(R\) divisor. Write \(U\) and \(U+B\) for its other two points, so the marked point is \(P_B(U)=R-2U-B\). On the doubled normalization the complete pencil fixes their difference up to the two-torsion deck action. Downstairs the pencil coordinate is \(x(B)\). One way to see this is to lift the marked point through doubling, translate the two unmarked points by its lift so that their sum is \(R\), then center by a half of \(R\). The doubled centered point is their difference. On the conductor, \(x(B)=x(P+R)\) with marked point \(P\), and the corresponding involution is \(P\mapsto-2R-P\). In a generic conductor fiber, its pairs give the normalized elliptic components and negation pairs give the edges. The two involutions generate a transitive dihedral action on the \(2N\) marked points. The normalized components consequently form a cycle.

For fixed generic \(B\), the section map on the normalized component is the line through the points \(U,U+B\) in the cubic embedding by \(L\). The rank-two evaluation kernel on this component splits as \(L^{-1}\oplus t_B^*L^{-1}\): each point gives one evaluation line in the kernel and the lines are independent since \(B\ne O\). Both have degree minus three, and their determinant equals the determinant of the kernel. Write \(D_j\) for the row line on this elliptic component before inserting the evaluation kernel. The section-plane hyperplane bundle there is \(A_B=L\otimes t_B^*L\); the norm-coordinate map is \(x(P_B(U))\). Hence \(D_j=A_B^{4j+2}\otimes P_B^*\mathcal O_E((-6j-2)O)\), a degree-four line of divisor-sum class \(-4jR-2B\). The degree-one lines in the split row kernel have classes \(-(4j+1)R-2B\) and \(-(4j+1)R+B\).

The marked points of this component on the conductor are \(U=R\) and \(U=R-B\). At each of these points the unique section of each degree-one factor is nonzero for generic \(B\). In fact equality of either divisor-sum class with either marked point would require \(B=\pm(4j+2)R\) or \([2]B=\pm(4j+2)R\). Thus evaluation at either end is an isomorphism from a two-dimensional section space. Gluing through an edge identifies actual values in the common row-line and plane-cotangent fiber. The composition of these invertible maps around the cycle fixes exactly the values of global sections. In particular \(\operatorname{rank}\mathcal E_j\le2\) for every residue \(j\).

The generic ranks at \(j\) and \(j'=N-1-j\) agree. Adjunction gives \(\omega_Y=\mathcal O_Y(1,-1)\), and the rank-two Euler bundle satisfies \(\Omega_1^\vee\simeq \Omega_1(1)\). Consequently \(\mathcal B^\vee\otimes\omega_Y\simeq\mathcal B\otimes\mathcal L^{-1}\). The pencil map is flat because \(Y\) is integral and the base is a smooth curve. It is Gorenstein, with \(\omega_f=\omega_Y\otimes f^*\mathcal O(2)\). Relative duality and \(\mathcal L^N=f^*\mathcal O(1)\) identify the derived dual of the two-term complex \([A_j\to B_j]\) with \([A_{j'}\to B_{j'}](1)[1]\), where \((1)\) twists on the pencil base. If \(Q_j=\operatorname{coker}(A_j\to B_j)\), this gives \(Q_j^\vee\simeq\mathcal E_{j'}(1)\). Therefore the generic ranks are the same, say \(r_j\le2\), and the free quotient of \(Q_j\) is \(\mathcal E_{j'}^\vee(-1)\). Since \(A_j\) and \(B_j\) have equal Euler characteristics, taking Euler characteristics in the kernel-cokernel sequence yields
\[
\operatorname{length}(Q_{j,\mathrm{tors}})=r_j+\deg\mathcal E_j+\deg\mathcal E_{j'}.
\]
Neither degree is positive, so every splitting degree of \(\mathcal E_j\) is at least \(-r_j\ge-2\). The multiplicities of \(\mathcal O\), \(\mathcal O(-1)\), and \(\mathcal O(-2)\) are hence recovered by the first three terms of the sequence. Specifically, if \(d_k=\delta_{j+kN}\), their multiplicities are \(d_0\), \(d_1-2d_0\), and \(d_2-2d_1+d_0\), respectively. This determines the entire Betti table at every base degree using three exact square maps per residue class for each fixed target.

### Paired residue recovery and the half period

Write \(a=\delta_j\), \(b=\delta_{N-1-j}\), and recall that the common generic rank is \(r_j\le 2\). Across a pair of residues, exactly \(a+b\) of the \(2r_j\) splitting summands are trivial. The sum of their degrees is at least \(-r_j\), so
\[
\max(a,b)\le r_j\le\min(2,a+b).
\]
In particular the initial defects vanish in both residues exactly when the entire pair has no defects. If \(a+b=r_j\), every nontrivial summand in the pair has degree minus one. If \(a+b=2r_j\), every summand is trivial. The only unresolved rank from \((a,b)\) is \((1,1)\), when checking \(\delta_{j+N}\) gives two at rank one or three at rank two. At rank two with \(a+b=3\), the sole nontrivial summand can have degree minus one or minus two. In the class where it occurs, \(\delta_{j+N}\) again distinguishes the cases. This reduces the finite recovery rule to the initial defects and at most one further square map per paired residue.

If \(N\) is even, put \(h=N/2\). There is one nonzero section up to scalars of \(\mathcal L^h\), by the critical-degree formula. Its square is a nonzero section of the base pencil \(\mathcal L^N\). It has no zeros over the generic point of that pencil, so tensoring by this section identifies generic fixed-value spaces in residues differing by \(h\). Their ranks are equal. On the entire surface, multiplication by the same section is injective on sections because \(Y\) is integral, so \(\delta_n\le\delta_{n+h}\).

### Determinantal strata on every torsion locus

The finite recovery rule gives polynomial conditions directly in the coefficients of the norm quadrics. For \(e=4n\), write \(A_e\) for the degree-\(e\) norm matrix and let \(K_e\) be the kernel of ambient multiplication
\[
 (S_e^{3n+3})^3\longrightarrow S_{e+1}^{3n+3},\qquad
 (f_1,f_2,f_3)\longmapsto uf_1+vf_2+wf_3.
\]
In each slot and for each output monomial, choose one preimage and subtract it from every other preimage. These differences give a basis of \(K_e\) over the integers. Let \(D_n\) be the restriction of \(A_e\oplus A_e\oplus A_e\) to that basis. Its \(c_n=(3n+3)4n(4n+2)\) columns have coefficients linear in the quadric coefficients. The exact condition \(\delta_n\ge m\) is the vanishing of all \((c_n-m+1)\)-minors of \(D_n\). Indeed its kernel consists precisely of degree-\(e\) triples of actual norm rows whose coordinate-weighted sum vanishes. For \(n=0\) set \(\delta_0=0\). The same polynomial construction works in any section coordinates. On the Tate chart it is implemented by the monomial preimage routine of the first square replay. [Polynomial matrix construction](first_square.py)

For any exact translation order \(N\), set \(a_j=\delta_j\), \(b_j=\delta_{j+N}\), and \(j'=N-1-j\). The exact order condition and the minors for these initial and shifted indices define the strata over every admissible field. Their common rank \(r_j\) is \(\max(a_j,a_{j'})\) when the lower and upper rank bounds coincide. In the remaining case \(a_j=a_{j'}=1\), it is \(b_j-1\). The numbers of summands of degrees zero, minus one and minus two in residue \(j\) are, respectively,
\[
 a_j,\qquad b_j-2a_j,\qquad r_j+a_j-b_j.
\]
Thus the defect in residue \(j\) is \(a_j\) at index \(j\), and it is \(b_j+(k-1)r_j\) at index \(j+kN\) for \(k\ge1\). The minors give both sides of every exact stratum by imposing \(\delta_n\ge m\) and requiring at least one minor for \(\delta_n\ge m+1\) to survive. This describes the changes in the two Betti rows simultaneously, since each unit of defect contributes one generator and one first syzygy in the critical degree. At a given level the remaining factorization problem is to simplify these equations and determine which strata are nonempty.

On an irreducible curve component \(C\) of an exact-order locus in the Tate chart, let \(d_n\) be the generic defect at index \(n\). A minor of \(D_n\) of size \(c_n-d_n\) is nonzero on \(C\) and vanishes at every strict jump. Each Tate quadric coefficient has total degree at most two in the chart parameters, so Bézout bounds the number of geometric points with a strict jump by \(2(c_n-d_n)\deg\overline C\), where \(\overline C\) is the plane projective closure. If \(c_n=d_n\), the defect is already maximal and the jump locus is empty. Taking the union for \(0\le n<2N\) and using \(c_n=24n(n+1)(2n+1)\) gives the bound \(24(2N-1)(2N)^2(2N+1)\deg\overline C\) for the set where any Betti number differs from its generic value. This uses the generic defects on that component over the field under consideration.

### Exact Betti tables for individual targets

The executable takes short Weierstrass coefficients, a finite target and a base degree. It computes the translation order, or verifies a supplied order by the group law. In the transition classes it applies the Hilbert numerator directly. In the slope-one class it uses the first three norm entries to compute whichever initial and shifted defects are needed by the paired recovery rule. This recovers the table at arbitrarily high base degree from bounded indices on the fixed target. The computation accepts a prime above three, including primes larger than a machine word. The proof of the generator and syzygy construction below supplies the minimal maps from these degree bounds. [Betti table executable](betti_table.py)

For example, `python3 betti_table.py 7 3 1 2 1 59 --translation-order 6` gives 60 generators in degree 76, four generators and four first syzygies in degree 77, and 57 first syzygies in degree 78. The `--fixtures` replay agrees with all 92 graded rows across 27 stored fixtures and checks all 12 paired splitting cases allowed by the rank and degree bounds. It also checks the periodic extrapolation in this example and a square rank over the 89-bit prime \(2^{89}-1\). [Exact Betti fixture replay](betti_table.py)

### An explicit transport matrix

Set \(s_R=y(R)\), \(X(Q)=x(Q)-x(R)\), and use the evaluation vector \(v(Q)=(X(Q)^2,X(Q),y(Q)+s_R)\), so \(v(-Q)=v(Q)-y(Q)v(R)/s_R\). In the degree-three bundle \(L\), take the meromorphic frame for these coordinates with divisor \(J=4(O)-(-R)\). This is the divisor \(2(O)+(R)\) of the usual frame minus the divisor of \(X\). Put \(J_B=t_B^*J\) and define the two divisors on the component parameterized by \(U\) by
\[
\begin{aligned}
D_0&=(4j+1)J+(4j+2)J_B-(3j+1)P_B^*(2(O)),\\
D_1&=(4j+2)J+(4j+1)J_B-(3j+1)P_B^*(2(O)).
\end{aligned}
\]
Let \(Q_i\) be the unique point in the class of \(D_i\), and choose a function \(g_i\) with divisor \((Q_i)-D_i\). Then \(m_i=g_i(R-B)/g_i(R)\) is the ratio of section values between the two ends in the indicated frames. These ratios are independent of the scalar choices for \(g_i\). They can be constructed by principal-divisor arithmetic on the elliptic component, since the prescribed divisor of each function has degree and divisor sum zero.

Orient the component at \(B\) from \(U=R\) to \(U=R-B\). The next component has parameter \(B-[2]R\). The basis at entry is \((v(R),v(R+B))\), and the value at the exit before negation is \(m_0 a\,v(R-B)+m_1 b\,v(R)\) when the entry coefficients are \((a,b)\). The cross-product gauges for the plane hyperplane line on the two sides differ by a sign, which disappears in the even twist \(4j+2\). The abscissa gauge comes from downstairs and is invariant. Using the identity for \(v(-Q)\), transport to the next entry is therefore
\[
\begin{pmatrix}
-y(B-R)m_0/s_R & m_1\\
m_0 & 0
\end{pmatrix}.
\]
The generic rank of \(\mathcal E_j\) is the dimension of the fixed space of the ordered product over the \(N\) translates. This leaves two related questions: evaluate the product in terms of target torsion, and recover the splitting degrees of its fixed-value bundle at the nongeneric fibers.

### The first square defect at every target

Put the target \(R=(0,0)\) in Tate normal form \(y^2-dxy-by=x^3-bx^2\), with \(d=c-1\) and \(b\ne0\). This form is available for a point of order greater than three, by taking its tangent as the horizontal axis and scaling the two nonzero coefficients to a common \(-b\). The norm quadrics in section coordinates \(u,v,w\) are
\[
-bd w^2-bvw,\qquad v^2+dvw-buw+bw^2,\qquad 2uv+duw-w^2,\qquad u^2.
\]
For \(n=1\), the defect is the dimension of the kernel of the square multiplication map in base degree five. Introduce three degree-four forms per slot and impose that the sum of their products by \(u,v,w\) is zero. This constraint has a basis of differences of monomial preimages, leaving \(6(3\binom{6}{2}-\binom{7}{2})=144\) columns. The remaining equations say that each of the three rows belongs to the norm kernel. Eliminating with 133 pivots of the form \(\pm2^i3^k b^l\) and removing duplicate rows up to admissible units leaves a square matrix of size eleven. Its exact determinant is
\[
 2^{11}3^4 b^{12} D_b^4 G,\qquad D_b=16b^2-8bd^2-36bd-27b+d^4+d^3,
\]
where \(b^3D_b\) is the discriminant and
\[
\begin{aligned}
G={}&3b^4-b^3(d^2+11d+10)+10b^2(d+1)^2\\
&+b(d^4-d^3-9d^2-11d-4)+d^6+6d^5+16d^4+24d^3+21d^2+10d+2.
\end{aligned}
\]
Every pivot and row rescaling used in the replay is invertible at all admissible parameters, so this determinant detects the first defect on the whole nonsingular Tate family. [Universal first square-map replay](first_square.py).

Write \(Y=y-(dx+b)/2\) for the completed-square ordinate. Doubling \([3]R\), which has abscissa \(d+1\), gives
\[
 Y([6]R)=\frac{(d+1)G}{2(b-d^2-3d-2)^3}.
\]
For doubled order \(N>6\), the denominator is nonzero because it is proportional to \(Y([3]R)\). Also \(d+1\ne0\), since \(Y([2]R)=b(d+1)/2\), and \([6]R\) is neither the origin nor two-torsion. Thus \(G\ne0\) and \(\delta_1=0\). The previously checked low orders give \(\delta_1=1\) at doubled order six and zero at all other orders.

For \(6\mid N\), \(N\ge12\), the rank-two formula in residue one and the paired degree bound now give \(\mathcal E_1=\mathcal O(-1)^2\) and \(\mathcal E_{N-2}=\mathcal O^2\). The rank-two half-period modification gives \(\mathcal O\oplus\mathcal O(-1)\) in residues \(h+1\) and \(h-2\). This settles all rank-two splittings at order twelve.

### The second square defect at every target

In base degree eight the monomial-preimage construction leaves \(9(3\binom{10}{2}-\binom{11}{2})=720\) columns. Unit elimination removes 679 of them. The remaining equations reduce to 45 rows on 41 columns after removing duplicate rows and dividing row or column factors supported on the discriminant, \(b\), two or three. Number the residual rows from zero as in the replay. The four rows outside the chosen minor satisfy
\[
 2b\rho_{18}=\rho_{17}-\rho_{16},\qquad
 \rho_{24}=b\rho_{22}-\rho_{23},\qquad
 2b\rho_{30}=\rho_{29}-\rho_{28},\qquad
 \rho_{34}=\rho_{32}+2b\rho_{33}.
\]
Thus the remaining square matrix detects rank over every admissible target.

Write \(G\) for the first square-map factor above and \(H_{24}\) for the monic degree-sixteen factor in \(b\) of the completed-square ordinate numerator of \([12]R\). The residual determinant is
\[
 -2^{51}3^{20}b^{70}D_b^{20}G H_{24}.
\]
For an exact proof, use the checked integer row and column bounds \(a_i,b_j\) such that every nonzero entry satisfies \(\deg_d M_{ij}\le a_i+b_j\). Their sum bounds the determinant's degree in \(d\) by 245. The 246 exact integer evaluations at \(-123\le d\le122\) certify equality in both parameters. All four shards passed. The modular calculation in characteristic 65537 independently verifies the same determinant. [Exact second square-map replay](second_square.py).

For the torsion interpretation put \(c=d+1\), \(k=b-d^2-3d-2\), and \(J_8=2b^2-bd^2-5bd-4b+c^2\). The chord and tangent formulas give
\[
 Y([4]R)=-\frac{b J_8}{2c^3},\qquad
 Y([12]R)=-\frac{J_8 H_{24}}{2c^3 k^3 G^3}.
\]
The replay checks these identities after clearing denominators. If \(N>6\), the factors \(c,k,G,J_8\) are units: the first three otherwise place \([2]R,[3]R,[6]R\) at two-torsion, and the last would place \([4]R\) at two-torsion. Thus \(H_{24}=0\) exactly when \(R\) has order twenty-four in this range. The determinant then gives a nonzero defect and the residue-two transport rank of one bounds that defect by one. The low-order tables give defect one at doubled order six and zero at the other low orders. Therefore \(\delta_2=1\) exactly at doubled orders six and twelve, and it is zero at every other order.

At order twelve this makes \(\mathcal E_2\) and \(\mathcal E_8\) trivial lines. Combined with the first defect and the rank-two half-period formula, the only undetermined order-twelve degree is the remaining rank-one pair in residues three and nine. For every multiple of six from order eighteen onward, residue two has rank two and \(\delta_2=0\). Hence \(\mathcal E_2=\mathcal O(-1)^2\), \(\mathcal E_{N-3}=\mathcal O^2\), and their half-period partners both split as \(\mathcal O\oplus\mathcal O(-1)\). This completes the rank-two splitting data at order eighteen.

### The third defect on the order-twenty-four locus

In base degree eleven the monomial-preimage elimination gives 2,016 columns. The unit-pivot reduction removes 1,909 columns. After eliminating duplicate constraints and rescaling by admissible units, there are 119 rows on 107 columns. There is a square residual presentation at every admissible target. Each of rows 34, 36, 41, 63, 66, 77, 80, 83, 88, 100, 103 and 106 is an exact combination of two retained rows, with indexing starting at zero. For example, \(48\rho_{36}=\rho_{33}-\rho_{35}\), \(3b\rho_{63}=\rho_{61}-\rho_{62}\), and \(384b^2\rho_{88}=\rho_{86}-\rho_{85}\). All denominators are units on the nonsingular Tate chart. Thus the third defect is exactly the nullity of the remaining 107-by-107 matrix, including on the torsion loci. Let \(H_{24}\) be the monic primitive order-twenty-four factor from the second square map. It is irreducible over \(\mathbb F_{65537}[b,d]\) by exact polynomial factorization. Monicity in \(b\) ensures every nonconstant factor over \(\mathbb Q[b,d]\) would retain positive \(b\)-degree modulo that prime, so \(H_{24}\) is also irreducible in characteristic zero.

Write \(M_3\) for that square matrix and \(\Delta_{\mathrm T}\) for the Tate discriminant factor used in the unit reduction. On the line \(d=0\), its determinant is exactly
\[
 \det M_3(b,0)=2^{421}3^{228}b^{379}\Delta_{\mathrm T}(b,0)^{56}
 G(b,0)H_{24}(b,0)H_{36}(b,0),
\]
where \(G\) is the order-twelve factor from the first square map and \(H_{36}\) is the primitive order-thirty-six factor described below. The product has degree 547 in \(b\). An independently checked row and column degree bound puts the determinant degree at most 561, and comparison at 562 distinct integer abscissae proves the identity. The leading coefficients of the factors on this line are powers of two or three. Thus the determinant is a nonzero polynomial in every characteristic greater than three, and the generic third defect is zero in each of those characteristics and in characteristic zero. On an admissible \(d=0\) fiber the third defect is positive exactly at a zero of the displayed product of the three level factors. [Exact determinant replay](third_determinant.py).

The same product also holds over the integers on the transverse parameter line \(b=1\):
\[
 \det M_3(1,d)=2^{421}3^{228}\Delta_{\mathrm T}(1,d)^{56}
              G(1,d)H_{24}(1,d)H_{36}(1,d).
\]
The right side has degree 308 in \(d\), and the determinant degree bound is 989. Exact agreement at 990 integer values proves the identity. It specializes in every admissible characteristic and gives the exact support of the third defect on the nonsingular part of this line. Run `python3 third_determinant.py --b-one` for this comparison.

### The integral third determinant

The exact polynomial factorization over the integers is
\[
 \det M_3(b,d)=2^{421}3^{228}b^{379}\Delta_{\mathrm T}(b,d)^{56}
              G(b,d)H_{24}(b,d)H_{36}(b,d).
\]
Row and column bounds give \(b\)-degree at most 565, \(d\)-degree at most 989 and degree at most 1220 for weights \((2,1)\) on the determinant. The same bounds hold for the proposed product. Let \(F\) be their difference. At \(d=k\), suppose \(P_k=\prod_{i=0}^{k-1}(d-i)\) already divides \(F\). Then \(F/P_k\) has \(b\)-degree at most \(\min(565,\lfloor(1220-k)/2\rfloor)\). Since \(P_k(k)=k!\) is a unit, one more evaluation than this bound forces \(F/P_k\) to vanish on \(d=k\). Induction through \(k=989\) makes \(F\) divisible by a polynomial of \(d\)-degree 990, so \(F=0\).

The tighter grid needs 357,840 evaluations. At characteristic 65537 independent native FLINT elimination passed all 409,019 evaluations of a grid using the looser weighted bound 1342. The regenerated matrix export matched the one used by the native calculation byte for byte. At the prime \(2^{61}-1\), native elimination passed all 357,840 evaluations. Replay the tighter grid with `python3 third_determinant.py --modular-grid`, optionally adding `--prime 2305843009213693951` or splitting rows with `--shards 4 --shard I` for each \(I=0,1,2,3\). [Full modular determinant replay](third_determinant.py).

Each of the other 35 reconstruction primes passed a shorter certificate that first checked \(b\)-adic order at least 379 at each of the 990 values of \(d\). For each \(d\), choose a basis of relations among the constant rows, replace independent rows by these relations, and divide the resulting rows by their common powers of \(b\). The replacements have invertible determinant over the prime field, so the extracted powers certify the lower bound. Each coefficient below \(b^{379}\) is a polynomial of \(d\)-degree at most 989. Its vanishing at all 990 values proves that \(b^{379}\) divides the original determinant. The difference divided by that factor has \(b\)-degree at most 186 and weighted degree at most 462. Interpolation uses 51,799 evaluations on this smaller grid, taking positive \(b\) values so the common factor cancels pointwise.

For integer reconstruction, bound each matrix entry on the complex unit torus by its coefficient \(\ell^1\) norm. Scale the columns by positive powers of two before applying Hadamard's inequality, then divide by the product of the scales. The smaller bound for the matrix and its transpose bounds the determinant on the torus, and Fourier extraction bounds each coefficient. Bound the proposed product by multiplying its factors' coefficient norms.

An assignment bound on the entry coefficient valuations shows that every determinant term is divisible by \(2^{121}3^{40}\). The proposed product has the same divisor. After removing this common content, the absolute value of every coefficient difference is below \(2^{2146}\), as checked by `python3 third_determinant.py --coefficient-bound`. All 36 distinct primes printed by `--crt-primes` passed. The exact batch made 34,650 local valuation checks and 2,170,805 determinant comparisons. Their 2,196-bit product exceeds \(2^{2147}\), so every coefficient of the difference is zero. The regenerated native input agrees byte for byte with the batch input and has SHA-256 digest `7e088f1fb700f01190a8e410569352c37b461bd54ae266fd9b9fa4e09be709bc`. [Verified prime counts](third_determinant_crt.csv).

The discriminant and \(b\) are units on the chart. For \(N>6\) the factor \(G\) is a unit and the division identities give zeros of \(H_{24}H_{36}\) exactly at doubled orders twelve and eighteen. Their transport rank bounds give defect one at both orders. The established low-order tables cover \(N\le6\). Thus \(\delta_3=1\) exactly at doubled orders six, twelve and eighteen, and is zero at every other doubled order, in every admissible characteristic and in characteristic zero. This completes the doubled-order-twenty-four table and settles residue three and its half-period partner at doubled orders thirty, thirty-six and forty-two.

To reproduce the short grid, build the native verifier against 64-bit FLINT. The final command below runs a whole prime. The last two arguments may instead select a zero-based shard and the total shard count.

```sh
cc -O3 third_determinant_native.c $(pkg-config --cflags --libs flint) -o /tmp/semaev-third-verify
python3 third_determinant.py --export-native > /tmp/semaev-third-matrix.txt
python3 third_determinant.py --crt-primes > /tmp/semaev-third-primes.txt
/tmp/semaev-third-verify 2305843009213693921 0 1 < /tmp/semaev-third-matrix.txt
```

To replay the entire integer certificate, run `python3 third_determinant.py --verify-crt /tmp/semaev-third-verify --jobs 4`. The driver regenerates the matrix and verifies the determinant and product degree bounds. It uses the short grid at every prime and checks the modulus product against the coefficient bound.

[Native replay](third_determinant_native.c)

### The integral kernel on the order-twenty-four target locus

The replay regenerates a nonzero integer vector in the kernel of the residual matrix modulo \(H_{24}\). It interpolates finite-field vectors from one-dimensional kernels at nonsingular points on the curve, using a common denominator and the monomials \(b^i d^j\) with \(i<16\) and \(2i+j\le46\). The images at ten primes are combined by the Chinese remainder theorem. The common scale found by simultaneous rational reconstruction is \(36232562696134089043305\), and the reconstructed coefficients have at most 144 bits. The certificate is the exact zero remainder of all 119 integer row products modulo \(H_{24}\), with a nonzero vector whose entries have \(b\)-degree below sixteen. The replay regenerates the coefficients and verifies these identities directly. [Integer third square-map kernel replay](third_square.py).

Independently, in characteristic 65537, verified row and column bounds give weighted degree at most 1,342 for every full minor with weights two on \(b\) and one on \(d\). Since \(H_{24}\) is monic of degree sixteen in \(b\) and weighted degree 32, its resultant with such a minor has degree at most 21,472 in \(d\). Each root in \(b\) has pole order at most twice that of \(d\) over infinity, and the product of the evaluations at the sixteen roots gives the resultant. The residual rank check passed at 21,473 distinct \(d\)-values with nonsingular points of \(H_{24}\), forcing every such resultant to vanish in this characteristic.

The integer certificate makes all size-107 minors zero over the characteristic-zero fraction field of \(H_{24}\). Monic division in \(b\) therefore gives zero remainders over \(\mathbb Z[b,d]\), and the rank bound specializes to every geometric order-twenty-four target in every admissible characteristic. The residue-three transport rank of one gives \(\delta_3=1\) at doubled order twelve. The half-period injection makes both \(\mathcal E_3\) and \(\mathcal E_9\) trivial. This completes the order-twelve table: writing \(n=12k+j\) with \(0\le j<12\), the six consecutive groups of two residues have defects \((2k,k+1,2k+1,2k+1,k+1,2k+2)\).

### The fourth defect has a square presentation

In base degree fourteen the preimage basis has 4,320 columns. Unit pivots eliminate 4,098 columns, and removing duplicate constraints leaves 242 rows on 222 columns. Twenty of these rows are integer polynomial combinations of two other rows. For instance, with the rows numbered from zero, \(\rho_{47}=432b^2\rho_{48}+\rho_{50}\) and \(\rho_{122}=-b^3\rho_{123}+108\rho_{124}\). The exact row identities reduce the presentation to a square matrix \(M_4\) of size 222 over the admissible Tate chart. Thus the fourth defect at every admissible Tate parameter is the nullity of \(M_4\).

The three integer determinants at \((b,d)=(1,0),(1,1),(1,2)\) have greatest common divisor \(2^{2106}3^{879}\). Every prime greater than three therefore leaves at least one nonzero evaluation. This proves that \(\det M_4\) is a nonzero polynomial over every admissible prime field and over characteristic zero, so the fourth defect vanishes on a dense open in each characteristic. [Fourth square-map replay](fourth_square.py).

On \(d=0\) the full determinant factors over the integers as
\[
 \det M_4(b,0)=2^{2106}3^{879}b^{1697}(16b-27)^{120}
             F_{12}(b)F_{24}(b)F_{36}(b)F_{48}(b).
\]
Here \(F_m\) is obtained by evaluating the generalized Weierstrass division-polynomial quotient \(\psi_m\psi_{m/6}/(\psi_{m/2}\psi_{m/3})\) at the Tate target and removing its power of \(b\). The quotient isolates the primitive level because the four indices have prime factors only two and three. The four factors have respective degrees \(4,16,36,64\). Row and column powers contribute \(b^{1374}\) to the determinant. After removing them, the constant matrix at \(b=0\) has rank 87. A constant row basis change puts 135 rows in the kernel of evaluation at zero, giving another factor \(b^{135}\). The two sides have degree at most 2,034, so their difference divided by \(b^{1509}\) has degree at most 525. Exact comparison at 526 distinct nonzero rational abscissae proves the identity over the integers. The same factorization specializes in every characteristic greater than three.

The product of the four level factors is squarefree in characteristic 65537, by the independent 2,035-point replay in that characteristic. The leading coefficients are units at 65537, so squarefreeness holds over the rationals as well. At an admissible root of a level factor in either characteristic the determinant has a simple zero. Nullity at least two makes all cofactors vanish, which forces the first derivative to vanish. The fourth defect is exactly one at those roots and zero elsewhere on the admissible line. Run `python3 fourth_square.py --integer-line` for the integer proof or `python3 fourth_square.py --tate-line` for the prime-field proof. [Fourth determinant replay](fourth_square.py).

For a bivariate reconstruction, the candidate extends the line product to
\[
  2^{2106}3^{879}b^{1577}\Delta_{\mathrm T}(b,d)^{120}
             \prod_{m\in\{12,24,36,48\}} F_m(b,d),
\]
using the same division-polynomial quotients on the whole Tate chart. The determinant has degree bounds \((2078,3026,4701)\) in \(b\), in \(d\), and for weights \((2,1)\). The candidate has corresponding degrees \((1937,660,3874)\). After dividing the difference by the common content \(2^{1422}3^{674}\), the coefficient bound is below \(2^{6152}\), so the direct reconstruction requires 101 primes near \(2^{61}\). Certifying \(b^{1577}\) would leave 525,594 determinant evaluations of size 222 per prime. Certifying the discriminant power as well would reduce the quotient degree bounds to \((261,2546,1067)\) and leave 211,434 evaluations per prime. The discriminant of \(\Delta_{\mathrm T}\) as a quadratic in \(b\) is \((8d+9)^3\), so its branches separate after \(8d+9=s^2\). This parameter supports a local valuation calculation along the singular divisor. These bounds give the size of the proposed bivariate certificate. The factorization above remains verified on \(d=0\). Run `python3 fourth_square.py --bivariate-bounds` to reproduce the estimate. [Replay estimate](fourth_square.py).

The four level factors already divide \(\det M_4(b,d)\) over the integers, each with multiplicity one. The universal Betti tables give \(\delta_4=1\) on the doubled orders six, twelve, eighteen and twenty-four. Over characteristic zero the quotient of division polynomials defining \(F_m\) has simple zeros at the primitive order-\(m\) points on the nonsingular chart. Indeed each division polynomial has a simple zero at the marked point of a finite étale torsion subgroup. The two quotients remove the orders dividing \(m/2\) and \(m/3\), with their intersection restored by \(\psi_{m/6}\).

The proposed bivariate product agrees with the exact integer determinant at the six nonsingular controls with nonzero \(d\) \((b,d)=(1,1),(1,2),(2,1),(2,2),(3,-1),(3,4)\). Both sides of each comparison are divided by the known factor \(b^{729}\). The determinant calculation also removes the row and column contents and restores them afterward. Run `python3 fourth_square.py --bivariate-controls` to repeat the six comparisons. The global boundary factors still require proof. [Bivariate control replay](fourth_square.py)

The four primitive polynomials have constant leading coefficients in \(b\), with respective \(b\)-degrees \(4,16,36,64\). Their specialization at \(d=0\) preserves these degrees. The line product is squarefree modulo 65537 and coprime to \(b(16b-27)\), so the bivariate product is squarefree over characteristic zero and coprime to both chart boundary factors. Any bivariate factor has positive \(b\)-degree and retains that degree on the line, since its leading coefficient divides a nonzero constant. Thus \(\det M_4\) vanishes on a dense open of every irreducible factor of the level product. Polynomial divisibility over the integers follows from primitivity and Gauss's lemma. If any of these factors occurred twice, its line specialization would force a repeated factor in the independently proved line determinant, contrary to the squarefree line product.

Removing these certified factors decreases the bounds in \(b\), in \(d\), and for weights \((2,1)\) by \((120,180,240)\). After also certifying \(b^{1577}\), this gives 354,114 determinant evaluations per prime. If the discriminant power is certified separately, the bound drops to 97,554. A fourth degree bound of 6,693 for weights \((3,1)\), obtained from the row and column matching, lowers these counts to 350,373 and 93,813. The factor and squarefreeness checks are reproducible with `python3 fourth_square.py --level-factors`. [Level factor replay](fourth_square.py).

The fourth determinant is divisible by \(b^{1046}\) over the integers. For each nonzero entry let \(v_{ij}\) be the least power of \(b\) in its support. A row and column assignment supplies integers \(r_i,c_j\) with \(r_i+c_j\le v_{ij}\). Multiplying row \(i\) and column \(j\) by \(b^{-r_i}\) and \(b^{-c_j}\) produces a polynomial matrix and extracts \(b^{729}\) from the determinant. The shifted matrix has maximum entry \(b\)-degree 17.

To extract more powers, regard each constant row in \(b\) as a vector of integer coefficients in \(d\). A modular elimination selects pivot rows and coefficient columns. Solve for the remaining constant rows over \(\mathbb Q\) using that square pivot matrix. When each resulting relation is applied to full polynomial rows after clearing its denominator, the calculation checks that the combined row has a positive order in \(b\). The pivot rows are unchanged, so the replacements multiply the determinant by a nonzero integer independent of \(b\). Extract the row powers and apply the same calculation to the transposed matrix. Four complete rounds certify orders 934, 1,033, 1,045 and 1,046. The independent control at \(d=2\) gives order 848 after the initial assignment, bringing that specialized total to 1,577. Run `python3 fourth_square.py --parameter-bound` for the uniform lower bound. [Parameter valuation replay](fourth_square.py).

Allowing degree-one coefficients in \(d\) raises the uniform bound to at least \(b^{1229}\). Stack the rows at \(b=0\) with their multiples by \(d\), ordered by degree of the multiplier and then by row number. For each original row retain its first dependent multiple. Exact solution and subtraction express that multiple in terms of earlier pivot multiples. Consequently, in the matrix of row replacements the leading coefficient in each affected row has diagonal entry equal to its nonzero denominator. Equal-degree off-diagonal entries can appear only in earlier columns. The leading determinant coefficient is therefore nonzero. The replacement determinant depends only on \(d\), so it contributes no power of \(b\). The first affine round extracts a further 98 row powers and 85 column powers from the matrix already stripped by \(b^{1046}\). The second round adds 17 row powers and nine column powers, so the affine calculation ends at \(b^{1255}\). The first quadratic round adds 39 row powers and 57 column powers, reaching \(b^{1351}\). The cubic calculation adds five row powers and two column powers, reaching \(b^{1358}\). The first degree-four round adds 15 row powers and ten column powers, yielding the uniform bound \(b^{1383}\). Run `python3 fourth_square.py --parameter-bound --relation-degree 4` for the higher-degree replay. [Polynomial parameter relations](fourth_square.py).

On the resulting matrix, allowing degree-five coefficients gives nineteen further exact row relations, each with a different replaced row. The modular reduced form at 65537 selects the support of each candidate. Solving on independent columns of that support and verifying all coefficients after clearing denominators gives the exact identities. The replay uses the full pivot set when the smaller solve leaves a nonzero constant coefficient. Every accepted relation therefore holds over the integers regardless of the suggested support. Each row replacement uses earlier pivot multiples, with the same triangular leading determinant, and each replacement contributes at least one power of \(b\). This raises the certified uniform lower bound to \(b^{1402}\). The degree-five step is included in `python3 fourth_square.py --parameter-bound --relation-degree 5`. [Parameter valuation replay](fourth_square.py)

After applying the nineteen row replacements, the degree-five calculation on the transposed residual matrix verifies nine further exact relations in different columns. The same triangular argument makes their simultaneous replacements valid and gives the uniform bound \(b^{1411}\). In the independent finite-field control at \(d=2\) modulo \(2^{61}-1\), the matrix after the nineteen row replacements has residual order 175, giving the same total 1,577 as the original specialization. [Parameter valuation replay](fourth_square.py)

After applying all nine column replacements, the degree-five constant-row system has full rank modulo 65537, so it has no relation in characteristic zero. The degree-six system gives two further exact relations supported on 17 and 61 pivot multiples, respectively. Their distinct row replacements raise the uniform lower bound to \(b^{1413}\). [Degree-six valuation replay](fourth_square.py)

After these two full row replacements, the degree-six column system has rank 1,541 on 1,554 shifted columns modulo 65,537. Solving and checking each of the thirteen relations over the integers gives thirteen different column replacements. Their leading weights again form a triangular matrix, so they contribute at least thirteen more powers of \(b\). The uniform lower bound is now \(b^{1426}\). [Degree-six valuation replay](fourth_square.py)

The degree-seven constant-row system on that matrix has rank 1,773 on 1,776 shifted rows modulo 65,537. The three remaining multiples have distinct original row indices. The exact solves use 36, 37 and 35 pivot multiples, respectively. Checking every constant coefficient verifies all three relations over the integers. The leading triangular row-replacement determinant gives three more powers of \(b\), so the fourth determinant is uniformly divisible by \(b^{1429}\). Run `python3 fourth_square.py --parameter-bound --relation-degree 7` to replay the extraction. [Degree-seven valuation replay](fourth_square.py)

The degree-eight row and column systems on this residual matrix have full modular rank. At degree nine the row system has rank 2,215 on 2,220 shifted rows modulo 65,537. Four exact relations, supported on 51, 55, 24 and 24 pivot multiples, replace rows 7, 28, 76 and 85 with the same triangular leading determinant. All four replacements have order one in \(b\), giving uniform divisibility by \(b^{1433}\). A fifth modular dependence was discarded after its sparse solve failed the integer coefficient check. To replay using only relations verified on their sparse supports, run `python3 fourth_square.py --parameter-bound --relation-degree 9 --sparse-relations`. [Polynomial relation replay](fourth_square.py)

The degree-nine column system after those row replacements has rank 2,205 modulo 65,537 on 2,220 shifted columns. All fifteen candidate relations pass the exact coefficient check. They replace columns 58, 62, 63, 66, 67, 74, 106, 108, 109, 110, 124, 143, 199, 217 and 218 with exact combinations of earlier pivot multiples, contributing at least one power of \(b\) each. Hence \(b^{1448}\) divides the fourth determinant uniformly. In a separate replay, selecting the support at 65,539 recovered the fifth relation in the original row system. Its exact relation uses 407 pivot multiples. The sparse verifier can share an exact solve across closely overlapping supports while checking each relation and its triangular ordering separately. [Polynomial relation replay](fourth_square.py)

At \(d=2\) modulo \(2^{61}-1\), the local row calculation gives exact determinant orders 1,577 at \(b=0\) and 120 at both nodal roots \(b=8,3/16\). At each nodal root the successive constant-row nullities are \(64,36,16,4,0\). Replacing rows by nullspace relations with an invertible diagonal minor preserves the determinant up to a unit. Dividing the resulting zero constant rows by the local parameter contributes the next order increment. The final full-rank constant matrix certifies the exact order. At characteristic 65537 the parameter-axis order is 1,577 at \(d=1\) and 1,578 at \(d=3\). The extra power at \(d=3\) is accounted for by \(F_{48}\), which has a simple zero in \(b\) there. The other three primitive factors and \(\Delta_{\mathrm T}\) are units there. These local checks are reproducible with `python3 fourth_square.py --local-controls`. [Local valuation replay](fourth_square.py).

For the generic nodal expansion, set
\[
 d=(s^2-9)/8,qquad b=(s^4+8s^3+18s^2-27+z)/256.
\]
The discriminant satisfies \(4096\Delta_{\mathrm T}=z(16s^3+z)\) exactly. Over \(\mathbb Q(s)\) the derivative at \(z=0\) is nonzero. The discriminant is irreducible as a quadratic over \(\mathbb Q(d)\), since its discriminant is the nonsquare \((8d+9)^3\). Thus a uniform lower bound on the \(z\)-order of the transformed determinant is a lower bound on its discriminant multiplicity. The other branch is obtained by replacing \(s\) by \(-s\). The nodal replay verifies this parameter identity before computing local profiles. [Nodal parameterization](fourth_square.py).

The generic nodal expansion gives the uniform factor \(\Delta_{\mathrm T}^{13}\). First remove the known row and column powers of \(b\), which are units at the generic nodal point. At \(z=0\), clear powers of two and divide rows and columns by the common polynomials in \(s\) of their entries. These factors are also units over \(\mathbb Q(s)\). The shifted-row search through degree ten gives twelve exact relations with distinct leading rows. Degree eleven adds a relation replacing row 40, with support on 642 pivot multiples. Each is verified by substitution in every column over \(\mathbb Z[s]\). The leading triangular replacement matrix shows that the relations are independent over \(\mathbb Q(s)\). Hence at least thirteen rows of the transformed nodal matrix vanish at \(z=0\), giving the claimed factor over \(\mathbb Q[b,d]\) and, by primitivity, over \(\mathbb Z[b,d]\). The specialized local order 120 at \(d=2\) bounds the uniform discriminant multiplicity from above.

The replay adds the formal diagonal \(zI\) to the constant matrix to recover the coefficient vectors of the relations using the same exact solver as at the parameter axis. This calculation only needs the rank of the constant term. Run `python3 fourth_square.py --nodal-bound 13 --nodal-degree 11` to check the thirteen relations. When applied to the actual nodal expansion, each of the thirteen replacements has a nonzero coefficient of \(z\). This gives the constant matrix for a second extraction after division by \(z\). [Generic nodal bound replay](fourth_square.py)

The proved factors \(b^{1448}\), \(\Delta_{\mathrm T}^{13}\), and \(F_{12}F_{24}F_{36}F_{48}\) already give a direct interpolation bound for checking the entire proposed factorization. After removing them, the difference has bounds \(484,2794,1513,1911\) for the degrees in \(b,d\) and weights \((2,1),(3,1)\). At successive distinct \(d\)-values, count one fewer unit of each \(d\)-weighted degree after the previous specialized polynomial has vanished identically. This works because each identically vanishing slice contributes a linear factor in \(d\). On slice \(j\), the number of required distinct \(b\)-values is therefore
\[
\max\!\left(0,1+\min\!\left(484,\left\lfloor\frac{1513-j}{2}\right\rfloor,
                                 \left\lfloor\frac{1911-j}{3}\right\rfloor\right)\right).
\]
For primes near \(2^{61}\), the samples can avoid zeros of the removed factors on every slice. The grid takes 495,809 determinant evaluations per prime. The existing integer coefficient bound applies to the product after multiplying the difference by the removed factors. Thus the same 101 primes suffice for an integer identity. [Bivariate replay estimate](fourth_square.py)

The first modular slice replays prove equality of the entire determinant polynomial in \(b\) at \(d=1,2,3,4,5\) over \(\mathbb F_{65537}\). Each slice passed 485 determinant evaluations away from the zeros of the common factors. After factoring out \(b^{1448}\Delta_{\mathrm T}^{13}F_{12}F_{24}F_{36}F_{48}\), the quotient has degree at most \(484\) in \(b\), so these evaluations prove equality for every \(b\) on the slice. Consequently the normalized difference is divisible by \(\prod_{i=1}^5(d-i)\) in the prime field. Run `python3 fourth_square.py --modular-slices 1 2 3 4 5` to repeat the exact checks. [Modular slice replay](fourth_square.py)

The native FLINT evaluator passed three more complete slices \(d=6,7,8\) over \(\mathbb F_{65537}\) and the complete slices \(d=2,3,4\) over \(\mathbb F_{2^{61}-1}\). The Python and native paths each checked the same 485 evaluations at \(d=2\) over the 61-bit field. On the same executor, the matched runs took 40.0 and 11.3 seconds, respectively, with the polynomial matrix already loaded. The native program evaluates the specialized matrix in \(b\) and compares its determinant at the points selected by the Python replay. Build it with `cc -O3 fourth_slice_native.c $(pkg-config --cflags --libs flint) -o /tmp/fourth-slice` and pass `--native-slices /tmp/fourth-slice` to the modular slice command. [Native evaluator](fourth_slice_native.c) · [Modular slice replay](fourth_square.py)

Local valuations can further shorten the interpolation on a slice. Choose \(d\) for which the two discriminant roots are distinct and rational in the coefficient field, and for which they and \(b=0\) are disjoint from the level factors. Orders at least \(1577,120,120\) at these three points then give another \(129+2\cdot107=343\) linear factors of the specialized normalized difference, counted with multiplicity. The number of determinant evaluations falls by 343 per slice, down to zero where these local factors already exceed the degree bound. Certifying these orders across the grid would give 93,813 determinant evaluations per prime, plus the valuation checks themselves. The existing local calculation certifies the three orders at \(d=2\) over \(\mathbb F_{2^{61}-1}\), where the shortened replay passed 142 evaluations. That run took 44.0 seconds including the three local valuation checks. The replay option `--slice-boundaries` checks these local conditions before shortening the grid. [Local orders and shortened slice replay](fourth_square.py)

The native replay now also handles the local Taylor shifts, computes the constant-layer kernel, and checks the simultaneous replacement minor before dividing rows by the local parameter. It first tries four Taylor coefficients at a nonzero boundary root. After each division it retains only the precision shared by all rows. If the retained terms give an insufficient lower bound, the same check uses the complete specialized polynomials. The shortened replay passed over \(\mathbb F_{2^{61}-1}\) at \(d=2\) and over \(\mathbb F_{65537}\) at \(d=1,2,5,9,11,14,17,18,19,20\), using 142 determinant evaluations per slice. A matched 61-bit run took 8.21 seconds with native local checks and 13.60 seconds with the full native evaluation grid. To repeat the 61-bit check, run `python3 fourth_square.py --modular-slices 2 --slice-prime 2305843009213693951 --slice-boundaries --native-slices /tmp/fourth-slice`. [Native local replay](fourth_slice_native.c)

The revised native checker copies the coefficients directly at \(b=0\), then divides out any visible column powers before computing the next constant-layer kernel. At a nonzero boundary root, the preliminary four-term Taylor series is computed by Horner's rule modulo \(z^4\). Both changes preserve the exact local lower bounds. At \(d=2\), the Taylor-prefix version and its column-extraction variant both passed over \(\mathbb F_{65537}\) and \(\mathbb F_{2^{61}-1}\). In one matched 61-bit run the column extraction shortened the elapsed time from 9.70 to 7.63 seconds. [Native local replay](fourth_slice_native.c)

The full modular grid uses 1,514 distinct split slices. To generate them, take one representative \(s\) of each nonzero sign pair and set \(d=(s^2-9)/8\). The discriminant roots are \((s^4+18s^2-27\pm8s^3)/256\). Skip a slice if a discriminant root is zero or if a level factor vanishes at a boundary root. The resulting grid uses 4,542 local order checks and 93,813 determinant evaluations. The replay stores the coefficients in \(b\) as modular polynomials in \(d\) once for a multi-slice run, so each new slice only evaluates those univariate polynomials.

Run `python3 fourth_square.py --modular-grid --slice-prime 65537 --native-slices /tmp/fourth-slice` for the full grid over \(\mathbb F_{65537}\). The option `--grid-window START COUNT` checks a contiguous window of zero-based grid indices using their original interpolation counts. The induction on the number of linear factors in \(d\) applies once all the windows have passed. [Modular grid replay](fourth_square.py)

The replay verified the window \([0,8)\) over \(\mathbb F_{65537}\), with all three local orders and 142 determinant evaluations at each position. It also re-evaluated the coefficient packing against the original polynomial matrix at three distinct \((b,d)\) points and matched every entry. [Window and specialization replay](fourth_square.py)

The larger window \([0,64)\) also passed over \(\mathbb F_{65537}\). Its 192 local order checks and 9,088 determinant evaluations certify the first sixty-four complete slices. The later indexed window continues from position 64. [Modular grid replay](fourth_square.py)

The later window verified positions 64 through 113 over \(\mathbb F_{65537}\), extending the complete prefix to 114 slices. The checkpointed continuation starts its second worker at index 114 and uses the same database as the prefix replay. [Checkpointed grid replay](fourth_square.py)

The same shortened schedule verified its first sixteen positions over \(\mathbb F_{2^{61}-1}\), including slices with large field representatives for \(d\). Over \(\mathbb F_{65537}\), a matched specialization benchmark on eight slices took 18.182 CPU seconds with repeated direct preparation. Preparing the modular coefficients once took 2.854 CPU seconds and evaluating all eight packed slices took 2.135 CPU seconds. Every specialized coefficient agreed. [Window and specialization replay](fourth_square.py)

Use `--grid-checkpoint grid.sqlite` to carry completed slices across runs. The checker commits each slice after the exact boundary and determinant checks pass. A fingerprint ties saved records to the prime, shifted matrix, determinant candidate, and grid bounds. Resuming the same grid skips matching completed positions. In the restart control, windows \([0,2)\) and \([1,3)\) shared the middle slice, and a third run reused all three records without calling the determinant evaluator. [Checkpointed grid replay](fourth_square.py)

At position \(j=828\), the \((2,1)\)-weight bound gives \(\lfloor(1513-j)/2\rfloor=342\) as an upper bound for the degree in \(b\) of the specialized quotient after removing the earlier factors in \(d\). The three local orders then supply \(343\) linear factors counted with multiplicity. Thus all 686 positions in \([828,1514)\) need only the local order checks. A worker can certify those orders independently, and the full interpolation proof uses them after the earlier positions pass. Run `python3 fourth_square.py --grid-status grid.sqlite` to read the verified and pending index ranges and count the determinant evaluations in a checkpoint. [Grid coverage and local-only replay](fourth_square.py)

The checkpoint over \(\mathbb F_{65537}\) contains the complete prefix \([0,188)\) and a separate window of local orders \([828,974)\). These 334 positions used 1,002 local order checks and 26,696 determinant evaluations. The prefix alone proves that the normalized determinant difference has the linear factor in \(d\) from every position in that prefix, with the local-only window available for later steps of the same interpolation. [Checkpointed grid replay](fourth_square.py)

The first four square maps exhibit the same pattern in exact local controls over \(\mathbb F_{65537}\). The calculation uses both roots of the discriminant at \(d=2,5\), corresponding to \(s=5,7\) on \(8d+9=s^2\). For the \(n\)-th square presentation, the successive nullities are \(4n^2,4(n-1)^2,\ldots,4,0\). Equivalently, the number of local Smith exponents at least \(j\) is \(4(n-j+1)^2\) in these controls. Summing them gives the local determinant orders \(4,20,56,120\). This records the individual rank drops behind the first four discriminant powers at the tested points. Run `python3 fourth_square.py --nodal-profiles` to reproduce the comparison. [Nodal profile replay](fourth_square.py).

### Translation invariance and doubled order two

For any \(T\in E[2]\), simultaneous translation of the three summands by \(T\) sends sum \(R\) to sum \(R+T\). Translation by \(T\) commutes with negation and induces a projective automorphism of the abscissa line. It also identifies the section planes by a linear isomorphism of the complete linear systems. Consequently the two norm surfaces are identified by a product of projective automorphisms, preserving the twists, row modules and Betti ranks. In particular fixing \([2]R\) fixes the Betti ranks among its lifts. If \(N\) is odd, a lift of order \(N\) can be used by taking \(T=[N]R\).

For \(N=2\), every target has order four. Use the normalized family in the base-degree-four endpoint calculation. In base degree five the slope-one square map has size 18. The same symbolic checker constructs six integral polynomial kernel vectors in degree four and gives two minors of their coordinate multiples. After removing the common factor \(2\cdot6^{10}s^{19}(4s-1)\), they are
\[
s^2+24s+16,\qquad (s+4)(3s+4).
\]
Their resultant is \(2^{13}\). Since \(p>3\) and the nonsingular parameters have \(s(4s-1)\ne0\), at least one size-18 minor is nonzero. This proves \(\delta_1=0\) for every admissible target of doubled order two. With \(\delta_0=0\), the paired residue bound proves absence of simultaneous terms in every base degree. [Integral minors](endpoint.py).

### The transport determinant

The product has determinant one for every admissible target and residue. Reversing a component changes \((B,U)\) to \((-B,U+B)\), interchanges its two point lines, and reverses its two ends. The even hyperplane twist and the invariant abscissa gauge therefore give \(m_1(B)=1/m_0(-B)\). With \(\alpha=[2]R\), let \(F_0\) be the norm of \(m_0\) under \(E\to\bar E=E/\langle\alpha\rangle\). The determinant is \((-1)^N F_0(\bar B)/F_0(-\bar B)\).

Write \(C=[4j+2]R\). As a function of \(B\), the divisor of \(m_0\) is
\[
(-C)-[2]^*(-C)-(10j+2)(R)+(4j+1)(\alpha)
 +(10j+6)(-R)-(4j+2)(-\alpha).
\]
Indeed the degree-one zero \(Q_0(B)=-[4j+1]R-[2]B\) meets the two evaluation graphs at \(B=-C\) and \([2]B=-C\), respectively. The frame divisors along the two graphs are \((10j+2)(R)-(4j+1)(\alpha)\) at the exit and \((10j+6)(-R)-(4j+2)(-\alpha)\) at entry. In a rational family of the principal functions \(g_0\), vertical divisor terms have the same order on both graphs and cancel in the ratio.

Push the divisor to \(\bar E\). The terms at \(-C,\alpha,-\alpha\) cancel since they lie in the orbit of \(O\). The terms at \(R,-R\) contribute \(4(\bar R)\). If \(N\) is odd, the four points over \(-C\) map one-to-one onto \(\bar E[2]\); their coefficients in the resulting divisor, including the contribution of \(\bar R\), are all odd. If \(N\) is even, these points map two-to-one onto \(\bar R\) and its translate by the unique nonzero image of \(E[2]\). Indeed \(R-[j+1]\alpha\) lies over \(-C\). The resulting coefficients are then even. In either case the divisor is supported on inversion-fixed points, so \(F_0(\bar B)/F_0(-\bar B)\) is a constant. The local inversion sign at any point of its divisor is minus one in the odd case and plus one in the even case. This cancels \((-1)^N\). The norm uses the free constant translation subgroup, so the same argument applies when the characteristic divides \(N\).

### Residue zero and the first small orders

For \(j=0\), let \(\ell_R(B)\) and \(\ell_{-R}(B)\) be the tangent functions at \(R\) and \(-R\), normalized to have leading coefficient one on the ordinate. The divisor computed above for \(m_0\) is the divisor of \(\ell_{-R}(B)/(\ell_R(B)y(B+R))\). The constant factor is \(s_R\). Indeed when \(B\) tends to \(O\), both evaluation graphs converge to \(U=R\) with a nonzero section in the chosen gauges, so \(m_0\) tends to one. The ratio of tangents tends to one and \(y(B+R)\) tends to \(s_R\). Since \(m_1(B)=1/m_0(-B)\), the residue-zero transport is
\[
M(B)=\frac{\ell_{-R}(B)}{\ell_R(B)}\,G(B-\alpha)
\begin{pmatrix}-1&-1/s_R\\ s_R&0\end{pmatrix}G(B)^{-1},
\qquad G(B)=\operatorname{diag}(y(B+R),1).
\]
The tangent ratio has constant norm under translation, since its zeros and poles at \(\pm R,\pm\alpha\) pair under that translation. Its norm is \((-1)^N\). For odd \(N\), compute at a quotient 2-torsion point different from \(\bar R\) and \(O\). The orbit pairs under negation except for its unique lifted 2-torsion point, where the ratio is minus one. For even \(N\), choose the quotient 2-torsion point outside the image of \(E[2]\) other than \(\bar R\). The orbit consists entirely of negation pairs, so the norm is one. The displayed constant matrix has order three. Its negative has order six with neither eigenvalue one in any nonidentity power. Thus \(r_0=2\) if \(6\mid N\), and otherwise \(r_0=0\).

By duality this determines residue \(N-1\) as well. If \(6\mid N\), the initial defect at zero is zero and the two negative splitting degrees have sum at least minus two jointly with the dual residue. Hence \(\mathcal E_0\simeq\mathcal O(-1)^2\) and \(\mathcal E_{N-1}\simeq\mathcal O^2\). Their defect formulas are \(\delta_{kN}=2k\) and \(\delta_{N-1+kN}=2(k+1)\). For \(N=4\), the zero rank in residues zero and three extends to both other residues by the half-period symmetry. This proves universal vanishing at doubled order four.

For \(N=3\), only the self-paired residue one remains. Translate the target by 2-torsion when needed, so it has order three. Its tangent is a flex. For a nonhorizontal tangent, scale its slope to one and center the target at \((0,s)\). The flex condition gives \(y^2=x^3+x^2+2sx+s^2\), with discriminant \(s^3(4-27s)\). Its shifted norm coefficients are those of the order-four family above with the term \(-sw^2\) deleted from the second quadric. The symbolic checker gives two minors of size 18 whose common factor is a unit times \(s^{26}(27s-4)\) and whose remaining factors are \(3s+4\) and \(s+4\). Their resultant is eight. For a horizontal flex the curve is \(y^2=x^3+s^2\), and scaling over the algebraic closure puts \(s=1\). The corresponding integral minor is \(2^{14}3^6\). Thus \(\delta_1=0\) in both flex families for every \(p>3\), and the paired-residue bound gives zero generic rank in the remaining class. [Symbolic minors](endpoint.py).

### Scalar recurrence for the other residues

Write \(C=[4j+2]R\). For general \(j\), the change of basis by \(G(B)\operatorname{diag}(1/s_R,1)\) writes the local transport as a nonzero scalar times
\[
\begin{pmatrix}-1&-q_j(B)\\1&0\end{pmatrix},\qquad
q_j(B)=\frac{F_C(2B)/F_\alpha(2B)}{F_C(B)/F_\alpha(B)},
\quad F_T(B)=x(B)-x(T)\ (T\ne O),\quad F_O(B)=1.
\]
To see this, the off-diagonal coefficient after extracting the scalar is \(-q_j(B)=s_R^2m_1(B)/(m_0(B)y(B+R)y(B-R))\). Its ratio to the residue-zero coefficient has the same divisor as the displayed quotient by the formula for \(\operatorname{div}m_0\) and inversion. If \(C\ne O\), both ratios tend to one at \(B=O\). If \(C=O\), the two zeros in the evaluation ratios at \(B\) near \(O\) are \(R-[2]B\) and \(R+B\). The limiting ratios are \(1/2\) and \(2\), respectively, so \(q_j\) tends to four, as does the displayed quotient. This supplies the normalized scalar recurrence without computing individual principal functions. The remaining arithmetic problem is the trace and identity criterion for its ordered product in the other residues.

### The trace is constant along the conductor

For every target and residue the physical monodromy trace is constant as the conductor point varies. The scalar factor removed in passing to the scalar recurrence is the orbit product of \(m_0(B)y(B+R)/s_R\). This product has zero divisor: the norm of the divisor of \(m_0\) is \(4(\bar R)-\pi_*[2]^*(-C)\) for \(\pi:E\to\bar E\), whereas the norm of the divisor of \(y(B+R)\) is \(\pi_*[2]^*(-C)-4(\bar R)\). For the latter identity use \([2]^{-1}(-C)=-R-j\alpha+E[2]\). Hence the scalar factor is a nonzero constant, and we can check regularity for the trace of the normalized product. The trace is invariant under cyclic relabelling and under reversing orientation. Reversal conjugates the actual transport to its inverse, which has the same trace because the determinant is one. Thus at an inversion-fixed point of \(\bar E\) the local expansion of the trace is even in an anti-invariant parameter \(z\).

Write \(q_i=q_j(B-i\alpha)\). The normalized trace is \((-1)^N\) times the matching polynomial of the cycle with edge weights \(-q_i\), evaluated at unit monomer weight. This follows directly by expanding the two-by-two matrices: selecting a \(-q_i\) transition forces the consecutive lower-left transition, so no two adjacent edges are selected. All possible poles lie over \(2B\in\langle\alpha\rangle\). If \(C=\pm\alpha\), all weights are one and there is nothing to show. Otherwise consider the four branch values.

If \(N=2h\) is even, at the image of \(O\) the weights at \(i=\pm1\) vanish, \(q_0=1+O(z^2)\), and the total pole order in any monomial is at most two. The only poles come from \(B-i\alpha=\pm C\), with a possible double pole when \(C\) is 2-torsion. In terms choosing neither neighbor of zero, summing over the choice of edge zero gives the factor \(1-q_0\) and cancels possible poles. Terms choosing a neighbor have at worst a simple pole, excluded by evenness. At the other image of original 2-torsion, every weight is regular since \([2](B-i\alpha)\) is an even multiple of \(\alpha\) and \(B-i\alpha\) is outside the subgroup. The two remaining branch values have representatives \(B=R+T\) for \(T\in E[2]\). At such a representative the only poles are the two adjacent pairs \((0,1)\) and \((h,h+1)\), each simple. Reduce \(j\) modulo \(h\). The case \(C\ne\pm\alpha\) then has \(1\le j\le h-2\), and the zero weights at the indices congruent to \(j+1,-j\) modulo \(h\) separate the two pole pairs on both arcs. For the double-pole coefficient, delete the zero weights and reflect the connected path containing one pole pair by \(i\mapsto1-i\). Its two contributions are opposite because the regular weights agree under reflection and the simple-pole residues change sign. Hence the double pole cancels. Evenness excludes a simple pole.

If \(N=2h+1\) is odd, at a nonzero 2-torsion representative there is just one adjacent pole pair \((h,h+1)\), so at worst a simple pole. At the origin branch the same pair is present. When \(C=O\) it is the only pair and the same argument applies. Otherwise also allow the simple poles at \(i=\pm d\), where \(x(C)=x([d]\alpha)\) with \(2\le d\le h\), accounting for double poles if they coincide with the adjacent pair. The edges \(\pm1\) have zero weights and \(q_0=1+O(z^2)\). Terms choosing neither neighbor of zero carry a factor \(1-q_0\), so they have at worst a simple pole. Terms choosing a neighbor have no double pole when \(d=2\) since those weights have order at least two there, or when \(d=h-1,h\) since no matching can select three pole factors. In the remaining range a potential double pole must choose both \(\pm d\), one pole of the adjacent pair, and one of the zero weights \(\pm1\). The two selected edges \(\pm d\) cut the remaining matching into two intervals. The interval containing the adjacent pair is reflection invariant and disjoint from the interval containing \(\pm1\). The two choices in that interval cancel in the coefficient of the double pole, by opposite residues and equal reflected regular weights. All simple poles are excluded by evenness.

This exhausts the poles on the proper pencil base and gives the claimed constancy. The value of this constant as the curve and target vary still requires an arithmetic calculation. [Exact Laurent matching checks](branch_trace.py).

### Exact scalar normalization and the unit Tate cusp

Work first over a characteristic-zero Tate field, where \(\alpha\) is represented by a primitive \(N\)-th root \(a\) and a half \(R\) is represented by a unit \(r\) with \(r^2=a\). Write \(d=2j+1\) and let \(r_j(B)=m_{0,j}(B)/m_{0,0}(B)\). The divisor formulas give
\[
\operatorname{div}(r_j)=(-C)-(-\alpha)-[2]^*((-C)-(-\alpha))
 +10j\big((-R)-(R)\big)+4j\big((\alpha)-(-\alpha)\big).
\]
For a multiplicative representative \(w\) of \(B\), put \(\theta(w)=(1-w)\prod_{k\ge1}(1-q^kw)(1-q^k/w)\). The quotient with the required divisor and value at \(O\) is
\[
r_j(B)=a^{-j}\frac{\theta(wa^d)}{\theta(wa)}
\frac{\theta(w^2a)}{\theta(w^2a^d)}
\left(\frac{\theta(wr)}{\theta(w/r)}\right)^{10j}
\left(\frac{\theta(w/a)}{\theta(wa)}\right)^{4j}.
\]
The multipliers under \(w\mapsto qw\) cancel using \(\theta(qw)=-w^{-1}\theta(w)\). The transformation \(\theta(w^{-1})=-w^{-1}\theta(w)\) gives value one at \(w=1\) if \(C\ne O\). If \(C=O\), the factor \(\theta(w)/\theta(w^2)\) has limit one half and the remaining factors give one. These are exactly the local values of \(r_j\).

Each theta ratio has norm one over the \(a\)-orbit. Its arguments at all the orbit points agree in the numerator and denominator after reindexing. For the squared arguments use \(d-1=2j\) and shift the index by \(j\), which works even when \(N\) is even. The factor \(a^{-j}\) also has norm one. It follows that the scalar orbit product is exactly the residue-zero product \((-1)^N\). The normalized product therefore has determinant one and the physical trace is \((-1)^N\) times its trace. This is a rational identity on the integral characteristic-zero level curve for \(R\): the formal Tate family at a unit cusp has nonconstant elliptic invariant, so it maps its fraction field injectively. If \(N\) is odd, unit cusps with \(r\) of order \(N\) and \(2N\) cover both possible orders of the half. The lifting argument below extends the identity to all admissible characteristics greater than three.

To evaluate the trace at this cusp, choose \(B\) of valuation strictly between zero and one fourth. All abscissae in the \(B\) and \([2]B\) orbits tend to zero in Tate coordinates, while the nonzero unit torsion abscissae have nonzero finite limits. Hence every \(q_i\) tends to one. The constant normalized step then has primitive cubic eigenvalues. Multiplying the trace of its \(N\)-th power by \((-1)^N\) gives \(\zeta_6^N+\zeta_6^{-N}\). In particular, in characteristic zero, when \(6\nmid N\) the trace differs from two on a dense open of the order-\(N\) parameter curve. At most finitely many geometric parameters at that level can have a defect.

### An exact all-cusp certificate at a fixed level

The branch theorem makes the trace a rational function of the target parameter alone. It is regular on the open modular curve: at every smooth geometric parameter one may evaluate it on the open set of regular conductor points and compute the trace using evaluation maps of line bundles. Translation of all summands by a 2-torsion point leaves the difference coordinate unchanged and conjugates transport, so this function descends to the curve with level point \(\alpha\). In characteristic zero, it remains to check the cusps of the proper integral modular curve \(X_1(N)\).

Every cusp can be tested with the Tate parameter \(q=t^{3N}\) and level point represented by \(a=\zeta_N^k t^{3m}\) with \(0\le m,k<N\) and \(\gcd(m,k,N)=1\). For each \(m\), a Galois conjugation and a change \(t\mapsto\zeta_{3N}^{\ell}t\) act on \(k\) by \(k\mapsto uk+m\ell\) for \(u\) a unit modulo \(N\). Let \(g=\gcd(m,N)\). When \(g=1\), a change of uniformizer gives \(k=0\). Otherwise \(\gcd(k,g)=1\), so a Galois conjugation gives \(uk=1\bmod g\), and a uniformizer change gives \(k=1\bmod N\). These operations preserve the valuation of the trace. The uniformizer change also changes the representative for \(B\), which is allowed by constancy along the conductor. Hence each winding needs only one unit exponent. More precisely, let \(e\) contain the full powers in \(N\) of the primes dividing \(g\), and choose \(k=N/e\) modulo \(N\). This \(k\) is a unit modulo \(g\), so it is reachable by the same conjugation and uniformizer change. The resulting unit has order \(e\) and the exact calculation uses \(\mathbb Q(\zeta_e)\), which can be smaller than \(\mathbb Q(\zeta_N)\). Negating the level point reverses the cycle and preserves the trace, so it suffices to keep windings at most \(N/2\). At even levels the weights also coincide for \(j,j+h,h-1-j\), allowing one residue per such class. Choose \(B\) represented by \(t\). At vertex \(i\) its representative is \(w_i=t/a^i\), and the doubled representative is \(w_i^2\). Compute the recurrence weights from the exact Tate abscissa series
\[
x(w)=\sum_{\ell\in\mathbb Z}\frac{q^\ell w}{(1-q^\ell w)^2}-2\sum_{\ell\ge1}\frac{\ell q^\ell}{1-q^\ell}.
\]
The common second sum drops from all differences. In the first sum use \(z/(1-z)^2=\sum_{k\ge1}kz^k\) on positive-valuation arguments and invert negative-valuation arguments first. At a unit argument the \(\ell=0\) contribution is the exact constant \(w/(1-w)^2\). None of the unit torsion terms used here has \(w=1\), since the origin case in \(F_C\) is handled separately. In a cyclotomic field of unit order \(e\), the checker multiplies every abscissa series by \(e^2\). For a nontrivial \(e\)-th root \(u\), the identity \((1-u)(-\sum_{k=1}^{e-1} k u^k)=e\) makes the rescaled constant coefficient integral. All higher coefficients are already integral. Each transport ratio has the same number of abscissa differences above and below, so the common factor cancels. The truncated recurrence therefore uses integer polynomials reduced by the monic cyclotomic polynomial.

For a Tate representative of exponent \(e\) with \(0<e<3N\), the leading abscissa exponent is \(\min(e,3N-e)\) after removal of the common constant, unless the two terms at equal distance cancel. For \(w_i,w_i^2\), the distance is nonzero modulo three and hence not tied with the distances of either torsion abscissa. The only possible equal-distance cancellation in a torsion abscissa is at distance \(3N/2\), where the other argument has strictly smaller distance. Thus each needed difference has leading exponent the smaller of its two distances. This determines the numerator and denominator orders of every \(q_i\) algebraically.

Clear the smaller of those two orders in each matrix. If the resulting product has determinant order \(d\), only terms through order \(\lfloor d/2\rfloor\) in its trace can affect whether its squared trace divided by determinant has a pole. The checker computes those coefficients over \(\mathbb Q(\zeta_N)\), including the unit terms in the Tate expansion. Its cusp certificates verify order \(d/2\) and the leading squared-trace ratio. Since the physical determinant is one, this proves regularity of the physical trace at every cusp of each checked level. The trace then has the single value determined at the unit cusp, namely \(\zeta_6^N+\zeta_6^{-N}\). In particular for checked levels with \(6\nmid N\), there are no defects at any target in characteristic zero.

The characteristic-zero conclusion specializes to every admissible target in characteristic greater than three. For level prime to the characteristic, use a smooth lift and the finite étale torsion subgroup for the level point and its half. If the level is divisible by the characteristic, the existence of the required geometric torsion point implies ordinarity. The canonical Serre--Tate lift over Witt vectors has split connected and étale parts of its ordinary \(p\)-divisible group, and lifts the étale primary point along with the prime-to-characteristic part. At a regular conductor point of the special fiber all transport evaluations lift as units, so their traces specialize. This applies to the trace value and hence the no-fixed-vector conclusion whenever \(6\nmid N\). [Exact Tate cusp verifier](tate_trace.py).

The certificate was checked at every level from two through thirty. Residues with \(C=\pm\alpha\) have the constant recurrence \(q_i=1\), and the duality \(j\leftrightarrow N-1-j\) covers residues outside the tested half. The table records the original check counts before the uniformizer reduction.

| Doubled order | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Checks | 0 | 5 | 0 | 18 | 15 | 39 | 40 | 84 | 81 | 105 |

| Doubled order | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Checks | 160 | 150 | 195 | 315 | 288 | 264 | 441 | 333 | 576 |

| Doubled order | 21 | 22 | 23 | 24 | 25 | 26 | 27 | 28 | 29 | 30 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Checks | 650 | 567 | 495 | 1000 | 780 | 825 | 1053 | 1248 | 798 | 1755 |

The reduced replays certify every doubled order from thirty-one through forty-one. The reductions leave 152 cusp and residue pairs at order thirty-six, 180 at order thirty-eight, 380 at order thirty-nine, 189 at order forty and 420 at order forty-one. The trace is two at order thirty-six and differs from two at each other order in this range, where it excludes slope-one defects in every admissible characteristic.

Doubled orders forty-three through forty-seven passed 462, 230, 506, 264 and 552 cusp and residue checks, respectively. Their traces differ from two in every admissible characteristic, so these orders have no slope-one defects.

At doubled order forty-nine, 22 windings passed all 528 cusp and residue checks. The three windings \(7,14,21\) passed 63 further checks in residues four through twenty-four. The general formulas for residues one through three give the nine remaining cases at those windings. Thus the squared normalized trace is one in every residue. By the trace and lifting argument, the slope-one defects vanish at every admissible doubled-order-forty-nine target. Run `python3 tate_trace.py 49 --shards 4 --shard I` for each shard \(I=0,1,2,3\) to replay all 600 cases directly. [Order-forty-nine trace replay](tate_trace.py)

At doubled order fifty, all four winding shards passed, with 84, 84, 72 and 72 cusp and residue checks. The squared normalized trace is one in every residue, so every admissible target of doubled order fifty has zero slope-one defect. Replay with `python3 tate_trace.py 50 --shards 4 --shard I` for the four shard indices. [Order-fifty trace replay](tate_trace.py)

At doubled order fifty-one, the four winding shards passed 175, 175, 150 and 150 checks. The squared trace ratio is four, and the unit-cusp sign gives physical trace \(-2\). Its fixed space is zero in every admissible characteristic. The slope-one defects therefore vanish for every doubled-order-fifty-one target. Replay with `python3 tate_trace.py 51 --shards 4 --shard I` for the four shard indices. [Order-fifty-one trace replay](tate_trace.py)

At doubled orders fifty-two and fifty-three the exact cusp replay passed all 324 and 702 checks, respectively. The squared normalized trace is one, excluding slope-one defects on every admissible target at both orders. Replay either level with `python3 tate_trace.py LEVEL --shards 4 --shard I` and the four shard indices. [Trace replay](tate_trace.py)





To replay with SymPy and Python-FLINT installed, run `python3 tate_trace.py` from this directory. At a multiple of six, trace two guarantees a fixed vector in each generic conductor fiber. Identity versus nontrivial unipotent transport and the residue-bundle splitting require additional data.

### A determinant function for every residue

For any residue \(j\), the first-order equation \(W(P-\alpha)=q_j(P)W(P)\) has a nonzero elliptic solution. On a Tate curve an explicit representative for it is
\[
 W_j(w)=\prod_{k=1}^{2j}\frac{\theta(wa^{k+1})}{\theta(wa^{-k})}
 \prod_{\ell=0}^{j-1}\frac{\theta(w^2a^{-2\ell-1})}{\theta(w^2a^{2\ell+3})},
\]
where \(a\) represents \(\alpha\). The theta multipliers under \(w\mapsto qw\) are \(a^{-4j(j+1)}\) and \(a^{4j(j+1)}\) for the two products. Under \(w\mapsto w/a\) both products telescope. The first contributes the inverse of the ratio of theta abscissa differences with centers \(C,\alpha\) at \(w\). The second contributes that ratio at \(w^2\), and the center-dependent constants cancel. This gives exactly \(q_j(P)\). If \(C=O\), the same identity specializes using the normalizing convention \(F_O=1\).

The divisor of this product can also be used away from the Tate family. Its first sum consists of the zeros \(-(k+1)\alpha\) and poles \(k\alpha\), and its second sum consists of the doubling pullbacks of the zeros \((2\ell+1)\alpha\) and poles \(-(2\ell+3)\alpha\). The sums have opposite divisor-sum classes and total degree zero. Thus the combined divisor is principal. Normalizing its function at a point away from the support defines it rationally over the level curve. The identity of its shift ratio with \(q_j\) holds on the level curve by the Tate calculation, then specializes by the same lifting argument. The normalization point can be chosen away from the moving support on both fibers, since the curve is smooth. In particular the claim also holds when some listed points coincide and their divisor multiplicities combine.

If two meromorphic solutions with constant multipliers whose product is one have determinant function \(W\), then \(W/W_j\) is invariant under translation by \(\alpha\). For a nontorsion translating point this ratio is constant, and for a torsion point it descends to the conductor elliptic quotient. This separates the divisor contribution from the remaining coefficient when testing independence of the solutions.

### Residue one at arbitrary order

Assume \(N>4\) and normalize the elliptic equation to \(y^2=x^3+ax^2+bx+1\) with \(\alpha=(0,1)\), possible over an algebraic closure since \(\alpha\) is not two-torsion. For finite points \(P,Q\), use \(\ell_Q(P)=(y(P)+y(Q))/(x(P)-x(Q))\) and let \(m(P)\) denote the tangent slope at \(P\). Define two functions by subtracting the value at \(-[2]\alpha\) from each of the following expressions:
\[
U_0(P)=-\ell_{[2]\alpha}(P),\qquad
V_0(P)=\ell_{-\alpha}([2]P)+m(P)-\ell_\alpha(P)-\ell_{[2]\alpha}(P).
\]
At a removable singularity interpret a line quotient by its regular value. The constants at \(-[2]\alpha\), with \(D=4a-b^2\) and \(h=4ab-b^3-8=8y([2]\alpha)\), are
\[
U_0(-[2]\alpha)=\frac{16a^2-16ab^2+3b^4+16b}{4h},\qquad
V_0(-[2]\alpha)=\frac{D^2}{4h}.
\]
They are defined at every admissible order above four. Let \(U,V\) be the resulting functions. For either primitive cubic root \(\zeta\), set \(f_\zeta=U+\zeta V\). The residue-one recurrence with \(C=[3]\alpha\) satisfies the identity
\[
\zeta f_\zeta(P-\alpha)+f_\zeta(P)+\zeta^{-1}q_1(P)f_\zeta(P+\alpha)=0.
\]
For an exact verification, substitute the chord and tangent addition formulas, use \(y^2=x^3+ax^2+bx+1\), and reduce \(\zeta^2=-1-\zeta\). Writing \(U_\pm(P)=U(P\pm\alpha)\) and likewise for \(V\), the two numerators to check are those of \(U-V_-+q_1(V_+-U_+)\) and \(V+U_--V_--q_1U_+\). Both vanish as polynomials over the integers. The rational formulas specialize for every admissible \(N>4\): the point constants use only powers of two, \(x([2]\alpha)\ne0\), and \(y([2]\alpha)\ne0\) as denominators. The remaining denominators are nonzero functions because translation and doubling are dominant. [Exact function-field identity](residue_one.py).

The corresponding recurrence columns are \((f_\zeta(P),\zeta^{-1}f_\zeta(P+\alpha))^{\mathsf T}\) and the same column with \(\zeta^2\). Their determinant divided by \(\zeta-\zeta^2\) is \((U-V)U_++VV_+\). Its limit at the elliptic origin is
\[
-\frac{x([2]\alpha)^4 y([3]\alpha)}{4 y([2]\alpha)^2}.
\]
The same polynomial verification computes this limit by the leading abscissa coefficients. The leading denominator is \(-64D^2h^2\), so the formula specializes at every admissible \(N>4\). The two columns are therefore generically independent unless \(N=6\). Iterating around the orbit gives eigenvalues \(\zeta^N,\zeta^{2N}\) on the normalized product. The physical eigenvalues acquire the factor \((-1)^N\). Thus residue one has rank zero when \(6\nmid N\) and rank two when \(6\mid N\) and \(N\ge12\). At \(N=6\), either solution remains nonzero because \(f_\zeta\) has a simple pole at \([2]\alpha\) with residue \(\zeta^2\) in the invariant parameter. This gives trace two there, and the order-six calculation below gives rank one. Duality and the half period give the same conclusions in the paired residues.

### Residue two at arbitrary order

Use the same normalized elliptic equation, now with \(C=[5]\alpha\). Put \(q_i=q_2([i]\alpha)\), let \(H\) range over the four halves of \(-\alpha\), and write \(Q_H=q_2(H-\alpha)\). The generic meromorphic solution can be written as \(U+\zeta V\) after subtracting the values at \(-[4]\alpha\) from the two expressions
\[
\begin{aligned}
 U_0(P)&=s\big((1-q_3)\ell_{[2]\alpha}(P)+\ell_{[3]\alpha}(P)\big)
       +\sum_H S(x(H))\ell_{H-\alpha}(P),\\
 V_0(P)&=-\ell_\alpha(P)+s\big((1-q_3)\ell_{[2]\alpha}(P)-\ell_{[4]\alpha}(P)\big)
       -\sum_H \frac{S(x(H))}{Q_H}\ell_H(P).
\end{aligned}
\]
Here \(s\) and the four coefficients of the cubic \(S\) are the factored rational amplitudes in the verifier. The sums can be computed over the quartic algebra \(K(u)=u^4-2bu^2-8u+b^2-4a=0\), since \(x(H)=u\) and \(y(H)=1+u(b-u^2)/2\) by the doubling equation. To evaluate the shifted sum, \(\ell_{H-\alpha}(P)-\ell_H(P+\alpha)-\ell_{-\alpha}(P)\) is constant as a function of \(P\): the three simple-pole divisors of these functions cancel with their residues. This constant cancels when subtracting the value at \(-[4]\alpha\).

The verifier checks the two rational coefficient identities obtained by substituting \(U+\zeta V\) into the recurrence and reducing \(\zeta^2=-1-\zeta\), just as in residue one. The two sums of finite-pole residues give residue one at the origin for each \(f_\zeta\), ensuring that the solution is nonzero on the generic family. [Exact function-field verification and factored witness](residue_two.py).

For the spectral conclusion, this generic solution specializes to a nonzero meromorphic solution at every characteristic-zero target with \(N>2\), including when one of its written coefficients has a pole. To see this, pass through the normalized target \((a_0,b_0)\) along \(a=a_0+s,\ b=b_0+\lambda s\) with \(\lambda\) transcendental over the target field. Over the power series ring the elliptic curve is smooth, so the local ring at the generic point of its special fiber is a discrete valuation ring with uniformizer \(s\). Divide the solution by its valuation power of \(s\). This preserves the recurrence, whose coefficients are units at that generic point. Translations by \(\pm\alpha\) preserve the valuation. Hence reduction gives a nonzero solution over the special elliptic function field after the harmless extension by \(\lambda\). If \([5]\alpha=O\) at the target, the ratio \(F_C(2P)/F_C(P)\) specializes to one, giving exactly the origin convention for \(q_2\). The physical product has eigenvalue \((-1)^N\zeta^N\), and determinant one gives the other eigenvalue. The trace identity then specializes to all admissible characteristics greater than three by the level-point lifting argument above.

For ranks at the higher multiples of six, one can instead specialize both displayed solutions directly. Write \(x_i=x([i]\alpha)\) and \(y_i=y([i]\alpha)\). Up to powers of two and \(D=4a-b^2=-4x_2\), the witness coefficients use only the two denominators
\[
 4D^2(x_3-x_2),\qquad -4D^8 y_3^2(x_6-x_3).
\]
The verifier checks these equalities for the polynomial factors appearing in the witness. The remaining point evaluations have regular denominators for \(6\mid N\), \(N\ge12\): the raw constants involve the points through \(-[4]\alpha\), and a halfpoint denominator can vanish only if the point doubles to \(\pm\alpha\). This cannot occur at \(-[3]\alpha\) or \(-[4]\alpha\) in these orders. Use \(1/Q_H=x_3(x(H-\alpha)-x_5)/((x_3-x_5)x(H-\alpha))\). A zero denominator would require \(x(H-\alpha)=x(\alpha)\) or \(x_3=x_5\), which would force an excluded small order.

The determinant of the two columns divided by \(\zeta-\zeta^2\) has limit at the origin
\[
\frac{x_2^8 y_3^3 y_6}{4y_2^3(x_3-x_2)^4}.
\]
The exact replay computes the leading terms and checks that the leading denominator remains a unit whenever \(D\), \(y_2\) and \(x_3-x_2\) are nonzero. Thus for every \(6\mid N\), \(N\ge18\), the residue-two product is the identity. At order twelve the nonscalar calculation below gives rank one, and at order six the residue has rank two. Outside multiples of six the trace excludes a fixed vector. Duality and the half-period symmetry transfer these ranks to the paired residues.

### Pole equations in higher residues

For a generic translating point \(\alpha\), prescribe the poles of \(f_\zeta\) to be \([i]\alpha\) for \(0\le i\le2j\) and \(H-[k]\alpha\) for \(0\le k<j\), where \([2]H=-\alpha\). All poles are simple. If the residues at the first set are \(\zeta^i p_i\), the interior pole equations reduce to
\[
 p_{i-1}+p_i+q_j([i]\alpha)p_{i+1}=0.
\]
Start with \(p_{2j+1}=0\) and a free \(p_{2j}\), run the recurrence backward through \(i=2\), and scale to \(p_1=-1\). At the origin \(q_j(O)=1\) and at \(\alpha\) it has a zero, so \(p_0=1\) is consistent with both local equations. For the second pole set write the residues as \(\zeta^{1-k}c_k(H)\). Each interior equation becomes
\[
 c_{k+1}(H)+c_k(H)+q_j(H-[k]\alpha)c_{k-1}(H)=0.
\]
Take \(c_j(H)=0\) and write \(c_{j-1}(H)=S(x(H))\) for a cubic \(S\) in the halfpoint algebra. Backward substitution determines all other \(c_k(H)\) linearly from the four coefficients of \(S\).

Use the sum of the lines \(\ell_Q\) with these residues. Subtract its value at \(-[2j]\alpha\) to cancel the pole of the recurrence at \(-[2j+1]\alpha\). Requiring the sum of finite-pole residues to be minus one and canceling the positive-center pole at \([2j+1]\alpha\) give two equations over the cubic-root field, hence four equations over the base field. At the positive center the condition is
\[
 \operatorname{res}_{[2j+1]\alpha}(q_j)\, f_\zeta([2j+2]\alpha)
 =-\zeta^{2j+2}p_{2j}
\]
with residues taken in the invariant parameter. These steps reduce the search to a four-by-four boundary system. They leave the possible simple poles of the recurrence at \(H\) and \(H+\alpha\); checking the entire recurrence also removes any constant residual. The verifier performs this final check as a polynomial identity in the generic elliptic function field. The four boundary equations can be dependent, as occurs in the initial residues, for which the explicit witnesses above apply. [Construction and full recurrence check](residue_chains.py).

For \(j=3\) the exact boundary system has full rank, and both rational recurrence coefficients vanish in the generic elliptic function field. This gives the same primitive cubic multipliers. The valuation argument of residue two applies to the specialization of either solution, including when \([7]\alpha=O\), so the physical trace is \(\zeta_6^N+\zeta_6^{-N}\) in residue three at every admissible order. In particular rank is zero if \(6\nmid N\) and at least one if \(6\mid N\). The determinant calculation below distinguishes ranks one and two at multiples of six.

### Residue-three ranks from a simple determinant zero

Use the normalized coordinates from residue one and write \(x_i=x([i]\alpha)\), \(y_i=y([i]\alpha)\), \(D=4a-b^2\), \(h=8y_2\), and \(J=-D^3y_3\). The calculation checks the polynomial factors
\[
\begin{aligned}
 A_7&=16D^2h^2(x_4-x_3), & A_8&=-64h^3y_4,\\
 A_9&=-4D^2J^2(x_6-x_3), & A_{15}&=J^2 A_9^2\frac{x_9-x_6}{x_3-x_2},\\
 B_6&=8D^3J^3y_6/h, & B_9&=D^3A_9^3 y_9/J.
\end{aligned}
\]
The integer-chain normalization has denominator dividing a power of two times \(A_7 A_8 A_{15}\), and the halfpoint amplitudes have denominators dividing a power of two times \(A_7^2 A_8 A_9 A_{15}\). For \(6\mid N\) and \(N\ge18\), these are units by the point orders. The unnormalized chain weights are also regular there. The doubles \([2i]\alpha\), \(2\le i\le6\), are finite and have abscissa distinct from \(x_1\), while \(x_i\ne x_7\). In the halfpoint algebra the inverse weights involve \(x_3-x_7\), \(x_5-x_7\), and \(x(H-[k]\alpha)\) for \(k\le2\), all nonzero. The constant evaluations at \(-[6]\alpha\) and its two forward translates have no halfpoint poles because their doubles are even multiples of \(\alpha\).

For the two solution columns let \(X(P)\) be the two-by-two matrix they form, with the first column \((f_\zeta(P),\zeta^{-1}f_\zeta(P+\alpha))^{\mathsf T}\) and the second given by \(\zeta^2\). The limit of \(\det X(P)/(\zeta-\zeta^2)\) at the origin is
\[
 -\frac{D^4 A_9 B_6 B_9}{256h^2 A_7^4 A_8^4}.
\]
This is a unit times \(y_6y_9\) in the stated orders. The quotient of \(\det X(P)\) by the determinant function \(W_3(P)\) is constant in \(P\) for a generic translating point, since the quotient is translation invariant. The determinant function can be normalized at the origin throughout these specializations because its divisor avoids the origin. Thus the displayed limit detects the vanishing of the determinant at the generic conductor point. For every multiple of six from order twenty-four onward the determinant is nonzero, so both fixed vectors survive. [Exact determinant and denominator checks](residue_chains.py).

At order eighteen let the translating point move on the fixed elliptic curve as \(\alpha_s=\alpha_0+P_s\), for a formal point \(P_s\) of invariant parameter \(s\). The coefficient denominators above are units and both columns remain nonzero, because their functions retain residue one at the origin. The ordinate \(y_9\) vanishes simply: multiplication by nine is étale and the ordinate is a local parameter at a nonzero two-torsion point. All other factors in the limit are units. The determinant function formula holds for the generic translating point, by the Tate identity with independently varying parameter and translating point. It then specializes as a rational identity of the normalized divisor function. Consequently \(\det X_s(P)=s c(P)+O(s^2)\) with \(c(P)\ne0\) at generic \(P\).

Write \(M_s\) for the normalized product of eighteen steps. Since both cubic multipliers have eighteenth power one, \(M_s(P)X_s(P)=X_s(P-[18]\alpha_s)\). Expanding this identity at \(s=0\) gives
\[
 M_0(P)=I-\frac{18}{c(P)}(\partial_P X_0(P))\operatorname{adj}(X_0(P)),
\]
where \(\partial_P\) is the invariant derivative on the fixed curve. The two columns of \(X_0\) are proportional, say \(v,rv\). Their multiplier relation gives \(r(P+\alpha_0)=\zeta r(P)\), so the pole divisor of \(r\) is translation invariant and nonempty. As a ratio of two sections with common pole bound of degree \(6j+1=19\), it has degree at most nineteen. The orbits have size eighteen, hence its pole divisor is one full orbit of simple poles. Therefore \(\partial_P r\ne0\), and the derivative times the adjugate in the displayed formula is nonzero. The normalized and physical products agree at even order. This proves rank one at order eighteen in every admissible characteristic.

The rank is also one at order twelve by the residue-two calculation and symmetry, and two at order six by the half-period calculation. Outside multiples of six the trace gives rank zero. Together these give all residue-three ranks, and the paired residues follow by duality and the half period.


### The half-period two-torsion center

Suppose \(N=2h\ge6\) with \(h\) odd, and take the middle residue \(j=(h-1)/2\). Its center is \(C=[h]\alpha\), a nonzero two-torsion point. Write \(A(q)=\begin{pmatrix}-1&-q\\1&0\end{pmatrix}\) for a normalized step and use an odd local parameter \(t\) at the origin of \(E_B\). As \(B\) approaches the origin, the weights at \(i=1,-1\) have simple zeros, and have respective linear coefficients \(a,-a\) with \(a\ne0\). The weight at \(i=0\) is \(1+O(t^2)\). The weight at \(i=h\) has a double pole since the denominator contains \(x(B-C)-x(C)\). All other weights are finite units: the doubles are even multiples of \(\alpha\), whereas \(C\) and \(\pm\alpha\) are odd multiples. None of the remaining denominators meets one of these three points.

The three adjacent steps across the origin satisfy
\[
 A(q_1)A(q_0)A(q_{-1})=at\begin{pmatrix}1&1\\0&-1\end{pmatrix}+O(t^2).
\]
The linear coefficient is invertible. Cut the cycle before this block. Every intervening factor is invertible at the origin except \(A(q_h)\), whose leading double-pole coefficient has rank one. Consequently the whole matrix has a nonzero simple-pole coefficient. Its determinant is one, so it cannot be scalar. In particular whenever the trace is two, this residue has fixed-space dimension one. This applies at doubled orders six, eighteen and thirty.

At order eighteen this settles the remaining transport rank. The first half-period ranks are \((2,2,2,1,1,1,2,2,2)\) for every target. The second half repeats these ranks. The all-target initial defects outside those fixed by the early-square and half-period formulas remain open.

### Doubled order five

For \(N=5\), translation by 2-torsion allows \(R\) of order five. There is a Weierstrass model with \(R=(0,0)\), tangent \(y=0\), and
\[
y^2+(1-t)xy-ty=x^3-tx^2,\qquad t\ne0.
\]
To get it, first arrange \(a_4=a_6=0\), then scale the nonzero \(a_2,a_3\) to a common value \(-t\). These are nonzero because \(R\) is smooth and is not a flex. Put \(c=1-a_1\); the double is \((t,tc)\), and the chord through it and \(R\) meets the cubic at abscissae \(0,t,c\). The order-five condition makes this chord tangent at the double, giving \(c=t\). Put \(Y=2y+(1-t)x-t\). Then \(Y^2=g(x)\) with
\[
g(x)=4x^3+(t^2-6t+1)x^2+2(t^2-t)x+t^2.
\]
For \(\alpha=[2]R\) one has \(x(\alpha)=t\), \(Y(\alpha)=t^2\), \(x([2]\alpha)=0\), and \(Y([2]\alpha)=t\). Also \(g'(t)/2=t^3+t^2\).

Residues zero and four are already settled, and duality pairs one with three. It suffices to treat \(j=1,2\). Use the normalized recurrence above and let \(q_i=q_j(B-i\alpha)\) for \(i=0,\ldots,4\). If \(T\) and \(D\) are the trace and determinant of its length-five product, direct multiplication gives
\[
\begin{aligned}
D&=\prod_{i=0}^4 q_i,\\
T&=(q_0-1)+(1-q_0)(q_2+q_3)+q_1+q_4-q_1q_3-q_1q_4-q_2q_4.
\end{aligned}
\]
The actual transport has determinant one. A generic fixed vector would force its trace to be two and the scalar-invariant ratio \(T^2/D\) to be identically four. We compute a limit at \(B=O\) using a formal parameter \(z\) for which \(x(B)=z^{-2}+O(1)\), and at finite points the first two derivatives under translation are \(Y\) and \(g'/2\). Such a parameter is obtained to second order by integrating the invariant differential, which uses only denominators two and three.

For \(j=1\), \(C=-[2]\alpha\) has abscissa zero and \(F_C/F_\alpha=x/(x-t)\). Then \(q_0=1+3tz^2+O(z^3)\). The leading coefficients of \(q_1,q_4\) are both \(A=-2t\) in degree two, and those of \(q_2,q_3\) are both \(-1/A\) in degree minus two. These follow by inserting the ordinates \(Y_\alpha=t^2\), \(Y_{2\alpha}=t\) and the derivative multiplier two for doubling. Thus \(D\) tends to one, and \(T\) tends to \(6t/A+2=-1\).

For \(j=2\), \(C=O\) and \(q_j(B)=(x(B)-t)/(x(2B)-t)\). Now \(q_0\) tends to four. The leading coefficients of \(q_1,q_4\) are \(t,-t\) in degree one; those of \(q_2,q_3\) are \(-1/(2t),1/(2t)\) in degree minus one. The constant terms of \(q_2,q_3\) both equal
\[
\frac{-t}{2t^2}+\frac{t(t^3+t^2)}{2t^4}=\frac12,
\]
by the second derivative at \(\alpha\). Again \(D\) tends to one, and the trace formula gives \(T\) tending to minus one. Hence in both residues \(T^2/D\) tends to one. This excludes a generic fixed vector in every characteristic greater than three, including characteristic five. Together with the paired cases it proves no square-map defects at doubled order five for any admissible target.

### Generic ranks at doubled order six

The remaining generic rank at \(N=6\) is one in residues one and four for every target. For its calculation, use a Tate normal form for the point \(\alpha\) of order six, with parameters \(b,c\):
\[
y^2+(1-c)xy-by=x^3-bx^2.
\]
The point \(\alpha\) is \((0,0)\), \([2]\alpha=(b,bc)\), and \([3]\alpha=(c,b-c)\). Thus the order-six condition gives \(b=c(c+1)\), with \(c(c+1)\ne0\), and \(C=[3]\alpha\) has abscissa \(c\). In the \(Y=2y+(1-c)x-b\) coordinate the equation is \(Y^2=g(u)\). Substituting the duplication formula into the scalar recurrence at \(j=1\) gives
\[
q_1(u)=\frac{(u^2-2cu+bc)^2u}{\phi_2(u)(u-c)},\qquad
\phi_2(u)=u^4-b_4u^2-2b_6u+b^3,
\]
where \(b_4=-(1-c)b\) and \(b_6=b^2\). For a starting point \(B\), the six abscissae around the cycle are those of \(B\), \(B+[2]\alpha+[3]\alpha\), \(B-[2]\alpha\), \(B+[3]\alpha\), \(B+[2]\alpha\), and \(B-[2]\alpha+[3]\alpha\). Translation by \([3]\alpha\) on abscissae is \(u\mapsto c-c^3/(u-c)\).

An integral polynomial multiplication check, working in \(\mathbb Z[c,u,Y]/(Y^2-g(u))\) and clearing denominators, gives zero discriminant for the product of the six scalar recurrence matrices. Its upper-right entry has an even-in-\(Y\) part of degree 50 in \(u\) with leading coefficient \(-2^{40}c^{49}(c+1)^{12}\). This proves that the product has a repeated eigenvalue and is nonscalar on every nonsingular specialization in characteristic greater than three. It applies also to the actual transport since the products differ by a scalar and conjugacy. With its determinant one, the actual transport thus has trace either two or minus two. [Integral multiplication check](order_six.py).

The sign is constant across the order-twelve target family, including all characteristics greater than three. Here is an explicit parameterization to see this without a connectedness assumption. Apply Tate normal form to \(R\) itself, now writing its parameters as \(b_R,c_R\), and set \(v=b_R/c_R\). The point \([3]R\) has abscissa \(c_R\) and order four, so doubling it gives ordinate zero in the completed-square coordinate. Substitution into the doubling formula gives
\[
c_R^2-(v^3-v)c_R+3v^4-9v^3+10v^2-5v+1=0.
\]
The discriminant is \((v-1)^4(v^2+4v-4)\). Since \(c_R\ne0\), the equation rules out \(v=1\). Write \(z^2=v^2+4v-4\) and \(h=v+2+z\); then \(h\ne0\),
\[
v=\frac{h+8/h}{2}-2,\qquad z=\frac{h-8/h}{2},\qquad
c_R=\frac{v^3-v+(v-1)^2z}{2},\qquad b_R=v c_R.
\]
Every such target occurs on this integral parameter line after excluding the singular parameters. Over its coefficient ring with two and three inverted, regularity of the evaluation maps at the generic conductor point gives the transport as a rational family whose entries specialize at generic \(B\) for each admissible parameter. The identity \(\operatorname{tr}^2=4\) on the integral family therefore makes the trace a single constant, and the certified F7 specialization fixes the sign at plus two. The nonscalar product has a one-dimensional fixed space. The half-period symmetry gives the rank in residue four, and the other four ranks come from residue zero and duality. This classifies all generic ranks at doubled order six.

### The first order-six defect

For \(N=6\) the initial defect in residue one is universally one. The certificate uses the parameter \(h\) of the order-twelve family above. It gives a primitive vector of polynomials in \(h\), partitioned into three degree-four coefficient rows of base degree five. The verifier checks the three norm-annihilation identities and the sum of their products by the three coordinates, all over \(\mathbb Z[h]\) after clearing the Tate parameter denominators. The norm used here is the product over the two ordinates of \(uX^2+vX+w(y-b_R)\), divided by \(X\), with the target at \(X=0\). This is the target-conditioned cubic norm in the Tate section coordinates.

Primitivity means that the vector is nonzero over the function field of the parameter line in every characteristic. The degree-four and degree-five kernel dimensions are constant on the nonsingular order-twelve locus, so those kernel spaces form vector bundles there. Rank of their multiplication map can only drop on specializing \(h\). The generic witness gives \(\delta_1\ge1\) everywhere, and \(r_1=1\) gives the upper bound. The half-period injection also gives \(\delta_4=1\). Hence \(\mathcal E_1\) and \(\mathcal E_4\) are trivial lines for every target of doubled order six. This proves \(\delta_{1+6k}=\delta_{4+6k}=k+1\) universally. [Integral witness verifier](order_six_initial.py) · [Factored witness](order_six_witness.json).

### The rank-two half-period modification

Let \(N\) be even, \(h=N/2\), \(H=[h]\alpha\), and \(T\in E[2]\setminus\langle H\rangle\). Work over an algebraic closure and write \(\bar E=E/\langle\alpha\rangle\). The half-period section \(s\in H^0(Y,\mathcal L^h)\) has square equal, up to scalar, to the pencil parameter vanishing at the image of \(\bar T\) in \(\bar E/\{\pm1\}\) in the \(B\)-coordinate.

To locate the branch, in the doubled normalization choose the lift \(W\) of the marked point \(P\). Translating the unmarked pair by \(W\) makes its sum \(R\). On the conductor its two coordinates are \(-W\) and \(R+W\). Thus the involution upstairs in the critical calculation is \(W\mapsto-R-W\). At a conductor point \(P=-R+T'\) with \(T'\in E[2]\), the deck comparison is translation by \(T'\). In the half-period critical calculation the descent character of \(\mu=H\) is the Weil-pairing character \(e_2(H,T')\), by the identification of \(\ker[2]^*\) on the dual elliptic curve with the character group of \(E[2]\). The projective factor acts as plus one on the fixed fiber. Hence the negative signs occur precisely for the two \(T'\) outside \(\langle H\rangle\), which have the same image in \(\bar E\). On the conductor \(B=P+R\), so the forbidden fiber is at \(\bar T\) in the \(B\)-coordinate. By the degree-one quotient-line description of the square-period pencil, \(s^2\) vanishes to order one on its base at this point.

At this branch the oriented cover has parameters \(B_i=T-i\alpha\) for \(0\le i<N\), all different from \(O\). In each oriented component both endpoint evaluations are invertible. The only possible failures would require \(B_i=\pm C\) or \([2]B_i=\pm C\) for \(C=(2j+1)\alpha\), from the degree-one factors. The first is impossible since \(B_i\notin\langle\alpha\rangle\), and the second since \([2]B_i=-2i\alpha\) is an even multiple in the even cyclic group. The marked points on the conductor are never fixed by negation at this branch: they are \(-R-B_i\) and \(B_i-R\), whose doubles are odd multiples of \(\alpha\).

Complete at the branch and let \(D\) be the completed local ring of \(E_B\) at \(T\). It is a ramified quadratic extension of the pencil's completed local ring, with involution \(B\mapsto-B\). Over the completed pencil, the ordered incidence cover \(E_U\times E_B\) has one family \(E_U\times\operatorname{Spec}D\) at each \(B_i\), using translations to identify the disks. This cover records the ordering of the two unmarked points and is étale over the normalization here because no difference is zero. The two degree-one factors have one section each and no first cohomology, and endpoint evaluation identifies their direct image over each disk with \(D^2\). The conductor sequence over the completed base imposes adjacent transport around the cycle. If \(r_j=2\), its ordered product is the identity over the fraction field and thus over \(D\), since every step is regular and invertible at the branch. Consequently the module of ordered horizontal tuples is free of rank two over \(D\). Passing to the original surface takes ordering invariants of this module. These are exactly the sections of \(\mathcal E_j\) over the completed pencil, by descent on the normalization and the conductor equality. This argument uses the free translation quotient and requires no division by \(N\).

At the representative vertex \(B=T=-T\), ordering reversal sends \((U,B)\) to \((U+B,-B)\). It takes entry evaluation to exit evaluation, exchanging the two independent point lines. On the closed fiber of the horizontal module it therefore has an invertible antidiagonal matrix, up to a scalar from the row line. Because the action is involutive, its plus and minus spaces each have dimension one.

Multiplication by \(s\) identifies the two generic horizontal modules at \(j\) and \(j+h\). Over \(D\) it identifies the ordered lattice at \(j\) with \(z\) times the ordered lattice at \(j+h\), where \(z\) is a uniformizer. Indeed \(s^2\) is the base parameter of order two in \(D\), so division of \(s\) by \(z\) is a nowhere vanishing section on each ordered family. Taking ordering invariants is exact since two is invertible. The quotient is therefore the plus space of the closed fiber at \(j+h\), of dimension one. Away from the branch multiplication is an isomorphism. It follows that every rank-two half-period injection \(\mathcal E_j\to\mathcal E_{j+h}\) has cokernel of length one.

For \(N=6\), this applies to \(\mathcal E_0\to\mathcal E_3\) and \(\mathcal E_2\to\mathcal E_5\). We already have \(\mathcal E_0=\mathcal O(-1)^2\) and \(\mathcal E_5=\mathcal O^2\), so both \(\mathcal E_2\) and \(\mathcal E_3\) have degree minus one. Their nonpositive splitting degrees force \(\mathcal O\oplus\mathcal O(-1)\). Together with the rank-one certificates, this proves the entire doubled-order-six table over every characteristic greater than three:

| \(j=n\bmod 6\) | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---:|---:|---:|---:|---:|---:|
| \(\delta_{j+6k}\) | \(2k\) | \(k+1\) | \(2k+1\) | \(2k+1\) | \(k+1\) | \(2k+2\) |

For every \(6\mid N\), the same modification from residues zero and \(h-1\) gives \(\delta_{h+kN}=\delta_{h-1+kN}=2k+1\), universally. If \(6\nmid N\) and \(N\) is even, these residues have rank zero by the half-period symmetry and duality.

### Doubled orders seven through ten

For these orders a short exact polynomial calculation proves absence of defects in the remaining residues. Put the point \(\alpha\) in Tate normal form with parameters \(b,c\), and let \(v=b/c\). For order seven, \(x([4]\alpha)=x([3]\alpha)\) gives \(c=v(v-1)\) and \(b=vc\). For order eight, \([4]\alpha\) is 2-torsion, giving \(2b^2-bc^2-3bc+c^2=0\), hence \(c=(2v-1)(v-1)/v\). The scaled abscissa \(u=v^2x\) removes the denominators. For order nine, equality of the abscissae of \([4]\alpha\) and \([5]\alpha\) gives \(c^2-c(v-1)-(v-1)^3=0\). With \(t=c/(v-1)\) it becomes \(v=t^2-t+1\). Finally, for order ten the equality for \([4]\alpha\) and \([6]\alpha\) gives
\[
c^2(v+1)-3cv(v-1)+v(v-1)^2=0.
\]
With the same \(t\), this gives \(v=-t^2/(t^2-3t+1)\) and the scaled abscissa \(u=(t^2-3t+1)^2x\). These substitutions cover every admissible point of the respective exact orders. Indeed \(b,c\ne0\), and \(v=1\) would put \([2]\alpha\) and \([3]\alpha\) at the same abscissa, forcing order five.

The equalities above follow from
\[
x([4]\alpha)=\frac{b(b-c)}{c^2},\quad
x([5]\alpha)=\frac{-bc(b-c^2-c)}{(b-c)^2},\quad
x([6]\alpha)=\frac{(b-c)(b^2-bc-c^3)}{(b-c^2-c)^2}.
\]
The checker evaluates each normalized recurrence matrix as a polynomial pair in the abscissa and completed-square ordinate, using the addition formula with the displayed rational multiples of \(\alpha\). Polynomial reduction by \(Y^2=g(u)\) gives the identities below for the traces \(T\) and determinants \(D\) of the products on the indicated residues. A common polynomial factor can be canceled at any step. Multiplying the identity back by all canceled factors gives an integral identity before specialization, so the conclusion applies in every characteristic greater than three. For an admissible parameter the original denominators are nonzero as rational functions of the generic vertex.

| Doubled order | Residues checked | Identity |
|---|---|---|
| 7 | 1, 2, 3 | \(T^2=D\) |
| 8 | 1 | \(T^2=D\) |
| 9 | 1, 2, 3, 4 | \(T^2=4D\) |
| 10 | 1, 2 | \(T^2=D\) |

For orders seven, eight and ten, \(T^2/D=1\) excludes a fixed vector in the actual determinant-one transport. For order nine the identity gives physical trace two or minus two. After translating by 2-torsion, take \(R=[5]\alpha\) in the order-nine Tate family. The trace is constant on this integral parameter line with two and three inverted, by the same sign argument as for order six. Exact specialization over F11 gives minus two in every checked residue. This excludes fixed vectors. The residue-zero formula, duality, and the half-period symmetry for even orders cover the omitted residues. [Polynomial trace certificates](order_trace.py) · [Trace-sign specialization](transport.py).

### Doubled order eleven

In the Tate family for \(\alpha\), the equality \(x([5]\alpha)=x([6]\alpha)\) gives, with \(v=b/c\) and \(t=c/(v-1)\),
\[
v^2-(t^3-3t^2+4t)v+t=0.
\]
This time the parameter curve has genus one. A calculation at the formal limit \(B=O\) avoids forming the full rational matrix product in the abscissa variable. Use the local parameter \(z=-2x(B)/Y(B)\), write \(x(B)=H(z)/z^2\) and \(Y(B)=-2H(z)/z^3\), and obtain \(H(0)=1\) and
\[
H^2=H^3+\tfrac14 b_2z^2H^2+\tfrac12 b_4z^4H+\tfrac14 b_6z^6.
\]
The coefficient of the newest unknown in this equation is a unit, so the expansion uses only powers of two as integer denominators. Doubling and translating by the points \([i]\alpha\) then gives the series for \(x(B-i\alpha)\) and \(x([2]B-[2i]\alpha)\), again using the group formulas in the completed-square coordinates.

For each of the five residues, write the scalar recurrence step with its numerator and denominator and divide out the smaller of their two powers of \(z\). The order of the determinant of the product is the sum of the absolute valuations of the \(q_j(B-i\alpha)\). It is eight for residues one through four and four for residue five. This follows directly from the simple zeros and poles of \(F_C/F_\alpha\) at the nonzero torsion points and the behavior at \(O\) when \(C=O\). The relevant abscissa expansions at nonzero torsion points have nonzero linear coefficients since the order is odd. Therefore those valuations are uniform for all admissible parameters in characteristic greater than three. Only the first five coefficients of the normalized product are needed in the first four cases, and the first three in the last case. The polynomial-series certificate verifies that the trace order is half the determinant order and that the squared leading trace coefficient equals the leading determinant coefficient in all five cases.

These equalities can be reduced integrally modulo the monic parameter equation. In the geometric formulas the inverses used before taking leading coefficients are units on every admissible family, or nonzero leading coefficients of the differences just described. Therefore the equalities of leading coefficients specialize to every such target. The ratio \(T^2/D\) tends to one, excluding a fixed vector in the determinant-one transport. The residue-zero formula and duality finish the doubled-order-eleven case. [Formal trace certificate](odd_trace.py).

### Generic ranks at doubled order twelve

For \(N=12\) it remains to determine the generic ranks at residues one and two, since the half-period symmetry and duality give all others from these and residue zero. Apply the order-twelve Tate parameterization above to \(\alpha\) itself, and scale abscissae by \((8h)^2\). The normalized products in residues one and two both satisfy \(T^2=4D\) by integral polynomial calculation. The first is a scalar matrix. The second is nonscalar on every admissible specialization. To see the latter uniformly, specialize its projective matrix at the origin of \(E_B\). The only poles in the recurrence weights are at indices five and seven. After dividing the corresponding matrices by their simple poles, the leading product is
\[
\begin{pmatrix}1&1\\-1&-1\end{pmatrix}.
\]
The nonpolar weights are obtained by substituting the torsion abscissae into \(q_2\). The only resulting parameter denominator is a power of \(h-2\), and \(h=2\) is inadmissible in the Tate form. Thus this is a nonscalar projective limit for every target of doubled order twelve. [Polynomial product certificate](order_trace.py) · [Nonscalar limit](order_twelve_limit.py).

The sign of the actual trace is again constant on the parameter line. To descend it from a chosen half \(R\) of \(\alpha\), translate the three summands simultaneously by a point of \(E[2]\). This changes the target by the same point, leaves the difference \(B\) unchanged, and commutes with normalized evaluation and conductor gluing. It therefore conjugates the actual transport. The trace descends along the étale torsor of halves of \(\alpha\) to the integral order-twelve Tate parameter line. The F17 example has positive trace in both residues, fixing the sign everywhere. The resulting generic ranks over the first half period are \((2,2,1,1,2,2)\). In particular the universal formulas in residues zero, five, six and eleven follow from the residue-zero and half-period arguments. The other initial degrees still require a separate check for each target.

### Doubled order thirteen

The same formal method applies in the cubic parameter field. For Tate \(\alpha\), compare \([6]\alpha\) and \([7]\alpha\); the latter is the sum of \([3]\alpha\) and \([4]\alpha\). Equality of abscissae gives
\[
v^3-(t^4-5t^3+9t^2-4t+2)v^2-(t^3-6t^2+3t-1)v-t^3=0,
\qquad v=b/c,\quad t=c/(v-1).
\]
It is monic, and specializing \(t=2\) gives an irreducible cubic over \(\mathbb Q\), so the parameter ring embeds in the cubic function field used in the calculation. The required points run up to \([6]\alpha\), obtained by doubling \([3]\alpha\). Using the same formal coordinates and valuations, the determinant orders are eight for residues one through five and four for residue six. The checker gives half those orders for the trace and squared leading trace coefficient equal to the leading determinant coefficient in all six cases. The expansion divisions are valid after specialization for every admissible target, for the same odd-order valuation reasons as at order eleven. Thus the normalized ratio tends to one and there are no defects in any residue at doubled order thirteen. [Formal trace certificates](odd_trace.py).

## Complete examples over F7, F11 and F13

The selected order-six targets are \((2,1)\) on \(y^2=x^3+3x+1\) over \(\mathbb F_7\), \((1,4)\) on \(y^2=x^3+4\) over \(\mathbb F_{11}\), and \((6,4)\) on \(y^2=x^3+x+2\) over \(\mathbb F_{13}\). The quoted order is that of the doubled target. For each, the transport checker specializes in a quartic extension at regular conductor cycles. It gives fixed dimension one at a specialization for residue \(1\), and identity transport at 23 distinct pencil fibers for each of \(0\) and \(2\). The half-period result gives the corresponding generic ranks in residues \(3,4,5\).

The first check gives an upper bound of one for the generic fixed dimension in residue \(1\). Its initial defect is one, so the rank is exactly one. The 23 checks in the other residues suffice to prove generic fixed dimension two. Indeed \(A_j\) and \(B_j\) have all splitting degrees between \(-2\) and zero. The lower bound follows from \(H^1(B_j(1))=0\) and \(H^1(A_j(1))=0\); for the latter, use the cover and the lower bound \(-9\) on the summands of \(T\). Thus every size-11 minor of the rank-12 map \(A_j\to B_j\), in splitting coordinates, is a polynomial section of degree at most 22. It vanishes at the 23 fibers with two-dimensional fixed space and is identically zero. The rank bound from the cycle excludes fixed dimension above two generically.

For each of these targets the exact initial defects are \( (0,1,1,1,1,2) \), in agreement with the universal formula above. The residue-zero initial term is the degree-zero free module with \(r=0\).

The same order panel includes 16 selected targets with doubled-target orders two through five. The proofs above treat doubled orders two through five universally. All their initial defects vanish, so all base degrees have no defect by paired residue recovery. One of these targets has order five in characteristic five. These controls establish an all-degree comparison on the panel. [Transport certificate](transport.py) · [Order panel](order-panel.csv) · [F7 periodicity check](period-six.csv).

## An order-twelve example over F17

On \(y^2=x^3+x+15\) over \(\mathbb F_{17}\), the target \((4,7)\) has doubled-target order twelve. Transport ranks in the first half period are \((2,2,1,1,2,2)\). The rank-two claims use 47 regular fibers to kill each size-23 minor, whose degree is at most 46. For each rank-one claim, one regular fiber and a positive initial defect suffice. The half-period recurrence gives the ranks in the other six residues.

Exact coefficient kernels give initial defects \((0,0,1,1,1,1,1,1)\) for \(0\le j\le7\). In residues eight and nine the half-period injection gives a defect at least one, and the rank-one bound makes it one. The remaining residues ten and eleven have defect two by the paired-residue bound with residues one and zero. In all pairs the degrees are now forced: the rank-one bundles are trivial, and the rank-two pairs have two trivial summands and two summands of degree minus one. If \(j=\lfloor(n\bmod 12)/2\rfloor\) and \(k=\lfloor n/12\rfloor\), the defect is the entry in column \(j\) of the order-six table above. This doubling of the residue scale is proved for the specified fixture. [Initial square ranks](order-twelve.csv) · [Transport certificate](transport.py).

## Exact rank replay

The checker reconstructs and verifies homogeneous kernel bases, then eliminates their products by the three section coordinates. The main CSV covers 92 degrees on 27 synthetic fixture sets. Over \(\mathbb F_7\) on \(y^2=x^3+3x+1\) at \(R=(2,1)\), the doubled target has order six. Base degree five gives a square rank of 17 out of 18, and base degree 17 gives a square rank of 52 out of 54. The corresponding simultaneous Betti counts are one and two. A separate periodicity check in base degree 23 for the same target gives rank 70 out of 72, so \(\delta_1=1\) and \(\delta_7=2\) in one residue class modulo six. The proved formula predicts both values. Controls with doubled-target orders 12 and 18 show that the rank defect can appear when the base degree increases at fixed target.

A second sweep checks the square maps at base degrees five and eight on all admissible pairs over \(\mathbb F_5,\mathbb F_7,\mathbb F_{11},\mathbb F_{13}\), up to coordinate scaling and target negation. It uses 672 fixture pairs and finds 24 defects, all of size one at doubled-target order six. [Exact ranks](replay.csv) · [Extra fixtures](extra-fixtures.csv) · [Checker](replay.rs) · [Small-field sweep](sweep.py) · [Period-six replay](period-six.csv).

The resolution can also be reconstructed in the finite degree window. At each degree, extend the span of products of earlier generators to a basis of the norm kernel. Use the new vectors as the columns of the map from the first free module. The linear relations among the products of those columns give its kernel in each degree. Extend the span of products of earlier relations in the same way to obtain the first syzygy columns. The proved bounds on generator degrees and the first socle degrees ensure these constructions terminate. The generator choices are independent modulo the earlier products, and the relation columns have zero constant coefficients in every slot with a generator of the same degree. The resolution is minimal.

The witness replay carries out this construction on six prime-field cases over \(\mathbb F_7\) and \(\mathbb F_{17}\), covering both transition classes and the slope-one cases with and without simultaneous terms. It verifies that the constructed columns span the corresponding degree kernels and that the relation map has full column rank after a specialization in the section plane. Such a specialization certifies a nonzero maximal minor of the polynomial relation matrix and proves injectivity over the polynomial ring. Run `python3 resolution_witness.py` to repeat the exact checks. [Resolution witness replay](resolution_witness.py)

On the Tate chart, the square-map rank can also be checked in only the first three row slots. Write the entries as \(v_i\), and let \(P_i=u^{2i}v_i\). Since the last norm quadric is \(q_3=u^2\), the norm equation gives
\[
P_{i+3}=-q_0u^4P_i-q_1u^2P_{i+1}-q_2P_{i+2}.
\]
Start with \(v_0,u^2v_1,u^4v_2\). The coefficients below \(u^{2i}\) of every subsequent \(P_i\) must vanish. These linear conditions on the three initial forms are sufficient, since the recurrence then gives polynomial entries in all slots and satisfies the norm equation. The projection to the initial slots is injective and commutes with multiplication by \(u,v,w\). Thus both the degree kernel and the square-map rank can be computed with \(3\binom{e+2}{2}\) initial coefficient unknowns, independent of the number of row slots. [Initial-row rank replay](initial_row_replay.py)

For the smaller computation, divide \(-q_0v_i-q_1v_{i+1}-q_2v_{i+2}\) by \(u^2\) at each step. Use the polynomial quotient as the next entry and record its remainder as a linear constraint. For every compatible triple the recorded remainders vanish by induction. Conversely, when they vanish, each quotient solves its norm equation. Each step has exactly \(2e+5\) remainder coefficient positions, comprising the terms with \(u\)-exponents zero and one. The implementation acts on coefficient arrays by monomial shifts and exact prime-field arithmetic. In base degree 23 the resulting linear system has 1,281 rows and 1,305 columns. The same replay can enumerate marked points of a fixed order on a prime-field Tate chart. [Remainder rank replay](initial_row_replay.py)

In base degree 23 this reduces the number of coefficient unknowns from 10,440 to 1,305. The characteristic-107 order-fifty-four fixture still gives square rank 72. The characteristic-eighty-three fixture of doubled order forty-eight gives rank 80 out of 81 in base degree 26, and the smaller characteristic-seven and characteristic-seventeen controls give ranks \(17/18,18/18,26/27\) as in the full-row replay. Run `python3 initial_row_replay.py --large` to repeat the first-row checks. [Initial-row rank replay](initial_row_replay.py)

    rustc --edition 2021 -C opt-level=3 -C overflow-checks=yes -D warnings replay.rs -o /tmp/semaev-betti
    /tmp/semaev-betti > /tmp/semaev-betti.csv
    diff -u replay.csv /tmp/semaev-betti.csv
    python3 endpoint.py
    python3 branch_trace.py
    python3 order_five.py
    python3 order_trace.py
    python3 order_trace.py 12  # longer integral product check
    python3 order_twelve_limit.py
    python3 odd_trace.py
    python3 order_six.py
    python3 order_six_initial.py
    python3 sweep.py | /tmp/semaev-betti --square-sweep > /tmp/semaev-square.csv
    python3 transport.py
    /tmp/semaev-betti --square-sweep < order-panel-fixtures.csv > /tmp/semaev-order-panel.csv
    diff -u order-panel.csv /tmp/semaev-order-panel.csv
    for b in 5 8 11 14 17 20 23; do printf '17,1,15,4,7,%s\n' "$b"; done | /tmp/semaev-betti --square-sweep > /tmp/semaev-order-twelve.csv
    diff -u order-twelve.csv /tmp/semaev-order-twelve.csv
    printf '%s\n' 7,3,1,2,1,11 7,3,1,2,1,14 7,3,1,2,1,23 | /tmp/semaev-betti --square-sweep > /tmp/semaev-period-six.csv
    diff -u period-six.csv /tmp/semaev-period-six.csv

![Exact Betti counts over F5 at base degree 15 for two doubled-target orders.](betti.svg)


### Rank-one splittings at doubled order eighteen

The third square map on the primitive order-thirty-six target locus has defect one in every admissible characteristic. Its residual 119-by-107 matrix is the one used for the order-twenty-four proof. The degree-36 factor \(H_{36}\) in the numerator of \(Y([18]R)\) defines the order-thirty-six locus on the admissible Tate chart. The other numerator factors are \(c\) and \(G\), both units at order thirty-six. The leading coefficient of \(H_{36}\) in \(b\) is three, and its weighted degree is 72 with weights two on \(b\) and one on \(d\). An exact polynomial kernel vector of weight at most 85 was reconstructed and checked modulo \(H_{36}\) in characteristics 65537, 23004013, 23005013, 23006021 and 23007011. To rerun the interpolation and exact row checks, use `python3 order_thirty_six.py --interpolate 65537` from the report directory. The replay restricts the common-denominator space one coordinate at a time and puts its basis in reduced row echelon form before interpolating the numerators. This fixes a compatible normalization for an integer reconstruction.

In characteristic 131071, an independent check bounds the weighted degree of every full minor by 1,342. Since the leading coefficient in \(b\) of \(H_{36}\) is constant, the resultant with any such minor has degree at most \(36\cdot1342=48312\) in \(d\). This follows by evaluating the minor on the 36 roots in \(b\), each of which has pole order at most twice that of \(d\) at infinity. Exact pointwise elimination at 48,313 distinct \(d\)-values gives rank at most 106 at an admissible point of \(H_{36}\) in every tested fiber. The resultants therefore vanish, and the irreducibility of \(H_{36}\) over the prime field makes all full minors divisible by it. In each verified characteristic this proves \(\delta_3=1\) by the rank-one bound. It also makes \(\mathcal E_3\) and \(\mathcal E_{12}\) trivial lines. [Order-thirty-six resultant replay](order_thirty_six.py).

The integer replay reconstructs a single nonzero kernel vector from 25 prime images with a 620-bit Chinese remainder modulus. Simultaneous rational reconstruction supplies a 387-bit common scale for the normalized vector. Every coefficient has at most 572 bits, and the vector has \(b\)-degree at most 35 and weight at most 85. The proof is the exact zero remainder of all 119 integer row products modulo \(H_{36}\). The \(b\)-degree bound makes the vector nonzero in the characteristic-zero fraction field of \(H_{36}\), so every size-107 minor is divisible by \(H_{36}\). Its leading coefficient is three, which permits division in \(\mathbb Z[1/3,b,d]\). The resulting vanishing of the minors specializes to every admissible characteristic even where the integer vector itself might specialize to zero. Combined with the rank-one bound and half-period injection, this proves \(\delta_3=\delta_{12}=1\) and triviality of \(\mathcal E_3\) and \(\mathcal E_{12}\) at every doubled-order-eighteen target. Run `python3 order_thirty_six.py --integer` to reconstruct the vector and check all its identities. [Integer witness replay](order_thirty_six.py).

The middle residue can be settled in every admissible characteristic. Use residue \(j=4\), its half-period partner \(13\), and the forbidden branch \(\bar T\) described in the half-period calculation. Both endpoint evaluations are invertible at that branch. Whenever transport is nonidentity there, its fixed space is the reduction of the ordered rank-one horizontal lattice. On the representative vertex \(B=T\), the reflection on that line is induced in entry coordinates by
\[
 (a,b)\longmapsto (m_1 b,m_0 a).
\]
Ordering reversal exchanges the unmarked points and their two evaluation lines. The even power of the section-plane determinant removes the interchange sign of that determinant. The two choices \(T,T+H\) give the same reflection on horizontal tuples, expressed at different vertices of the same cycle.

At the exact order-eighteen target \(R=(1,1)\) on \(y^2=x^3+x+28\) over \(\mathbb F_{29}\), branch transport is nonidentity in all six rank-one residues. The reflection signs are plus in residues three, four and five and minus in residues twelve, thirteen and fourteen. The result holds on a characteristic-zero lift of that pointed curve: the order-36 point and the auxiliary two-torsion point lift by étaleness and the unit endpoint evaluations and nonidentity transport persist. The reflection character is locally constant on the rank-one nonidentity locus. Because the two branch representatives have the same sign, it gives the generic sign on the irreducible characteristic-zero level curve. Here irreducibility follows from the irreducible factor \(H_{36}\) modulo 131071 and its constant unit leading coefficient at that prime. [Exact branch-sign replay](order_thirty_six.py).

At the generic level, multiplication by the half-period section identifies the ordered lattice at four with \(z\) times the lattice at thirteen, as in the rank-two calculation. The cokernel on the pencil is the invariant part of the latter lattice's closed fiber. Its minus sign gives zero cokernel. The two degrees are therefore equal. These residues are also a dual pair, so their degree sum is at least minus one. Both degrees are nonpositive integers, hence both are zero. Thus \(\delta_4=1\) on the characteristic-zero level curve. The base-degree-fourteen square-map constraints are polynomial over the two-parameter Tate chart. All full minors vanish modulo \(H_{36}\) in characteristic zero and hence over \(\mathbb Z[1/3,b,d]\) by division in \(b\), since the leading coefficient is three. The rank-one bound and the half-period injection now give trivial lines in residues four and thirteen for every admissible order-eighteen target.

The same branch calculation gives \(\deg\mathcal E_3=\deg\mathcal E_{12}\) and \(\deg\mathcal E_5=\deg\mathcal E_{14}\) on the characteristic-zero level curve. The other two rank-one dual pairs are \(3,14\) and \(5,12\). Therefore \(\deg\mathcal E_3+\deg\mathcal E_5\ge-1\), with each degree nonpositive. In particular one of \(\mathcal E_3,\mathcal E_5\) is trivial at the generic characteristic-zero point, which gives an identically vanishing full-minor ideal modulo \(H_{36}\) for its corresponding square map. Division by \(H_{36}\) over \(\mathbb Z[1/3,b,d]\) carries that rank defect into every admissible characteristic. Thus every doubled-order-eighteen target satisfies \(\delta_3+\delta_5\ge1\). The integer certificate above makes the residue-three defect positive universally. A rank jump on a regular conductor fiber also forces the residue-five defect.

### The remaining order-eighteen splittings

Return to the curve \(y^2=x^3+x+28\) over \(\mathbb F_{29}\) and target \(R=(1,1)\). In the cubic field with \(z^3+2z+27=0\), take
\[
 B=(20+14z+23z^2,\ 21+13z+24z^2).
\]
The point \([2]B\) lies outside \(\langle\alpha\rangle\), so the cycle and its inverse are disjoint. All the entry and exit frames are regular. Indeed the exact checker verifies that the four abscissa differences in every \(q_3(B-i\alpha)\) are units. The normalized product of the eighteen steps is the identity. Its physical scalar factor is \((-1)^{18}=1\), so the fiber of \(A_3\to B_3\) on the pencil has a two-dimensional kernel at this value. [Regular scalar fiber replay](order_thirty_six.py).

This rank jump lifts to the generic characteristic-zero level. Work over the completed local base of the prime-to-29 order-thirty-six level curve at this pointed curve, extending the residue field to contain \(B\). This base is smooth over the unramified coefficient ring, since the nonsingular elliptic curve and its prime-to-29 level structure deform smoothly. The generic point of the local base lies on the characteristic-zero level. Its formal neighborhood along the relative difference curve at \(B\) has a single relative parameter \(z_0\).

The global residue-three kernel has dimension one on every fiber by the integer witness and the transport rank bound. A maximal minor of the corresponding square-map constraints that is nonzero on the special fiber is a unit on the local base. Solving with this minor shows that the kernel is free of rank one and specializes onto the special kernel. Its special generator is a nonzero global section of the trivial line \(\mathcal E_3\). The inclusion \(\mathcal E_3\subset A_3\) is saturated, since its quotient injects into \(B_3\). Thus the section evaluates nontrivially on the special pencil fiber, and the regular entry frame gives a nonzero invariant vector for transport there. Evaluation of the lifted generator therefore gives an invariant vector that extends to a basis on the formal neighborhood.

In this basis the local monodromy is \(\left(\begin{smallmatrix}1&s\\0&1\end{smallmatrix}\right)\), since the determinant is one. The reduction of \(s\) has a zero at \(z_0=0\) by the exact scalar fiber check. It is nonzero as a power series because special-fiber monodromy is generically nonidentity. Weierstrass preparation factors \(s\) as a unit times a monic polynomial in \(z_0\) of positive degree, with all lower coefficients in the maximal ideal. Its zero scheme is finite free of positive rank over the completed local base. Hence the generic characteristic-zero level also has a regular geometric pencil fiber with two fixed values.

The larger fiber kernel forces nonzero torsion in \(Q_3\), since a map of vector bundles of constant generic rank has torsion-free cokernel at a point exactly when its rank there equals its generic rank. The duality formula gives \(\operatorname{length}(Q_{3,\mathrm{tors}})=1+\deg\mathcal E_3+\deg\mathcal E_{14}\). With \(\deg\mathcal E_3=0\) and \(\deg\mathcal E_{14}\le0\), this forces \(\deg\mathcal E_{14}=0\). The half-period reflection calculation identifies \(\deg\mathcal E_5=\deg\mathcal E_{14}\) at the generic level, so \(\delta_5=1\) there. As in residue three, the full minors of the integral base-degree-seventeen square-map constraints vanish modulo \(H_{36}\) over characteristic zero. Its leading coefficient three carries the vanishing to every admissible characteristic. The rank-one bound and the half-period injection give \(\delta_5=\delta_{14}=1\) universally.

### The universal order-eighteen table

Take \(E:y^2=x^3+x+28\) over \(\mathbb F_{29}\) with \(R=(1,1)\) and \(N=18\). The normalized recurrence has a scalar cycle product in residues zero through two and six through eight. A certificate uses eleven disjoint translation orbits in the quartic field defined by \(u^4+u+5\). Each \(q_i\) has a pole divisor of degree at most ten, since \(F_C/F_\alpha\) has degree at most two and doubling has degree four. Every entry of the matrix product lies in the space with poles bounded by the sum of these step pole divisors, of degree at most \(10N\). A scalar specialization yields zero for both off-diagonal entries and the difference of the diagonal entries. As cyclic shifts conjugate the product by invertible matrices, each zero extends to the full orbit. The eleven orbits give \(11N\) distinct zeros and hence an identically scalar product. In residues three through five, a regular nonscalar specialization rules out generic identity. With trace two the resulting ranks in the first half period are \((2,2,2,1,1,1,2,2,2)\). [Transport certificate](transport.py).

The proved formulas give \((0,0,0,1,1,1)\) in the first six residues for every doubled-order-eighteen target. The exact F29 fixture independently reproduces all six values. Duality and the degree bound force the first three bundles to be \(\mathcal O(-1)^2\) and their dual-paired bundles to be \(\mathcal O^2\). The rank-two half-period modification then gives \(\mathcal O\oplus\mathcal O(-1)\) in residues six through eleven. The three rank-one bundles with a nonzero initial defect are trivial, and half-period injection makes their partners trivial too. Consequently, writing \(n=18k+j\) with \(0\le j<18\), the defect is

| Residue \(j\) | 0–2 | 3–5 | 6–8 | 9–11 | 12–14 | 15–17 |
|---|---:|---:|---:|---:|---:|---:|
| Defect \(\delta_n\) | \(2k\) | \(k+1\) | \(2k+1\) | \(2k+1\) | \(k+1\) | \(2k+2\) |

This gives every slope-one row of the minimal Betti table for all admissible doubled-order-eighteen targets. [Exact square fixtures](extra-fixtures.csv) · [Square-map replay](replay.rs).


The same table holds for every rational target of doubled order eighteen over \(\mathbb F_{29}\) and \(\mathbb F_{31}\). The primitive order-thirty-six Tate factor gives 24 admissible parameter pairs over \(\mathbb F_{29}\) and 18 over \(\mathbb F_{31}\), agreeing with independent enumeration of nonsingular pointed short Weierstrass curves up to scaling. The square-map replay found one generator and one first syzygy in the middle degree of each of the 126 checks in base degrees eleven, fourteen and seventeen. The universal bundle bounds and half-period injection then give the displayed formula for all base degrees on these targets. To regenerate the inputs for the Rust checker, run `python3 order_thirty_six.py --fixtures 29 | /tmp/semaev-betti --square-sweep` with the executable compiled as above. [Fixture generator](order_thirty_six.py) · [Square-map replay](replay.rs).


### Simple regular rank jumps

The rank-jump argument has a form that does not require a pre-existing global invariant section. At a regular scalar fiber, use the complete local ring of the smooth level base together with one relative parameter for the difference point. This is a regular local ring and hence a unique factorization domain. With trace two and determinant one, the transport matrix minus identity has the form
\[
 \begin{pmatrix}a&b\\c&-a\end{pmatrix},\qquad a^2=-bc.
\]
Divide its entries by their common factor \(s\). In the resulting relation the two off-diagonal entries are coprime. Each is a square times a unit, since the order at every irreducible divisor in their product is even. If one off-diagonal entry is identically zero, the matrix has just one potentially nonzero entry and the common factor handles it directly.

Suppose that on the special conductor fiber the matrix vanishes at the chosen point and some entry has nonzero first derivative there. If the reduction of \(s\) were a unit there, the two square factors would both vanish at the point. Each off-diagonal entry would vanish to order at least two, and the diagonal would also vanish to order at least two by the relation. Therefore \(s\) has a zero there. Its reduction is a nonzero power series because there is a nonzero first derivative in the matrix. Weierstrass preparation gives a zero of \(s\) on the generic characteristic-zero fiber, as in the preceding order-eighteen proof. The rank jump is thus present on the generic level.

### The universal doubled-order-twenty-four table

Over \(\mathbb F_{37}\) take \(E:y^2=x^3+x+36\) and \(R=(4,17)\), with doubled order twenty-four. In the quadratic field \(z^2+33z+2=0\), the point \(B=(8+33z,31+4z)\) gives regular identity transport in residues four and five. In both cases the invariant derivative is nonzero. For residues seven and six the centers are the respective negatives of the centers for four and five, so the normalized recurrence weights coincide. The same simple rank jump occurs in all four residues. The normalizing scalar is one and does not change the identity or the vanishing order. [Simple rank-jump replay](order_twenty_four.py).

The nonzero derivative also shows that generic transport in each of these four residues is nonidentity. With trace two the generic rank is one. The lifted jump gives nonzero torsion in \(Q_j\) for \(j=4,5,6,7\), so duality and the nonpositive degree bounds force both \(\mathcal E_j\) and \(\mathcal E_{23-j}\) to be trivial. The eight initial defects are therefore one on the generic characteristic-zero level and at least one at every admissible target. Indeed the full-square rank-drop condition is closed, and all marked order-forty-eight points lift from the admissible characteristics by étaleness.

For residues five and six the rank-one bound is universal. The centers are \(\pm[11]\alpha\). At the origin the steps at \(i=11,13\) have simple poles and the only intervening step has index twelve. The product of their two leading off-diagonal matrices with the intervening matrix is nonzero because its lower-left entry is one. The origin block at indices \(-1,0,1\) has an invertible first-order coefficient as in the half-period calculation. All other steps are units. The full product has a genuine simple pole, so it is nonidentity at every admissible target. For residues four and seven the pole indices at the origin are nine and fifteen. There are five intervening finite steps, and their product has lower-left entry \((1-q_{11})^2-q_{12}\) since \(q_{11}=q_{13}\) at the origin. To see that this is always nonzero, move \(T=[12]\alpha\) to abscissa zero and scale \(x(\alpha)\) to one. Write the resulting curve as \(y^2=x(x^2+ax+b)\), and let \(x_i=x([i]\alpha)\). Translation by \(T\) gives \(x_{11}=b\), \(x_9=b/x_3\), and \(x_6^2=b\). The last equality follows since \([6]\alpha+T=-[6]\alpha\). Also \(b\ne0,1\). The first exclusion follows from nonsingularity. If \(b=1\), then \(x(\alpha+T)=x(\alpha)\), which contradicts the order of \(\alpha\).

At the origin \(q_{12}=1/x_9\) and
\[
 1-q_{11}=\frac{(1-x_9)(x_2-b)}{(x_2-1)(b-x_9)}.
\]
The denominator is nonzero by the orders of the marked multiples. Substituting the addition and doubling formulas, the resultant in \(a\) of the reduced integer numerators of
\[
 x_9(1-x_9)^2(x_2-b)^2-(x_2-1)^2(b-x_9)^2,\qquad x_6^2-b
\]
is exactly \(2^{216}b^{30}(b-1)^{324}\). All addition and doubling denominators here are units at order twenty-four. This resultant excludes a zero lower-left entry in every admissible characteristic. The same origin block argument therefore proves nonidentity in residues four and seven. All eight rank-one lines in the middle residue pairs are trivial at every target.

Residues zero through three have rank two and zero initial defects at every admissible target. The integral third determinant gives the last vanishing. The two-section upper dual bundles are trivial everywhere by semicontinuity and the rank bound. In each low rank-two residue and its dual the degree bounds force the respective splittings \(\mathcal O(-1)^2\) and \(\mathcal O^2\). The half-period modification gives \(\mathcal O\oplus\mathcal O(-1)\) for the two other partners. Together with the trivial middle lines this makes the table below universal.

At the larger doubled orders some low rank-two residues still require an initial defect check. Whenever the low bundle \(\mathcal E_j\) has a trivial rank-two dual bundle and its degree increases by one in the half-period modification, these bounds allow \(\delta_j=0\) or \(1\). A zero gives the generic splitting. If \(\delta_j=1\) and \(\delta_{j+N}=2\), then \(\mathcal E_j=\mathcal O\oplus\mathcal O(-2)\) and its half-period partner has the generic splitting. If \(\delta_j=1\) and \(\delta_{j+N}=3\), then \(\mathcal E_j=\mathcal O\oplus\mathcal O(-1)\) and its half-period partner is \(\mathcal O^2\).

The exact sweep of the primitive order-forty-eight Tate factor gives \(\delta_3=0\) at all 4,728 rational points in the 44 prime fields from 37 through 257. The replay regenerates the monic factor from the ordinate of \([24]R\). Its degree-eight companion in that numerator comes from the ordinate of \([8]R\), which cannot vanish at a target of order forty-eight. The replay checks the exact order of each rational fixture before evaluating \(M_3\). Run `python3 order_twenty_four.py --third-sweep PRIME ...` with the chosen characteristics. [Order-forty-eight sweep](order_twenty_four.py).

### An exact order-twenty-four check

Take \(E:y^2=x^3+x+36\) over \(\mathbb F_{37}\) and \(R=(4,17)\). The normalized recurrence certificate over the quartic field defined by \(u^4+u+2\) gives ranks \((2,2,2,2,1,1,1,1,2,2,2,2)\) in the first half period. The initial square defects in residues zero through seven are \((0,0,0,0,1,1,1,1)\). The paired-bundle bounds and half-period modification then give the full slope-one Betti table for this target, with each residue in the order-six formula repeated four times. Equivalently for \(n=24k+j\), \(0\le j<24\), the defects are

| Residue \(j\) | 0–3 | 4–7 | 8–11 | 12–15 | 16–19 | 20–23 |
|---|---:|---:|---:|---:|---:|---:|
| Defect \(\delta_n\) | \(2k\) | \(k+1\) | \(2k+1\) | \(2k+1\) | \(k+1\) | \(2k+2\) |

[Transport certificate](transport.py) · [Exact square fixtures](extra-fixtures.csv).


### Middle splittings at doubled order thirty

For \(N=2h\) with odd \(h\ge5\), the centers \(\pm[h-2]\alpha\) also force nonidentity at the origin. Their two simple-pole steps have three regular intervening steps. The lower-left entry of that intervening product is \(1-q_h\), with
\[
 q_h=\frac{x([h]\alpha)-x(\alpha)}{x([h]\alpha)-x(C)}.
\]
It is a unit and differs from one since \(x(C)\ne x(\alpha)\). Combining the two leading pole terms with the invertible first-order origin block gives a genuine simple pole. When \(h\) is even and \(h\ge4\), the corresponding argument for the pair of centers \(\pm[h-1]\alpha\) has one intervening step, whose lower-left entry is one. These calculations prove rank one in the stated central residues whenever the trace is two.

At doubled order thirty take \(E:y^2=x^3+x+7\) over \(\mathbb F_{53}\) with \(R=(0,22)\). The exact replay supplies one regular difference point over \(\mathbb F_{53^{30}}\) with identity transport and a nonzero invariant derivative in residues five, six and seven. Reversing the centers gives the same checks in residues nine and eight. The generic rank is one in all five cases. The simple-rank-jump argument proves triviality of the five lines and their five dual partners on the generic level. Thus all ten initial defects are at least one at every admissible doubled-order-thirty target by upper semicontinuity and level lifting. In characteristic five, the marked point implies ordinarity and the ordinary canonical lift carries its étale five-primary part. The origin pole calculations make the rank-one statement universal for residues six through eight and their dual partners twenty-one through twenty-three, so these six lines are trivial everywhere. [Simple rank-jump replay](order_thirty.py).


The remaining two transport ranks are also universally one. In residues five and nine the centers are \(\pm[11]\alpha\). The seven finite matrices between the two simple poles at the origin have lower-left entry
\[
 (1-q_{13}-q_{14})^2-q_{15}(1-q_{13})^2,
\]
since the five interior weights are symmetric about \(i=15\). Normalize \(x([15]\alpha)=0\), \(x(\alpha)=1\), and write \(E:y^2=x(x^2+ax+b)\). Put \(c=x([11]\alpha)=b/x_4\). Translation by the two-torsion point gives
\[
 q_{13}=\frac{(x_4^2-b)(b-x_2)}{(x_4-1)b(x_4-x_2)},\quad
 q_{14}=\frac{(x_2x_4-b)(b-1)}{(x_2-1)b(x_4-1)},\quad
 q_{15}=\frac1c .
\]
The denominators are units by the orders of the indicated multiples. Also \([5]\alpha\) has order six with third multiple \([15]\alpha\), so its abscissa satisfies \(x_5^4-6bx_5^2-4abx_5-3b^2=0\). Remove \(4ab+3b^2+6b-1\) from the reduced numerator of that condition and from the reduced numerator of the pole coefficient. This factor is a unit because its zero would give \(x_2=b=x([14]\alpha)\). Up to sign, the resultant of the two remaining numerators in \(a\) is \(2^{816}b^{64}(b-1)^{1184}\). The replay checks the resultants of the individual factors to verify the product. Because \(b\ne0,1\), the pole coefficient cannot vanish in any admissible characteristic. The first-order origin block then preserves a genuine simple pole in the full monodromy. Thus all ten middle lines at doubled order thirty are trivial for every admissible target. [Exact pole resultant replay](order_thirty.py).


### The residue-four rank and generic order-thirty table

At doubled order thirty, the normalized product in residue four is the identity for every admissible target. To prove this, write \(q_i=q_4(B-i\alpha)\), \(C=[9]\alpha\), and \(A(q)=\left(\begin{smallmatrix}-1&-q\\1&0\end{smallmatrix}\right)\). There are only two types of orbits at which poles can occur.

At the origin the two simple poles lie at indices nine and twenty-one, and the origin block at \(-1,0,1\) vanishes to order one. The first possible pole of the full product cancels if the path of regular steps from ten through twenty has zero lower-left entry, since the two pole terms are upper-right matrix units. The regular weights on this path are symmetric about index fifteen. The lower-left entry is the signed path continuant \(F_5^2-q_{15}F_4^2\), where \(F_5,F_4\) are the matching polynomials of the first five and first four vertices. This follows by separating the matchings that use the central edge from those that omit it. The exact computation verifies its vanishing.

At each odd half, given by \([2]B=\alpha\) up to translation by \(\langle\alpha\rangle\), the two adjacent pole pairs are at \(0,1\) and \(15,16\). Each adjacent product has at most a simple pole, since the two leading terms are upper-right matrix units. In the first intervening arc the weights at indices five and eleven vanish. With \(K\) the product of steps six through ten, the arc then vanishes if the first entry of \(K(-1,1)^{\mathsf T}\) is zero. The same condition applies to the other arc after translating by \([15]\alpha\). The replay verifies this condition for every odd half, so both arcs vanish to at least first order and the product is regular.

The identities are polynomial divisibilities in a normalized family. Move \(T=[15]\alpha\) to abscissa zero and scale \(x(\alpha)\) to one, giving \(E:y^2=x(x^2+ax+b)\). At an odd half set \(U=B-[8]\alpha\). Then \([2]U=T\), \(s=x(U)\) satisfies \(s^2=b\), and \(Y=y(U)y(\alpha)\) satisfies \(Y^2=b(a+2s)(1+a+b)\). The five regular weights use only \(U+[k]\alpha\) for \(k=2,1,0,-1,-2\). The level condition comes from \([5]\alpha\) of order six with third multiple \(T\). If \(v=x([5]\alpha)\), its equation is \(v^4-6bv^2-4abv-3b^2=0\). Dividing its reduced numerator by the excluded order-six factor gives the primitive level condition used by the checker. The checker clears the weight denominators and proves both path identities modulo that polynomial, including both ordinate coefficients in the odd-half condition. All denominators in the evaluation formulas are units for the indicated points. The identities therefore specialize in every admissible characteristic. [Exact path replay](order_thirty_rank_four.py).

The regular product on the complete curve \(E_B\) is constant. Cyclic shift conjugates it by \(A(q_4(B))\). Since the weight is nonconstant, the constant matrix commutes with two distinct step matrices, whose common centralizer consists of the scalars. Trace two and determinant one force the identity. The half-period and duality give the paired rank-two residues, completing the transport ranks at doubled order thirty.

On \(d=0\), the primitive order-sixty division factor is coprime to the singular factors and the four level factors occurring in the third and fourth determinants in characteristic 65537. The exact gcd check gives admissible order-sixty targets with \(\delta_3=\delta_4=0\). As at doubled order twenty-four, a lift and openness of full rank give the generic initial ranks. Thus the generic doubled-order-thirty table repeats each column of the order-six table five times. For \(n=30k+j\) it is
\[
\begin{array}{c|cccccc}
j&0\!-\!4&5\!-\!9&10\!-\!14&15\!-\!19&20\!-\!24&25\!-\!29\\
\delta_n&2k&k+1&2k+1&2k+1&k+1&2k+2.
\end{array}
\]
At special targets only residues four and nineteen can differ. The integral third determinant gives \(\delta_3=0\) everywhere. The upper dual bundle in residue twenty-five is trivial by semicontinuity and the rank bound. The initial square check in residue four and, when positive, the check in residue thirty-four distinguish the two possible rank-two changes described in the order-twenty-four section.


### Doubled order thirty-six

The residue-four and residue-five products have no poles. The origin check uses the same symmetric path formula as at order thirty, with center \((2j+1)\alpha\) and midpoint \([18]\alpha=T\). At an odd half the two pole pairs are at \(0,1\) and \(18,19\). The first intervening arc has zero weights at \(j+1\) and \(18-j\). The first entry of the intervening regular product applied to \((-1,1)^{\mathsf T}\) vanishes. Translating by \(T\) gives the same conclusion for the other arc.

For the exact odd-half calculation, normalize \(x(T)=0\), \(x(\alpha)=1\), and set \(U=B-[9]\alpha\). Then \([2]U=T+\alpha\) has abscissa \(b\) and ordinate \(-b\,y(\alpha)\). Writing \(s=x(U)\), the duplication formula gives
\[
 (s^2-b)^2=4bs(s^2+as+b),\qquad
 2b\,y(U)y(\alpha)=2s(s^2+as+b)-(3s^2+2as+b)(s-b).
\]
The replay uses the second equation to eliminate the ordinate and the first to reduce the arc product modulo a monic quartic. The level condition is \(x([9]\alpha)^2=b\), since \([9]\alpha\) has order four. Its reduced numerator is divided by the common lower-order factor coming from \(x([3]\alpha)^2=b\), which cannot hold at order thirty-six. Both remainders vanish modulo the remaining level polynomial. Thus the orders of the adjacent pole pairs are compensated by the two arc zeros. The same constancy and conjugation argument as at order thirty makes the product the identity in both residues. [Exact path checks](doubled_thirty_six.py).

The middle residues six through eleven have rank one. For eight and nine this follows from the universal central pole calculation. In residues six and seven the symmetric exterior path has nonzero lower-left coefficient. Its reduced numerator has a unit resultant with the normalized level equation after inverting \(6b(b-1)\). The replay checks each irreducible factor separately. The only resultant factors are powers of \(2,3,b,b-1\). The centers for eleven and ten are the negatives of those for six and seven, so their weights agree. In all six cases the origin block leaves a genuine pole and trace two gives rank one.

On \(y^2=x^3+x+14\) over \(\mathbb F_{61}\) at \(R=(10,29)\), a single regular conductor point gives simple scalar jumps in residues six, seven and eight. The reflected residues have the same jumps. The simple-jump argument then gives the six middle line splittings and their six dual splittings generically. Upper semicontinuity and prime-to-characteristic level lifting carry positivity to every admissible target. The rank-one bounds make all twelve lines universally trivial. [Middle ranks and simple jumps](doubled_thirty_six.py).

The same rational target has \(\delta_3=\delta_4=\delta_5=0\) in the exact square-map replay. This gives generic vanishing for those three defects, while the first three initial defects vanish universally. The generic table at doubled order thirty-six thus repeats each order-six column six times:
\[
\begin{array}{c|cccccc}
j&0\!-\!5&6\!-\!11&12\!-\!17&18\!-\!23&24\!-\!29&30\!-\!35\\
\delta_{36k+j}&2k&k+1&2k+1&2k+1&k+1&2k+2 .
\end{array}
\]
At special targets only residues \(4,5,22,23\) can differ. The integral determinant gives \(\delta_3=0\) everywhere. For \(j=4,5\) the dual bundle in residue \(35-j\) is trivial everywhere by semicontinuity and the rank-two bound. The half-period partner on that side is therefore fixed. The initial check in residue \(j\) and, when positive, the check in \(j+36\) distinguish the two possible rank-two changes described in the order-twenty-four section.


### Quadratic-field checks for the special-target gaps

Over \(\mathbb F_{p^2}\) for \(p=7,11,13,17,19,23,29,31\), the third determinant is nonzero at all 2,656 admissible points of the primitive order-forty-eight locus and all 2,272 admissible points of the primitive order-sixty locus. This extends the finite-field checks of the potential special residue-three jumps beyond prime-field rational targets. The replay also checks the fourth determinant on the order-sixty locus. For \(p=7,11,13,17,19\), it is nonzero at all 928 admissible points, so none of the possible special changes at doubled order thirty occurs at these targets.

For the quadratic replay, represent \(M\) as \(U+zV\) for \(z^2=\nu\) with \(\nu\) a nonsquare. Its restriction of scalars has block matrix
\[
  \begin{pmatrix}U&\nu V\\ V&U\end{pmatrix}
\]
over \(\mathbb F_p\). Its determinant is nonzero exactly when \(M\) is invertible over the quadratic field, so the test uses exact prime-field elimination. The executable enumerates roots of the monic primitive factors and checks each marked point's order by the group law. [Quadratic-field replay](quadratic_sweep.py).

### The fourth defect on four rational strata

The fourth determinant is nonzero at every rational marked Tate point in the following four strata.

| Prime field | Marked order | Doubled order \(N\) | Targets |
|---|---:|---:|---:|
| \(\mathbb F_{53}\) | 60 | 30 | 48 |
| \(\mathbb F_{61}\) | 72 | 36 | 48 |
| \(\mathbb F_{73}\) | 84 | 42 | 48 |
| \(\mathbb F_{83}\) | 96 | 48 | 80 |

The fourth initial defect is zero throughout these strata. Residue four has rank two by the pole proofs for each order. With \(h=N/2\), the defects at \(Nk+4, Nk+h-5, Nk+h+4, Nk+N-5\) are \(2k,2k+1,2k+1,2k+2\), respectively. At doubled order thirty these ranks settle the only remaining splittings, so the complete generic table holds at all 48 marked order-60 Tate targets over \(\mathbb F_{53}\). The replay selects exact-order points by the group law and evaluates the 222-row fourth square presentation. For example, run `python3 quadratic_sweep.py --prime-field --fourth-order 60 53`. [Prime-field determinant replay](quadratic_sweep.py)

The initial square map in base degree seventeen has full rank \(54\) at all 48 rational marked order-72 Tate points over \(\mathbb F_{61}\). Thus \(\delta_5=0\) throughout this rational stratum. With the fourth determinant check and the established transport ranks, this gives the complete doubled-order-thirty-six table over \(\mathbb F_{61}\). For \(n=36k+j\), the six consecutive blocks of six residues have defects \((2k,k+1,2k+1,2k+1,k+1,2k+2)\). Run `python3 initial_row_replay.py --sweep 61 72 17` to replay the remaining initial check. [Initial-rank replay](initial_row_replay.py)

The initial square maps in base degrees seventeen and twenty have full ranks \(54,63\) at all 48 rational marked order-84 Tate points over \(\mathbb F_{73}\). Thus the fourth, fifth and sixth initial defects vanish on this rational stratum. The previously established rank-two low residues and the universal middle lines now give the complete doubled-order-forty-two table there. The six consecutive blocks of seven residues have the same defect formulas as the six blocks at doubled order thirty-six. Repeat the initial checks with `python3 initial_row_replay.py --sweep 73 84 17 20`. [Initial-rank replay](initial_row_replay.py)

The initial square maps in base degrees seventeen, twenty and twenty-three have full ranks \(54,63,72\) at all 80 rational marked order-96 Tate points over \(\mathbb F_{83}\). Together with the fourth determinant check, this proves that the complete doubled-order-forty-eight generic table applies throughout this rational stratum. Its six consecutive blocks contain eight residues each. Run `python3 initial_row_replay.py --sweep 83 96 17 20 23` to replay the initial checks. [Initial-rank replay](initial_row_replay.py)


### Middle splittings at doubled order forty-two

Over \(\mathbb F_{73}\), take \(E:y^2=x^3+x+8\) and \(R=(4,21)\), for which \([2]R\) has order forty-two by the group law. In the field defined by \(z^{42}+z^7+5=0\), one regular difference point has identity transport and nonzero invariant derivative in residues seven, eight, nine and ten. The reflected centers give the same checks in residues thirteen, twelve and eleven. The normalized recurrence agrees with physical transport at this even level. The cusp replay checks all 220 cusp and residue pairs and gives trace two in every admissible characteristic. [Exact regular-fiber replay](order_forty_two_jump.py) · [Cusp replay](tate_trace.py).

The nonzero derivatives make the generic products nonidentity, so the middle residues seven through thirteen all have rank one on the generic level. The simple-rank-jump argument gives one point of conductor torsion in each residue and hence forces both that line and its dual partner to have degree zero. Therefore \(\delta_j\ge1\) on every admissible level fiber for \(7\le j\le13\) and \(28\le j\le34\), by upper semicontinuity and level lifting. In characteristic seven, use the ordinary canonical lift for the étale seven-primary part.

The central residues nine and eleven have centers \(\pm[19]\alpha\), two steps from the half-period \([21]\alpha\), so the central pole calculation gives rank one there at every admissible target. Residue ten has two-torsion center and the corresponding universal pole calculation gives rank one as well.

The two exterior calculations use the same origin block. Normalize \(T=[21]\alpha\) to \(x(T)=0\) and the marked point to \(x(\alpha)=1\), giving \(y^2=x(x^2+ax+b)\). Then \(x(P+T)=b/x(P)\) for the indicated finite nonzero abscissae. In residue \(j=7,8\), use the regular weights from \(2j+2\) through 20 and let \((u,v)^{\mathsf T}\) be their product applied to \((1,0)^{\mathsf T}\). The lower-left entry of the symmetric path between the two poles is proportional to \(u^2-q_{21}v^2\), as in the origin check at order thirty. All path denominators are units by the orders of the multiples involved. The excluded polynomial \(4ab+3b^2+6b-1\) would give \(x([2]\alpha)=b=x(\alpha+T)\), which is impossible at order forty-two. The level polynomial comes from the order-six abscissa equation for \([7]\alpha\) after removing this excluded factor.

After discarding that factor from the pole numerators, their resultants with the level polynomial in \(a\) are, up to sign, \(2^{4128}b^{312}(b-1)^{5504}\) in residue seven and \(2^{864}b^{68}(b-1)^{1152}\) in residue eight. The replay verifies the factor resultants separately. For the largest factor in residue seven, the degree bound in \(b\) is 4,608 and the replay computes 4,609 exact univariate integer resultants. It accounts for leading coefficient drops with the fixed-size Sylvester determinant. The nonzero resultant forces a genuine pole in each residue at every admissible target. The reflected centers give the same result for residues thirteen and twelve. [Exterior pole and scalar-fiber replay](order_forty_two_jump.py).

Thus all fourteen middle and dual lines of doubled order forty-two are universally trivial. For \(7\le j\le13\) and \(28\le j\le34\), the exact formula is \(\delta_{42k+j}=k+1\).

On the same characteristic-seventy-three fixture, the Koszul square maps in base degrees eleven, fourteen, seventeen and twenty have full ranks 36, 45, 54 and 63. The four initial defects \(\delta_3,\delta_4,\delta_5,\delta_6\) therefore vanish on a nonempty open of the characteristic-zero level curve by prime-to-characteristic lifting and openness of full rank. The remaining calculation for the generic table is the low-residue transport rank. [Four exact square-map fixtures](extra-fixtures.csv) · [Replay](replay.rs).


### Low residues at doubled order forty-two

For residues four, five and six the potential pole at the origin cancels. The reflected path between the two simple poles gives the same numerator as in the exterior calculation, and the primitive order-forty-two polynomial divides all three numerators over the integers. Run `python3 order_forty_two_jump.py --origin-only` to check these divisibilities.

At an odd half, take \([2]B=\alpha\) and set \(U=B-[11]\alpha\). Then \([2]U=T=[21]\alpha\). In the same normalized model, write \(s=x(U)\) and \(Y=y(U)y(\alpha)\). The duplication formula gives \(s^2=b\) and \(Y^2=b(a+2s)(1+a+b)\). For residue \(j\), the steps from \(j+2\) through \(20-j\) lie between two zero weights. Evaluate their regular product on \((-1,1)^{\mathsf T}\) using the abscissae of \(U+[11-i]\alpha\) and of their doubles. The two zero-weight matrices make the arc vanish if the resulting first coordinate vanishes. The other arc has the same vanishing after translation by \(T\). Each adjacent pole pair has at most a simple pole, so both arcs cancel the corresponding orders.

The exact odd-half replay clears denominators and works in the two-element basis \(1,Y\), reducing products by the ordinate equation. Reflection reverses the weights and sends \(Y\) to \(-Y\). Separate the path matching polynomial according to whether a matching uses the central edge. If \(u,v\) are the two consecutive values for the first half and \(n_0,d_0\) are the middle weight's numerator and denominator, the cleared expression is
\[
d_0\,u(Y)u(-Y)-n_0\,v(Y)v(-Y).
\]
The replay checks its divisibility by the primitive order-forty-two polynomial after substituting \(b=s^2\). The weight denominators are units at the indicated regular steps. The three verified vanishing identities remove the remaining poles in residues four, five and six. The transport product is constant on the complete curve and commutes with the nonconstant family of step matrices. Its trace two and determinant one force the identity. Reflection and half-period symmetry now give all ranks at every admissible doubled-order-forty-two target. [Odd-half replay](order_forty_two_odd.py).

The four initial square checks above give generic vanishing in residues three through six. Together with the universal vanishing in residues zero through two, the paired-bundle bounds give \(\mathcal E_j=\mathcal O(-1)^2\) and \(\mathcal E_{41-j}=\mathcal O^2\) for \(0\le j\le6\) on the generic characteristic-zero level. The half-period modification gives \(\mathcal O\oplus\mathcal O(-1)\) at their half-period partners. Combining these splittings with the trivial middle lines gives, for \(n=42k+j\), the generic table
\[
\begin{array}{c|cccccc}
j&0\!-\!6&7\!-\!13&14\!-\!20&21\!-\!27&28\!-\!34&35\!-\!41\\
\delta_n&2k&k+1&2k+1&2k+1&k+1&2k+2.
\end{array}
\]
Upper semicontinuity and the universal rank-two bound make the upper dual bundles trivial everywhere. The integral determinant gives \(\delta_3=0\) everywhere. Thus only residues \(4,5,6,25,26,27\) can differ at a special target. For each \(j=4,5,6\), the initial defect \(\delta_j\), and when positive the defect \(\delta_{j+42}\), distinguish the possible rank-two changes by the paired-residue and half-period formulas above.

The Tate replay also bounds the series precision of each transfer-product entry independently. For a suffix of the transfer product, keep the least possible valuation from each row to the diagonal entry contributing to the final trace. A step with normalized denominator and numerator orders \(d_i,n_i\) updates suffix costs \((u,v)\) to \((d_i+\min(u,v),n_i+u)\). Terms above the target trace precision minus this cost cannot contribute to the trace. This gives the limits for the forward products. Sixty exact polynomial transfer controls matched the corresponding uniformly truncated traces. The complete order-twelve, order-eighteen and order-twenty-four cusp checks also passed. [Trace replay](tate_trace.py).

### First transport certificates at doubled order forty-eight

Normalize the half-period point \(T=[24]\alpha\) by \(x(T)=0\) and the marked point by \(x(\alpha)=1\), giving \(y^2=x(x^2+ax+b)\). The primitive level polynomial comes from \(x([12]\alpha)^2=b\) after removing the common factor from \(x([4]\alpha)^2=b\). Its bidegree in \(a,b\) is \((64,128)\). The excluded condition would give \([8]\alpha=T\), which is impossible at doubled order forty-eight.

In residue seven, the symmetric origin path gives zero modulo this level polynomial. At an odd half, choose \([2]B=\alpha\) and \(U=B-[12]\alpha\), so \([2]U=T+\alpha\). The abscissa \(s=x(U)\) satisfies the same monic quartic as in the order-thirty-six check. Reflection takes \(U\) to \(\alpha-U=U+T\), inducing \(s\mapsto b/s\) and reversing the path weights. Write \(f,g\) for the successive signed continuants on one half and use a bar for reflection. Splitting the full path at its middle vertex gives, after a common denominator is cleared,
\[
f\bar g+g\bar f+g\bar g.
\]
The replay checks that this expression vanishes modulo the quartic and the primitive level polynomial. Together with the origin calculation this removes every possible pole in residue seven. The transport product is constant and scalar by cyclic conjugation. Its determinant is one, and the unit Tate cusp gives the positive sign. Prime-to-level lifting specializes the identity at every admissible target. Thus residues seven, sixteen, thirty-one and forty have rank two. [Exact pole replay](order_forty_eight.py)

For the middle residues, use \(E:y^2=x^3+x+18\) over \(\mathbb F_{83}\) and \(R=(7,6)\), whose double has order forty-eight. One regular difference point over the field defined by \(z^{24}+z^2+2\) has identity transport and nonzero derivative in each of residues eight through eleven. This supplies the four simple-jump witnesses for their reflected and dual pairs. At the same target the square maps in base degrees fourteen, seventeen, twenty and twenty-three have full ranks 45, 54, 63 and 72, so the corresponding initial defects vanish on a nonempty characteristic-zero open of the level. [Scalar-fiber replay](order_forty_eight.py) · [Initial square fixtures](extra-fixtures.csv)


In residues nine and ten, the origin pole numerators are nonzero at every admissible level point. After the unit parameter factor \(b\) is removed, their resultants with the primitive level polynomial are, up to sign,
\[
2^{3328}b^{260}(b-1)^{4444},
\qquad
2^{1024}b^{84}(b-1)^{1368},
\]
respectively. These formulas follow from exact interpolation of the individual factor resultants, or direct exact computation for the linear factors. The normalization has \(b\ne0,1\), so these are genuine poles. They rule out scalar transport in the two residues and their companions fourteen and thirteen. [Middle pole replay](order_forty_eight.py)


The fourth square check gives \(\delta_7=0\) on the generic characteristic-zero level. The rank-two paired-degree bound then makes \(\mathcal E_7=\mathcal O(-1)^2\) and \(\mathcal E_{40}=\mathcal O^2\) there. The half-period construction gives \(\mathcal O\oplus\mathcal O(-1)\) for \(\mathcal E_{16}\) and \(\mathcal E_{31}\). Thus the generic defects in residues \(7,16,31,40\) at index \(48k+j\) are \(2k,2k+1,2k+1,2k+2\), respectively. Both exact cancellations also hold in residue six. For this larger odd-half calculation, the replay separates the reduced quartic expression into its four coefficients in \(s\) and checks each quotient by the level polynomial in \(a,b\). The transport identity follows by the same scalar argument. Since the base-degree-twenty square map has full rank, the generic defects in residues \(6,17,30,41\) at index \(48k+j\) are \(2k,2k+1,2k+1,2k+2\), respectively.

### Torsion factors of near-center pole numerators

Let \(N=2h\) with \(h\) even, and place the center at \([h-d]\alpha\) for \(d=2m+1\in\{1,3,5,7\}\). Assume \(h>\max(2,6m)\). Write \(T=[h]\alpha\) and normalize \(x(T)=0\), \(x(\alpha)=1\). The \(d-1\) steps on one half of the origin path use offsets \(d-1,\ldots,1\). Their abscissae are \(b/x([i]\alpha)\) and \(x([2i]\alpha)\), and the center has abscissa \(b/x([d]\alpha)\). Thus the pole numerator depends only on \(d\) and the normalized curve, and the calculation can be reused across levels.

The replay factors this numerator over the integers. Apart from \(b\), every irreducible factor divides a numerator of one of the following equations:
\[
x([3k]\alpha)^2=b\quad(1\le k\le m),\qquad
x([m+1]\alpha)=x([m]\alpha)\quad(m>0).
\]
For \(d=3\) it also uses \(x([2]\alpha)=b\). The integer content has only the prime factors two and three. The first equation forces \([6k]\alpha=T\), since translation by \(T\) sends a nonzero abscissa \(x\) to \(b/x\). The second forces \([2m+1]\alpha=O\), and the extra equation forces the marked point to have order at most six. These are excluded by \(h>\max(2,6m)\). The regular arc weights are units: the indices at the doubled abscissae are even and the center index is odd, and the undoubled indices occur strictly between the center and \(T\). Thus the pole numerator survives every admissible specialization.

At doubled order forty-eight the four distances give residues eight through eleven, and reflection gives twelve through fifteen. This proves a genuine pole in all eight residues. At any of these levels where the trace is two, the nonidentity transport has a one-dimensional fixed space. [Exact torsion-factor replay](even_middle.py)


### Trace and middle splittings at doubled order forty-eight

The complete winding computation for residues four, five, eight, nine, ten and eleven passed 150 exact cusp checks in four shards of sizes \(42,36,36,36\). The trace formulas already proved for residues zero through three and the identity calculations in residues six and seven complete the first half up to reflection. Half-period and dual symmetry then give trace two in every residue, at every admissible target. One can repeat a shard with `python3 tate_trace.py 48 --shard 0 --shards 4 --residues 4 5 8 9 10 11`. The verifier packs the cyclotomic series into integer polynomials and tracks the common integer scalars removed during the transfer product. [Exact cusp replay](tate_trace.py)

The eight middle residues have genuine poles and hence rank one by the trace calculation. The four simple scalar jumps on the characteristic-eighty-three fixture lift to the generic characteristic-zero level. The paired-degree bound makes the middle lines and their duals trivial there. Upper semicontinuity and prime-to-level lifting then give triviality on every admissible fiber by the universal rank-one bound. Thus \(\delta_{48k+j}=k+1\) for \(8\le j\le15\) and \(32\le j\le39\). The low-residue pole calculations give the remaining transport ranks.

The same characteristic-eighty-three fixture gives a direct check in the middle residue eight at base degree 26. Its row-degree-32 component has dimension 27. The square multiplication into row degree 33 has rank 80 out of 81, giving one minimal generator and one first syzygy in that degree, as predicted by \(\delta_8=1\). [Middle square fixture](extra-fixtures.csv) · [Replay](replay.rs)


The low-residue cancellation can also be checked by integer interpolation. First replace abscissae past the quarter period by the two-torsion translate \(x([24-i]\alpha)=b/x([i]\alpha)\). This reduces the integer multiples needed for the weights to indices at most twelve. The center becomes \(x([2j+1]\alpha)\). The continuant uses the numerator and denominator of each weight as polynomial entries, so the sampled arithmetic requires no division by an evaluated weight.

Assign weights \((2,1,2)\) to \((s,a,b)\). The level equation is monic in \(b\) with leading term \(b^{128}\) and weighted degree 256. The odd-half quartic is monic in \(s\) with leading term \(s^4\) and weighted degree eight. Reducing by either equation preserves the weight bound. The continuant has weight at most the sum of the maximum numerator or denominator weights at each step. The origin expression doubles that bound and adds the weight of the final ratio. The odd-half expression doubles the bound and adds at most six from reflecting and clearing \(s^3\). Thus every coefficient in the normal form in \(s,b\) has \(a\)-degree bounded by the resulting weight. Checking one more integer specialization than this bound proves the polynomial identity. At a fixed \(a\), the replay uses only univariate arithmetic modulo the degree-128 polynomial in \(b\), with at most four coefficients in \(s\).

For residue four the origin and odd-half degree bounds are 4,496 and 2,182. For residue five they are 4,624 and 2,206. The four paths passed the exact controls \(a=0,1,2,3\). The full interpolation uses one more value than the bound for each path. At each specialization the replay can divide the two continuants by their common integer content, since both cancellation expressions scale quadratically with that common scalar. The script supports separate shards and selected controls. For example, `python3 order_forty_eight_interpolate.py odd 5 --values 0 1 2 3` repeats the odd-half control. [Bounded exact replay](order_forty_eight_interpolate.py)

The same grid can use a single prime power. For radii \(r_s,r_b\ge1\), give each coefficient of \(s^i a^j b^k\) the absolute weight \(r_s^i r_b^k\). Choose the radii so that the norm of the lower terms of each monic relation is at most the norm of its leading term. For these equations \(r_s=262144\) and \(r_b=32768\) suffice. Each reduction and each removal of terms weakly decreases this norm. One continuant step increases the norm by at most the sum of the numerator and denominator norms. Because \(r_b\le r_s^2\), reflection and clearing \(s^3\) contribute at most \(r_s^3\). These estimates bound the absolute value of each coefficient of the final remainder. For residue five the bounds are below \(2^{34780}\) for the origin and \(2^{16696}\) for the odd half.

The option `--prime-power` chooses a prime above the interpolation degree and raises it to a power whose modulus exceeds twice the coefficient bound. The grid is a consecutive interval of integers, so every difference between distinct sample points is smaller than the prime. The Vandermonde determinant is a unit modulo the prime power. If the full grid vanishes, every remainder coefficient is divisible by the modulus and hence zero over the integers. [Prime-power replay](order_forty_eight_interpolate.py)

A second exact option uses the same bound on the sum of the absolute values of the coefficients of any remainder polynomial in \(a\). For a nonzero integer polynomial its Mahler measure is at most that sum, by Jensen's formula on the unit circle. Its leading coefficient has absolute value at least one, and each distinct checked integer root contributes a factor \(\max(1,|a|)\) to the Mahler measure. Once the product of these factors exceeds the bound, every remainder polynomial must be zero. The option `--root-bits 40` uses large exact sample points and `--prefix` includes the initial points from the consecutive grid. In residue five, after including the first 800 origin points and 300 odd-half points, the certificate requires 726 and 374 additional exact evaluations, respectively. The origin identities passed all 700 consecutive and 724 large-root checks in residue four, and all 800 consecutive and 726 large-root checks in residue five. Their root products have 33,869 and 34,804 bits, respectively. The odd-half identity in residue four passed all 400 consecutive and 352 large-root checks, for a 16,564-bit product. All three root products exceed the respective coefficient bounds.

At residue four both possible pole coefficients therefore vanish over the integers. The constant-product and unit-cusp argument used for residue seven then gives identity transport at every admissible target. Dual and half-period symmetry give rank two in residues \(4,19,28,43\). The characteristic-eighty-three square check gives \(\delta_4=0\) on the generic level. Therefore the defects in these four residues are respectively \(2k,2k+1,2k+1,2k+2\) at \(48k+j\). Reproduce the origin and odd-half checks with `python3 order_forty_eight_interpolate.py origin 4 --root-bits 40 --prefix 700` and `python3 order_forty_eight_interpolate.py odd 4 --root-bits 40 --prefix 400`. The odd-half certificate in residue five passed all 300 consecutive and 374 large-root evaluations, with a 16,699-bit product above the bound \(2^{16696}\). Together with the origin cancellation, this gives rank two in residues \(5,18,29,42\). [Root-product replay](order_forty_eight_interpolate.py) · [Audited grids](order_forty_eight_certificates.csv)


### The generic doubled-order-forty-eight table

The low residues zero through seven and their three symmetry partners have rank two. The initial square fixtures give \(\delta_4=\delta_5=\delta_6=\delta_7=0\) at the characteristic-eighty-three point. The first four initial defects vanish universally. Thus the eight low residue bundles generically split as \(\mathcal O(-1)^2\), their upper duals as \(\mathcal O^2\), and both half-period partners as \(\mathcal O\oplus\mathcal O(-1)\). The sixteen middle and dual lines are universally trivial.

For \(n=48k+j\) the resulting generic defects are

| Residue \(j\) | 0–7 | 8–15 | 16–23 | 24–31 | 32–39 | 40–47 |
|---|---:|---:|---:|---:|---:|---:|
| Defect \(\delta_n\) | \(2k\) | \(k+1\) | \(2k+1\) | \(2k+1\) | \(k+1\) | \(2k+2\) |

The upper dual bundles are trivial everywhere by semicontinuity and the rank bound. Thus the only possible differences from the generic table are in residues four through seven and their half-period partners twenty-eight through thirty-one. In each low residue \(j\), an initial square check determines whether \(\delta_j=0\) or one. For a positive initial defect, a value of two at index \(j+48\) gives \(\mathcal E_j=\mathcal O\oplus\mathcal O(-2)\) with the usual splitting in residue \(j+24\). A value of three gives \(\mathcal E_j=\mathcal O\oplus\mathcal O(-1)\) and \(\mathcal E_{j+24}=\mathcal O^2\).


For the slope-one class \(r=3n\), the minimal resolution on the generic level is therefore
\[
0\longrightarrow S(-4n-2)^{3n}\oplus S(-4n-1)^{\delta_n}
 \longrightarrow S(-4n)^{3n+3}\oplus S(-4n-1)^{\delta_n}
 \longrightarrow M\longrightarrow0 .
\]

The fourth initial defect vanishes at all 1,664 doubled-order-forty-eight targets enumerated over \(\mathbb F_{13^2}\), \(\mathbb F_{17^2}\), \(\mathbb F_{19^2}\) and \(\mathbb F_{29^2}\). The respective counts are 128, 384, 384 and 768. The replay enumerates the nonsingular Tate parameters and uses the group law to select marked points of exact order 96. It evaluates the 222-row fourth square presentation by restriction of scalars. Run `python3 quadratic_sweep.py --fourth-order-96 13 17 19 29` to repeat these finite checks. [Quadratic special-target replay](quadratic_sweep.py)

### A low-residue control at doubled order fifty-four

Over \(\mathbb F_{107}\), take \(E:y^2=x^3+x\) and \(R=(2,44)\). The curve has 108 rational points, and \(R\) has exact order 108. The exact square maps in base degrees fourteen, seventeen, twenty, twenty-three and twenty-six have full ranks 45, 54, 63, 72 and 81, so \(\delta_j=0\) for \(4\le j\le8\) on this fixture. Prime-to-characteristic lifting and openness give generic vanishing of all five initial defects on the characteristic-zero order-fifty-four level. [Fixture](extra-fixtures.csv) · [Replay](replay.rs)


At doubled order fifty-four the four winding shards each passed 70 checks in residues four through thirteen. The general results for residues zero through three and the even-order reflection and half-period symmetries cover the other residues. The physical trace is two at every admissible target. Run `python3 tate_trace.py 54 --shards 4 --shard I --residues 4 5 6 7 8 9 10 11 12 13` for each shard index. [Order-fifty-four trace replay](tate_trace.py)


The same characteristic-107 fixture has a regular scalar pencil point with nonzero derivative in residues nine through thirteen. Its coordinates are \((58,2-z)\) over the field defined by \(z^2+103z+2\). Reflection gives the witnesses for residues fourteen through seventeen. The simple-jump lifting argument makes all nine middle and nine dual line bundles trivial at the generic characteristic-zero level, and upper semicontinuity gives positive initial defects at every admissible target in these residues. The universal central pole calculations apply to the two-torsion center in residue thirteen and its neighboring centers in residues twelve and fourteen. These three ranks are one everywhere. [Scalar-fiber replay](order_fifty_four.py)

The remaining origin paths have distances four, six and eight from the half-period. Normalize \(x([27]\alpha)=0\) and \(x(\alpha)=1\). The primitive level equation of bidegree \((81,162)\) comes from the order-six abscissa equation for \([9]\alpha\). The continuant numerators factor over the integers, and every factor has a resultant against the level equation of the form \(\pm c b^u(b-1)^v\).

| Degree in \(a\) | \(c\) | \(u\) | \(v\) |
|---:|---:|---:|---:|
| 1, factor \(4ab+3b^2+6b-1\) | \(2^{162}3\) | 27 | 216 |
| 1, factor \(4a-b^2+6b+3\) | \(2^{162}\) | 0 | 216 |
| 4 | \(2^{648}\) | 54 | 864 |
| 9 | \(2^{1458}3^9\) | 117 | 1,944 |
| 24 | \(2^{3888}\) | 314 | 5,184 |
| 48 | \(2^{7776}\) | 634 | 10,368 |

To prove these resultants, use the Newton polygons in \(a\) of each factor and of the level equation. A resultant is the product of the two leading-coefficient powers and the differences of all paired roots. The order of each difference is at least the smaller of its two root orders, including the case where one root is identically zero. At \(b=0\) the resulting lower bounds are the displayed values of \(u\). At \(b=1\), first substitute \(b=(1+t)^2\) and \(a=x-2(1+t)\). Translation in \(a\) preserves the resultant and the substitution for \(b\) preserves order at \(b=1\). This gives the displayed lower bounds \(v\). At infinity the coefficient orders are negatives of their degrees in \(b\). The root bounds give an upper bound of \(u+v\) on the degree. These constraints determine the resultant up to a scalar, and exact evaluation at \(b=2\) gives its absolute value. The degree-nine and degree-twenty-four resultants also passed independent integer interpolation.

The resultant factors are units on the admissible chart. Thus the exterior origin poles survive every admissible specialization, and trace two makes these transport ranks one. The scalar-fiber argument now gives
\[
  \delta_{54k+j}=k+1
  \qquad (9\le j\le17\text{ or }36\le j\le44)
\]
at every admissible target. Run `python3 order_fifty_four.py --middle-poles 4 6 8` for the exact bounds and resultant values. [Middle-pole replay](order_fifty_four.py)

The odd-half cancellation also holds in residue eight. Use \(U=B-[14]\alpha\) for \([2]B=\alpha\), so \([2]U=[27]\alpha=T\). The same equations for \(s=x(U)\) and \(Y=y(U)y(\alpha)\) used at order forty-two apply. The cleared odd-half path expression is divisible over the integers by the primitive order-fifty-four polynomial after substituting \(b=s^2\). Run `python3 order_fifty_four.py --direct --odd 8` to replay the division. The origin cancellation is a separate condition for rank two in this residue. [Odd-half replay](order_forty_two_odd.py) · [Order-fifty-four entry point](order_fifty_four.py)

For the origin expression, the replay also supports exact interpolation in \(a\). Give \(a,b\) weights one and two. The leading term \(-3b^{162}\) of the level has weight 324, which bounds the weights of all other terms. Thus reducing a polynomial in \(b\) modulo the level preserves the weight bound. The origin continuant has weight at most the sum of the maximum numerator or denominator weights at its steps. The final pole expression has at most twice that bound plus the maximum endpoint weight. In residue eight this is 3,256, so 3,257 distinct rational values of \(a\) suffice. For each integer sample, the substitution \(b=t/3\) and a common power of three in each numerator–denominator pair give a monic integral reduction in \(t\). Each cleared pair has the same scalar, so the identity can be checked after dividing the two continuant values by their common integer content at each step. The rational remainder passed 16 exact controls up to \(a=2000\). The full grid can be run with `python3 order_fifty_four.py --origin-grid 8`. [Origin interpolation replay](order_fifty_four.py)

The addition formula gives a smaller certificate. For \(P=[j+1]\alpha\) and \(Q=[j]\alpha\), the identity
\[
x(P+Q)x(P-Q)=\left(\frac{x(P)x(Q)-b}{x(P)-x(Q)}\right)^2
\]
follows by multiplying the two abscissa addition formulas on \(y^2=x(x^2+ax+b)\). Since \(x(P-Q)=1\), the fraction is a square root \(r=n_r/d_r\) of the center abscissa. The denominator is a unit at an admissible center because \([j+1]\alpha\ne\pm[j]\alpha\). The endpoint ratio at the origin is the reciprocal of the center, so the quadratic cancellation follows from either signed linear identity \(n_r u\pm d_r v=0\) for the two path values \(u,v\). In residue eight the minus sign passes the exact controls and the degree bound falls to 1,722. The split replay computes from both ends of the path and takes the resulting dot product modulo the level. Run `python3 order_fifty_four.py --origin 8 --root-sign=-1` for the split replay, or `python3 order_fifty_four.py --origin-grid 8 --root-sign=-1` for the smaller exact grid. [Linear origin replay](order_fifty_four.py)

All 1,723 exact rational values of \(a\) from \(-861\) to \(861\) give zero for the minus-sign remainder in residue eight. Since the leading coefficient of the level in \(b\) is \(-3\), the resulting divisibility holds in \(\mathbb Z[1/3,a,b]\) and specializes at every admissible target. At the origin the two poles are at steps seventeen and thirty-seven. The intervening regular path is symmetric about step twenty-seven, giving the origin expression verified by the linear identity. The other arc contains the vanishing origin block as at order forty-two. Together with odd-half cancellation, this removes all possible poles of the transport. Constancy on the complete difference curve, cyclic conjugation, and trace two give the identity. Half-period and dual symmetry give rank two in residues \(8,18,35,45\) everywhere. [Origin replay](order_fifty_four.py) · [Odd-half replay](order_forty_two_odd.py)

The full-rank square map over \(\mathbb F_{107}\) gives generic \(\delta_8=0\). The paired-degree and half-period arguments then give generic defects \(2k,2k+1,2k+1,2k+2\) in residues \(8,18,35,45\), respectively, at index \(54k+j\). The formulas in residues eighteen and forty-five hold everywhere by semicontinuity, the rank bound, and the length-one half-period modification. In the two other residues, the same two square checks as at order forty-eight locate any special splitting. [Initial square fixture](extra-fixtures.csv)

The other odd-half identities have a bounded interpolation replay. Give \(a,s\) weight one and \(Y\) weight \(5/2\). Replacing \(Y^2\) by \(s^2(a+2s)(1+a+s^2)\) preserves the weight bound. The primitive order-fifty-four level after substituting \(b=s^2\) has weight 324 and leading term \(-3s^{324}\), so univariate reduction in \(s\) also preserves the bound. At each regular step, add the largest weight among the two terms of the numerator and the two terms of the denominator. The final norm doubles that bound and adds the maximum weight of the two middle coefficients. This gives degree at most 2,118 in \(a\) for the residue-seven remainder. Six exact rational samples passed. The full proof uses 2,119 distinct samples. The same replay passed four controls in doubled-order-forty-two residue six, whose odd-half identity was verified by direct division. Run `python3 order_fifty_four.py --odd-grid 7` for the full grid. [Odd-half interpolation replay](order_forty_two_odd.py)

Substituting the cubic equation into the addition formula gives, with \(x=x(P)\) and \(\rho=y(P)/y(\alpha)\),
\[
x(U+P)=\frac{s(x^2+2(a+s)x+b)-2\rho Y}{(x-s)^2}.
\]
Thus the weight construction clears only one power of the denominator of \(\rho\). For the interpolation calculation, use \(s=t/3\) and \(Z=27Y\). The rescaled level is monic in \(t\), and the equation for \(Z^2\) has integer coefficients because the degree in \(s\) of \(Y^2\) is five. A common power of three clears both parts of each numerator and denominator pair. This permits exact integral univariate reductions and removal of common integer contents from the two continuant values. Eight controls in residue seven passed with this rescaling, including \(a=100,500\). The rational bounds in residues six, five and four are 3,154, 3,208 and 3,312, respectively, and six controls passed in each. [Integral odd-half replay](order_forty_two_odd.py)

The integral grid adds both products in a continuant step before reducing modulo the monic level. For each quadratic-basis product, the mixed part is obtained by multiplying the sums of the two coefficients, then subtracting the two diagonal products. This uses six products of input coefficients, followed by one multiplication by the ordinate square and one reduction per output coefficient. The fused replay passed eight exact controls in order-fifty-four residue six and four in the already proved order-forty-two residue six. [Fused odd-half replay](order_forty_two_odd.py)

The two grids can also cancel known factors before evaluating any sample. Write the current continuant state as \((F,fH)\). At a step with numerator \(n\) and denominator \(d\), let \(g\) be a polynomial common divisor of \(d\) and \(f\), and set
\[
  F'=-(d/g)F-n(f/g)H,\qquad H'=F,\qquad f'=d/g.
\]
Then \((F',f'H')\) is the ordinary next state divided by \(g\), so a vanishing condition for the scaled state proves the original identity. At an odd half take a scalar common divisor of the two ordinate coefficients of each of \(d\) and \(f\). Include the last factor \(f\) in the linear origin condition and its norm in the odd-half condition. Bounding the two entries separately lowers the linear origin bounds in residues eight and seven to 1,472 and 2,296, and the odd-half bound in residue seven to 1,958. [Origin replay](order_fifty_four.py) · [Odd-half replay](order_forty_two_odd.py)

Both residue-seven identities now follow by checking coprimality of the removed factors with the specialized levels. For the odd half, the unshortened rational and integer calculations supply 1,980 distinct exact samples. At 1,979 of them the removed factors are coprime to the specialized level modulo 65537. The nonconstant divisors of the primitive level retain positive degree at this prime because its leading coefficient in \(s\) is \(-3\). Thus coprimality also holds over the rationals, and these samples give zero for the shortened remainder. They exceed its degree bound of 1,958. The complete unshortened grid also passed, using the central interval \([-530,530]\) from the rational run and the 1,058 exterior samples from the integer run.

For the minus-sign origin identity, 2,451 of 2,452 distinct exact rational samples transfer by the same coprimality check modulo 65537. The leading coefficient in \(b\) is again \(-3\), and 2,297 samples suffice for the shortened remainder. All 2,607 samples for the unshortened bound also passed, using the central interval \([-1150,1150]\) and the 306 exterior values from \(-1303\) to \(-1151\) and from 1151 to 1303. The two origin poles lie at steps fifteen and thirty-nine, with the checked symmetric path centered at step twenty-seven. The other arc contains the vanishing origin block. Thus both possible pole coefficients cancel. Constancy, cyclic conjugation and trace two give identity transport. The other rank-two residues are nineteen, thirty-four and forty-six by half-period and dual symmetry. [Shortened origin replay](order_fifty_four.py) · [Shortened odd-half replay](order_forty_two_odd.py)

The exact characteristic-107 square map gives generic \(\delta_7=0\). In residues \(7,19,34,46\) the generic defects at index \(54k+j\) are \(2k,2k+1,2k+1,2k+2\), respectively. The formulas in residues nineteen and forty-six hold everywhere by the same semicontinuity and half-period argument as for residue eight. The two square checks at indices seven and sixty-one distinguish any special splitting in the other two residues. [Initial square fixture](extra-fixtures.csv)

The shortened minus-sign origin remainder for residue five has degree at most 3,036 in \(a\). The first 3,000 signed samples and the final 37 samples, replayed separately, cover every integer in \([-1518,1518]\). All have zero remainder, which proves the divisibility over \(\mathbb Z[1/3,a,b]\) and the origin cancellation in every admissible characteristic. The odd-half cancellation in residue five remains open. Run `python3 order_fifty_four.py --origin-grid 5 --root-sign=-1` to repeat the proof. In residue four the same construction gives degree at most 2,980 and passed exact controls at \(a=-2,-1,0,1,2,3\). [Signed origin replay](order_fifty_four.py)

The origin checker can also certify an identity in an individual admissible characteristic. It evaluates the monic remainder in \(b\) at values of \(a\) in a finite extension of the prime field. The coefficients lie in the prime field, so vanishing at one point proves vanishing at all its Frobenius conjugates. Once the checked orbits contain more distinct roots than the degree bound in \(a\), the remainder is zero on the geometric level in that characteristic. Use `--characteristic P` with `--origin-grid` to run this check. [Extension-field interpolation](order_fifty_four.py)

The fourth initial defect vanishes at all 360 doubled-order-fifty-four targets in the Tate chart over \(\mathbb F_{11^2}\) and \(\mathbb F_{23^2}\), with 72 and 288 targets respectively. This sweep selects marked points of exact order 108 by the group law and evaluates the 222-row fourth square presentation. Row and column powers of \(b\) can be removed before evaluation because \(b\) is a unit at every enumerated target. Run `python3 quadratic_sweep.py --fourth-order 108 11 23` to replay the calculation. [Quadratic sweep](quadratic_sweep.py)

### The complete rational order-fifty-four table over \(\mathbb F_{107}\)

Both types of pole coefficient vanish in residues four through eight at all 162 rational marked order-108 Tate targets over \(\mathbb F_{107}\). The finite replay computes the continuants from the short Weierstrass group law. For a regular step at \(P\) and center \(C=[2j+1]\alpha\), the weight is
\[
 \frac{(x(P)-x(\alpha))(x(2P)-x(C))}
 {(x(P)-x(C))(x(2P)-x(\alpha))}.
\]
The ratios are invariant under the affine change of abscissa from the normalized chart. At the origin the replay checks the two continuant coordinates against the central weight \((x(T)-x(\alpha))/(x(T)-x(C))\) at \(T=[27]\alpha=(t,0)\). At the odd half it computes the full regular arc for each of the four halves of \(\alpha\). They are the translates of \(R\) by the two-torsion subgroup. Factoring the short Weierstrass cubic by \(x-t\) leaves a quadratic, so all four halves are defined over \(\mathbb F_{107^2}\). The existing origin block and even-half checks cover the other arcs. Hence the transport is regular and constant on the complete difference curve. Cyclic conjugation and trace two give identity transport. Run `python3 order_fifty_four_finite.py 107` to check these field identities. [Finite transport replay](order_fifty_four_finite.py)

All five low initial defects vanish at these 162 points. The remainder-rank replay verifies the full ranks in base degrees 14, 17, 20, 23 and 26. Together with the first four universal low residues, the middle-line formula, and the half-period and dual symmetries, this gives the exact table for every \(n=54k+j\) on the rational Tate stratum.

| Residue \(j\) | 0–8 | 9–17 | 18–26 | 27–35 | 36–44 | 45–53 |
|---|---:|---:|---:|---:|---:|---:|
| Defect \(\delta_n\) | \(2k\) | \(k+1\) | \(2k+1\) | \(2k+1\) | \(k+1\) | \(2k+2\) |

Run `python3 initial_row_replay.py --sweep 107 108 14 17 20 23 26` to repeat the rank checks. [Prime-field rank sweep](initial_row_replay.py)

### No slope-one defect at doubled orders fifty-five through fifty-nine

The exact Tate calculation passes all 756 cusp and residue checks at doubled order fifty-five, covering windings zero through twenty-seven and residues one through twenty-seven. The squared normalized trace is one. By the trace and lifting argument, physical trace squared is one at every admissible target of this order. With determinant one and characteristic greater than three, the physical trace cannot be two, so the fixed space is zero. Every slope-one defect vanishes. Run `python3 tate_trace.py 55 --progress` to repeat the exact calculation. [Order-fifty-five trace replay](tate_trace.py)

All 377 exact checks at doubled order fifty-six pass in the 29 windings and 13 residue representatives. The residue-zero formula and the even-order symmetries cover every residue. The squared normalized trace is again one, so the same argument excludes every slope-one defect at this order. Run `python3 tate_trace.py 56 --progress` to repeat the calculation. [Order-fifty-six trace replay](tate_trace.py)

All 812 exact checks at doubled order fifty-seven pass in the 29 windings and 28 residue representatives. The squared normalized trace is four. The unit-cusp sign makes the physical trace \(-2\), so determinant one again forces a zero fixed space at every admissible target. Run `python3 tate_trace.py 57 --progress` to repeat the calculation. [Order-fifty-seven trace replay](tate_trace.py)

All 420 exact checks at doubled order fifty-eight pass in the 30 windings and 14 residue representatives. The residue-zero formula and the symmetries cover every residue. The squared normalized trace is one and the slope-one defects vanish throughout the level. Run `python3 tate_trace.py 58 --progress` to replay the calculation. [Order-fifty-eight trace replay](tate_trace.py)

All 870 exact checks at doubled order fifty-nine pass in the 30 windings and 29 residue representatives. The squared normalized trace is one. The same argument excludes every slope-one defect at that order. Run `python3 tate_trace.py 59 --progress` to replay the calculation. [Order-fifty-nine trace replay](tate_trace.py)

### Trace and generic middle splittings at doubled order sixty

All 434 exact checks at doubled order sixty pass in the 31 windings and 14 residue representatives. The squared normalized trace is four, and the unit cusp has positive physical trace. Thus the physical trace is two at every admissible doubled-order-sixty target. [Order-sixty trace replay](tate_trace.py)

On \(E:y^2=x^3+x\) over \(\mathbb F_{239}\) with \(R=(3,204)\), take the regular difference point \((18,172z)\) over \(z^2=7\). Transport is the identity there with nonzero derivative in each of residues ten through fourteen. The nonzero derivative gives nonscalar transport over the generic pencil and persists on a characteristic-zero lift. The simple scalar jumps and the paired-degree bound make the middle and dual lines generically trivial. The established origin poles at distances one, three, five and seven from the half-period make these ranks one in residues eleven through eighteen and forty-one through forty-eight. [Scalar-fiber replay](order_sixty.py) · [Near-center poles](even_middle.py)

For the distance-nine pole, normalize \(x([30]\alpha)=0\) and \(x(\alpha)=1\). The primitive level of bidegree \((96,192)\) comes from \(x([15]\alpha)^2=b\) after removing the lower levels selected by the same condition at \([3]\alpha\) and \([5]\alpha\). These removed conditions are excluded by exact order sixty. Apart from two degree-nine factors in \(a\), the origin numerator has only \(b\) and factors covered by the small-order predicates for the even half-period, with the additional predicate \(x([2]\alpha)=b\). The latter would force \([2]\alpha=\pm(\alpha+[30]\alpha)\), which exact order sixty excludes.

For the two degree-nine factors, the respective resultants in \(a\) are
\[
\pm 2^{1728}b^{137}(b-1)^{2304},\qquad
\pm 2^{1728}b^{151}(b-1)^{2304}.
\]
The same Newton-polygon bounds used at order fifty-four give orders at least 137 and 151 at \(b=0\), order at least 2,304 at \(b=1\) after centering, and degree at most 2,441 and 2,455 at infinity. Exact evaluation at \(b=2\) determines the scalar powers of two. Both resultants are units on the admissible chart. Thus the pole survives every admissible specialization and the trace gives rank one in the outer residues as well. Semicontinuity under the characteristic-zero lifts then makes all the middle and dual lines trivial. In particular \(\delta_{60k+j}=k+1\) at every admissible target for \(10\le j\le19\) and \(40\le j\le49\). Run `python3 order_sixty.py --outer-pole` to replay the exact factor and resultant calculations. [Distance-nine replay](order_sixty.py)

Over \(\mathbb F_{113}\), the point \((14,66)\) on \(y^2=x^3+x+16\) has exact order 120. The square maps in base degrees 14, 17, 20, 23, 26 and 29 have full ranks 45, 54, 63, 72, 81 and 90. The six initial defects therefore vanish on the generic characteristic-zero order-sixty level by prime-to-characteristic lifting and openness. [Initial rank replay](order_sixty.py)

The even half-period interpolation now also applies at order sixty. The monic level has degree 192 in \(b\) and weight 384, so the reductions by the level and the odd-half quartic preserve the weight bounds. In residue nine the degree bound is 4,486 for the quadratic origin expression, 1,980 for its signed linear version, and 1,562 for the odd-half expression. Six exact controls passed for each, with the minus sign for the origin. Four exact controls also passed in the previously certified order-forty-eight residue seven after parameterizing the half-period. [Order-sixty interpolation replay](order_sixty.py)

For the signed origin and the integral odd-half replays, choose a radius for the monic reduction variable large enough that the norm of the lower terms of the level is at most that of the leading term. The norm is the sum of absolute coefficient values with each power of the reduction variable weighted by that radius. For an ordinate basis, also choose an ordinate radius whose square bounds the norm of its defining ordinate square. Reduction is then norm nonincreasing. The product of the maximum row bounds of the transfer matrices bounds the path, and the endpoint weights bound the coefficient sums of the final remainder. The root-product argument above applies to these integer polynomials in \(a\). At doubled order sixty in residue nine, the signed origin bound is below \(2^{32144}\) and the odd-half bound is below \(2^{13410}\). With 300 small samples and larger samples of 40 bits, the complete root-product grids take 1,061 and 592 exact values, respectively. [Signed origin replay](order_fifty_four.py) · [Even half-period replay](order_forty_eight_interpolate.py)

The signed origin identity in residue nine passed all 1,061 exact evaluations. The absolute root product has 32,179 bits and exceeds the coefficient bound. The remainder therefore vanishes modulo the monic level over the integers, so the origin pole cancels in every admissible characteristic. Repeat the certificate with `python3 order_sixty.py --origin-grid 9 --root-sign=-1 --root-bits 40 --prefix 300`. [Order-sixty origin entry point](order_sixty.py)

The odd-half identity in residue nine passed all 592 exact evaluations. Its 13,419-bit root product exceeds the coefficient bound, proving zero remainder modulo the monic level and the odd-half quartic over the integers. Together the two identities remove the possible poles of the cycle product. Constancy, cyclic conjugation, and trace two give identity transport, and half-period and dual symmetry give rank two in residues \(9,20,39,50\) at every admissible target. Repeat the odd-half certificate with `python3 order_sixty.py --odd-grid 9 --root-bits 40 --prefix 300`. [Order-sixty odd-half entry point](order_sixty.py)

The full initial square rank in characteristic \(113\) gives \(\delta_9=0\) at the generic level. The paired-bundle and half-period formulas then give defects \(2k,2k+1,2k+1,2k+2\), respectively, in these four residues at \(n=60k+j\). The formulas in residues \(20,50\) hold at every admissible target by semicontinuity and the rank-two bound. The square checks at indices \(9\) and \(69\) distinguish any special splitting in residues \(9,39\). [Initial rank replay](order_sixty.py)

In residue eight the signed origin and odd-half remainders both vanish at the four integral controls \(a=0,1,2,3\). Their degree bounds are 3,012 and 2,682, respectively. The same entry point replays these checks with `--origin-grid 8 --root-sign=-1 --values 0 1 2 3` and `--odd-grid 8 --values 0 1 2 3`. [Order-sixty control replay](order_sixty.py)

### Rational order-sixty transport in three characteristics

Both pole coefficients vanish in residues four through nine at all rational marked order-120 Tate targets over \(\mathbb F_{113}\), \(\mathbb F_{127}\), and \(\mathbb F_{239}\). The respective counts are 192, 128, and 720. The finite replay runs the same regular-arc formula with half period thirty, and forms the four halves of \(\alpha\) over a quadratic extension by translating \(R\) by the two-torsion subgroup. Together with the universal ranks in residues zero through three and the middle-line calculation, this determines all transport ranks on these rational strata. The initial square maps determine the remaining splitting data there. Repeat the pole checks with `python3 order_fifty_four_finite.py PRIME --order 60` for each prime. [Finite transport replay](order_fifty_four_finite.py)

The initial square maps in base degrees 14, 17 and 20 have full ranks 45, 54 and 63, respectively, at all 192 rational marked order-120 Tate points over \(\mathbb F_{113}\). Hence \(\delta_j=0\) for \(j=4,5,6\) throughout this rational stratum. Their transport has rank two, so the paired splitting and half-period formulas give the following defects for every \(k\ge 0\) and each \(j=4,5,6\).

| Index \(n\) | \(60k+j\) | \(60k+29-j\) | \(60k+30+j\) | \(60k+59-j\) |
|---|---:|---:|---:|---:|
| Defect \(\delta_n\) | \(2k\) | \(2k+1\) | \(2k+1\) | \(2k+2\) |

Run `python3 initial_row_replay.py --sweep 113 120 14 17 20` to repeat the exhaustive rank checks. [Initial-rank replay](initial_row_replay.py)

The initial-rank sweep orders the marked parameters lexicographically by \((b,d)\). A worker can verify a contiguous zero-based interval with `--window START COUNT`. For instance, `python3 initial_row_replay.py --sweep 113 120 23 26 29 --window 175 17` checks those three bases on the last 17 marked targets. An entire stratum requires coverage of every index at each requested base. [Windowed rank replay](initial_row_replay.py)

The fourth square presentation is also nonsingular at all 128 rational order-120 points over \(\mathbb F_{127}\) and all 720 over \(\mathbb F_{239}\). Since the rational transport already has rank two, the residue-four formula and its three symmetry partners in the table apply over both fields. Run `python3 quadratic_sweep.py --prime-field --fourth-order 120 127 239` to replay the determinant checks. [Prime-field determinant replay](quadratic_sweep.py)

### No slope-one defect at doubled order sixty-one

All 930 exact checks pass in the 31 windings and 30 residue representatives. The squared normalized trace is one, which excludes slope-one defects at all admissible targets of doubled order sixty-one. Run `python3 tate_trace.py 61 --progress` for the exact replay. [Trace replay](tate_trace.py)
