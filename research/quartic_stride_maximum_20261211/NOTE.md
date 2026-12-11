# Choosing one stride on a smooth plane quartic

**Theorem.** Use the [frozen model](MODEL.md) with the signed point-sum representation. For $m$ public stride multipliers, constant success requires expected cold work

$$
\Omega\!\left(\max\left\{r^{1/6},\ \min\left\{r^{5/18},\frac{r^{1/3}}{m^{1/4}}\right\}\right\}\right).
$$

In particular the exponent is **5/18 at $m=\Theta(r^{1/6})$**, a gap of $1/36$ above the fourth root. The same exponent holds through $m=O(r^{2/9})$. The guarantee stays strictly above $1/4$ for $m=O(r^\alpha)$ with fixed $\alpha<1/3$. These are guarantees of this estimate, with no claim of optimality. [pcc:unverified]

| Menu exponent | Previous count over all strides | Geometric maximum |
| ---: | ---: | ---: |
| 1/9 | 5/18 | 5/18 |
| 1/6 | 1/4 | 5/18 |
| 2/9 | 2/9 | 5/18 |
| 1/4 | 5/24 | 13/48 |
| 1/3 | 1/6 | 1/4 |

The proof averages over the input generator once. It is uniform over allowed curves, fixed bases, public menus and adaptive policies. It gives no guarantee for each exceptional generator. The [abstract obstruction](OBSTRUCTION.md) explains why an arbitrary assignment of triple labels can retain the full linear penalty even after taking the maximum. The [finite checks](CHECKS.md) exercise the counts independently.

## Model and first linkage

Take any smooth plane quartic $C$ over a prime field of size $p$, with rational origin $P_0$ and full Jacobian group $J$ of prime order $r$. Work along any unbounded such family. The Weil bounds give $N=\#C(\mathbf F_p)=\Theta(p)$ and $r=\Theta(p^3)$. Identify rational points with their distinct classes $[P-P_0]$ and denote the image by $P$. Let $F\subset P$ include zero and have size $B=O(\sqrt p)$. The base, representation conventions and public menu $U\subset\mathbf F_r^\times$ are jointly fixed independently of the input generator $G$ and target.

Use the [L2 rules](https://github.com/isogeny-labs/crypto/blob/8a72f285699d3f7522d0e5450cbada3a036fb9d3/research/quartic_linked_bounds_20261211/L2/MODEL.md). A walk may retain all past data and choose extra charged lines before it starts. It chooses $u\in U$ and a paid length before drawing its start $X$, each possible value of which has conditional probability at most $1/(r-1)$ given the history and input. Positions are $X+i uG$. A trial admits at most one triple containing a base point. A linked row requires each off-base entry to be root-connected before insertion. Success requires such a row. Within a walk there are no new line queries. Each earlier admitted triple introduces at most two off-base labels. Each earlier line introduces at most four labels.

In particular the target can be any nontrivial multiple of $G$. The base, menu and representation map may depend on independent public coins. Condition on them throughout. No source of free graph labels is allowed. A walk ends at the first link, the planned length or truncation. An early voluntary restart pays for the entire reserved prefix. Each base entry, line and trial costs at least one unit.

For geometric rows every ordered triple denotes at most $s=O(1)$ classes from a fixed list of at most $s$ signed sums with offsets,
$\sigma_1 x+\sigma_2 y+\sigma_3 z+b$, where $\sigma_i=\pm1$. Coordinate reordering and filtering are allowed. This covers both the ordinary divisor interpretation with canonical offset and the signed complement. Work with all possible representations, even those the collector discards.

Let $S_z$ be the set of classes with a triple containing $z\in P\setminus F$ and some base point. For each group displacement $h$ define

$$
 C_*(h)=\sum_{z\notin F}|S_z\cap(S_z-h)|,\quad
 H_u(g)=\sum_{d=1}^{W-1}C_*(dug),\quad
 M(g)=\max_{u\in U}H_u(g).
$$

Here and below the sum over $z$ is restricted to $P\setminus F$. For an integer horizon $1\le W<r/2$, condition on a reached walk and all earlier history. Its initial dictionary, including disconnected components, has size at most $B+4W$. At most $A_W=3sB(B+4W)^2$ classes have a triple supported there with a base entry. If a first link has an entry outside the dictionary, it must share that entry with an earlier admission in the same walk. This forces two positions in one $S_z$.

For a planned prefix clipped to length $n$ by the remaining budget, there are at most $nA_W$ starts giving the first kind of hit. In a pair at lag $d$, an earlier index and earlier value determine the start. Summing over earlier indices and lags gives at most $nH_u(g)$ additional starts. Use $nM(g)$ uniformly over the policy's choice, made before observing the start. Completed prefixes pay their full lengths. The last clipped prefix fits in the remaining work, so the sum of clipped lengths on every path up to the first link is at most $W$. Taking conditional expectations at successive starts gives

$$
 \Pr(\text{success by }W\mid G=g)\le
 \frac{W}{r-1}\left(A_W+M(g)\right). \tag{1}
$$

Setup, failed queries, graph maintenance, descent, elimination on the actual surviving rows and columns, retries and certification all enter cold work. The bound uses only the charges for lines and trials and nonnegativity of all other costs. Even free elimination cannot invalidate it.

## Geometric inputs to the second moment

**Unique nonzero differences.** Two equal differences of point classes give two linearly equivalent effective divisors of degree two after cross addition. If the divisors differed, they would give a pencil of degree at most two. The canonical embedding of a smooth plane quartic excludes hyperellipticity, and genus three excludes a degree-one map. Equivalently, the two points, counted with multiplicity, impose two independent conditions on canonical lines, so Riemann–Roch gives exactly one section of the degree-two divisor. Equality of the divisors and a nonzero difference force identical ordered pairs. Thus with counting measure, the additive energy of every base is

$$
 E(F)=\sum_h |F\cap(F-h)|^2=B^2+B(B-1).
$$

**Character sums.** For every nontrivial complex character $\chi$ of $J$,

$$
 \left|\sum_{x\in P}\chi(x)\right|\le 4\sqrt p. \tag{2}
$$

Here is a derivation from Riemann–Roch and the Weil theorem for curves. Define $L_\chi(t)$ by summing $\chi([D-\deg(D)P_0])t^{\deg D}$ over rational effective divisors. For degrees at least five the size of every rational linear system of that degree is the same by Riemann–Roch. The origin identifies its degree component with $J$, so the coefficient vanishes for nontrivial $\chi$. Thus $L_\chi$ is a polynomial of degree at most four with constant term one.

Pull the Lang isogeny $\mathrm{Fr}_p-1$ of the Jacobian back along the Abel–Jacobi map of $C$. This is a finite étale cover $Y$ with group $J$. Above a closed point $Q$ of degree $d$, Frobenius to the power $d$ acts on the fibre by translation by the orbit sum $[Q-dP_0]$, by telescoping the Lang equation. Diagonalizing that translation on the regular representation gives the Euler product identity
$Z_Y(t)=Z_C(t)\prod_{\chi\ne1}L_\chi(t)$.
Using inverse Frobenius only permutes the characters. Each geometric component of $Y$ maps onto $C$, and the fibre at $P_0$ consists entirely of rational points. Hence each component is defined over the ground field. If there were several components, $Z_Y$ would have a pole of order greater than one at $1/p$, incompatible with the displayed product. Consequently the two zeta functions have identical denominators. By the Weil theorem every reciprocal root of the nontrivial factors has modulus $\sqrt p$. Their linear coefficients give (2). This argument uses the standard zeta theorem for smooth projective curves and the Lang isogeny, without an equidistribution assumption about the base.

## From a point sum to the maximum

Use $\widehat f(\chi)=\sum_x f(x)\overline{\chi(x)}$. Let $R=1_F*1_P$ be the **multiplicity** function of sums. For any function $f$ let $K_f(h)=\sum_x f(x)\overline{f(x+h)}$. By Parseval and (2),

$$
 \sum_h |K_R(h)|^2
 =\frac1r\sum_\chi |\widehat{1_F}(\chi)|^4 |\widehat{1_P}(\chi)|^4
 \le \frac{(BN)^4}{r}+256p^2(2B^2-B)=:E_0=O(r). \tag{3}
$$

For each $z$, cover $1_{S_z}$ pointwise by the sum $R_z$ of at most $t=6s$ multiplicity functions. Each function fixes the positions of $z$ and the chosen base entry, then allows every base point and every curve point as the two remaining entries. It is a translate of a convolution of independently reflected or unreflected $1_F,1_P$. This includes repeated points. Every summand has Fourier magnitude $|\widehat{1_F}|\,|\widehat{1_P}|$. The triangle inequality bounds the Fourier magnitude of **the majorant** by $t$ times that product. For the indicator use nonnegativity in physical space, $0\le K_{1_{S_z}}(h)\le K_{R_z}(h)$. No Fourier monotonicity of indicators is needed. Equation (3) and the triangle inequality for the Euclidean norm give

$$
 \sum_h C_*(h)^2 \le (N-B)^2 t^4 E_0=O(N^2r). \tag{4}
$$

For each fixed multiplier, Cauchy–Schwarz over lags and the permutation $g\mapsto dug$ on nonzero generators give $\sum_{g\ne0}H_u(g)^2\le(W-1)^2\sum_{h\ne0} C_*(h)^2$. Since the square of a maximum is bounded by the sum of the squares, (4) implies

$$
 \frac{1}{r-1}\sum_{g\ne0} M(g)
 \le (W-1)(N-B)t^2\sqrt{\frac{mE_0}{r-1}}
 =O(WN\sqrt m). \tag{5}
$$

There is no independence premise between strides, lags or adaptive choices. For the uniform nonzero input law this bounds the needed mean directly. For the alternative L2 law discard the special three-point draws at cost $O(1/p)$ once per input. Indeed there are at most $24(p^2+p+1)$ ordered special triples, since a special degree-three divisor lies in a canonical line section. Each nonspecial class has at most six ordered triples by Riemann–Roch. Conditioning on rejection of zero leaves at least $N^3-24(p^2+p+1)-6$ draws. The remaining subprobability has atom mass $O(1/r)$, so (5) still applies up to an absolute constant.

## Work exponent and scope

Combining (1) and (5) gives

$$
 P_W\le O\!\left(p^{-1}+\frac{WB(B+4W)^2}{r}
              +\frac{W^2\sqrt m}{r^{2/3}}\right).
$$

A first admission alone also gives $P_W\le 3sWBN^2/(r-1)=O(W/r^{1/6})$. For any fixed eventual success probability at least $\eta>0$, choose $W$ to be the integer part of a sufficiently small constant times the scale in the theorem. When the minimum there is below $r^{1/6}$ use the admission estimate. Otherwise $WB(B+4W)^2$ is bounded by a constant times $WB^3+BW^3$, and the direct and pair terms can both be made smaller than $\eta/4$ in total for large inputs by reducing the constant. Thus $P_W<\eta/2$. At least $\eta/2$ probability mass spends more than $W$, giving the expected-work claim.

At $m=O(r^{1/6})$ and $W$ a small constant times $r^{5/18}$, the averaged regular pair term is $O(r^{-1/36})$. Markov's inequality puts the generator mass on which this term exceeds any fixed positive threshold at $O_\eta(r^{-1/36}+p^{-1})$. This qualification is per fixed curve, base and public menu. The generator stays fixed across all restarts. The estimate addresses a necessary first-link event. It leaves other recovery criteria, post-start stride selection and unrestricted algorithms open.
