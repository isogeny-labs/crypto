# Minimal graded generators of three-summand Semaev certificates

**Standing** The degree bounds and the injectivity at slopes zero and one half are proved below. The remaining ranks are verified on synthetic fixtures. [pcc:unverified]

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

Thus the numerator gives the entire Betti table when \(r=3n-2\) and \(h=0\). In other half-slope cases and in the zero-slope class, the only possible simultaneous terms left are at degree \(a+2\). For \(r=3n\), the only such degree is \(a+1\). A simultaneous term means that both a minimal generator and a first syzygy occur in that degree.

## Exact rank replay

The checker uses the same norm construction and elimination as the Hilbert replay. It reconstructs the free-column kernel bases and checks each vector against the original coefficient equations. Then it multiplies each basis vector by the three section coordinates and eliminates those products in the next homogeneous degree. By the resolution window this determines the minimal generator and first syzygy degrees on every supplied fixture. The CSV covers 78 degrees across 20 synthetic cases. Every measured multiplication map has maximal rank, and every observed Betti table is given by the positive and negative coefficients of the Hilbert numerator. An all-target proof remains open in the three degree windows identified above. [Replay](replay.csv) · [Source](replay.rs).

    rustc --edition 2021 -C opt-level=3 -C overflow-checks=yes -D warnings replay.rs -o /tmp/semaev-betti
    /tmp/semaev-betti > /tmp/semaev-betti.csv
    diff -u replay.csv /tmp/semaev-betti.csv

![Exact Betti counts over F5 at base degree 15 for two doubled-target orders.](betti.svg)
