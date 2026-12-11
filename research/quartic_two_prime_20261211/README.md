# Two prime orders remove the quadratic sign choice

**Result.** Put $P=R^{1/3}$ and $D=\log R$. For all sufficiently large $R$, the [L8 family](https://github.com/isogeny-labs/crypto/blob/aa2026b73867915348cfce37a2408ecad1f1c78c/research/quartic_weil_family_20261211/README.md) contains at least
$$
T_R\gg P^4/D^3=R^{4/3}/(\log R)^3
$$
distinct field and Frobenius-polynomial pairs with **both** $F(1)$ and $F(-1)$ prime in $[R,2R)$. In particular there are at least this many distinct field and Jacobian polynomial pairs of smooth plane quartics of prime order over the ground field, regardless of the descent sign. The construction is existential at the curve step. [pcc:unverified]

Among **all distinct realized field and plane-quartic Jacobian polynomial pairs** of full prime order in this block, the fraction at the exceptional orders of [PR #7841](https://github.com/isogeny-labs/crypto/blob/081330d80600fe92021db9722835f6e230e4fcda/research/quartic_prime_blocks_20261211/README.md) is $O(R^{-1/12}(\log R)^3)$. This is a counting result for distinct pairs. It does not assign equal weights to curve equations or geometric isomorphism classes.

The new analytic step is an [averaged estimate for individual primes](DISTRIBUTION.md). It uses Theorem 1.1(ii) of [Matomäki, Radziwiłł, Shao, Tao and Teräväinen, arXiv:2411.05770v2](https://arxiv.org/abs/2411.05770v2) and a frequency-counting argument. No hypothesis on the independence of the two prime events or on the distribution of quadratic signs is needed. The result is an unconditional mathematical argument submitted for review, without formal certification. See the [protocol](MODEL.md), [checks](CHECKS.md) and [transcript](finite.txt).

## 1. Arithmetic of the signs

For each prime $p$ with $5R/4\le p^3\le7R/4$ put
$$
B=p^3+1,\quad A=p^2+1,\quad h_0=p(p+1)/2,\quad
C=\lfloor p^{3/2}/8\rfloor,\quad H=2C+1,\quad Q=4(p+1).
$$
Write
$$
F(T)=T^6+aT^5+bT^4+cT^3+pbT^2+p^2aT+p^3.
$$
Use every integer $r$ in the closed interval $p^3+[1/32,3/32]p^{5/2}$. Primality will be imposed by counting. Round $(r-B-h_0)/A$ to the nearest even $a$, with ties downward. The integers giving a particular $a$ are $r=B+aA+x$ with
$$
h_0-A < x \le h_0+A
$$
intersected with the translated order window. This fixes the boundary convention without double counting. For sufficiently large $p$ every such $a$ satisfies $0<a\le\sqrt p/8$, since the unrounded value is between $\sqrt p/32-O(1)$ and $3\sqrt p/32+O(1)$. Keep that inequality explicitly at finite fields.

Partition this integer $x$ interval from its left end into complete bins $J$ of length $H$, discarding the final incomplete bin. For $x,y$ in the same bin consider
$$
r=B+aA+x,\qquad t=B-aA+y.
$$
Both are in the interior $[1.1R,1.9R]$ for large $R$ since each differs from $p^3$ by $O(p^{5/2})$. Take primes $r,t$ with $r+t\equiv 2B\bmod Q$. Set
$$
b=(x+y)/(2(p+1)),\qquad c=(x-y)/2.
$$
Then $b$ is even, $x,y$ are odd, and $x+y$ is divisible by four, so $c$ is odd. The bin width gives $|c|\le C$. The midpoint $(x+y)/2$ lies in the rounding interval, hence $-p/2<b<3p/2$, within the L8 bounds. Direct substitution gives $F(1)=r$, $F(-1)=t$. Finally reject $p\mid c$. We are counting a subset of the full family, so there is no need to recover the discarded boundary bins or pairs in different bins for a lower bound.

**Residues.** Every prime divisor of $Q$ divides $2B$, using $p+1\mid p^3+1$. Thus $u\mapsto 2B-u$ permutes the reduced residue classes of $Q$ and is an involution. For each such $u$ any prime in $B+aA+J$ in class $u$ can be matched with every prime in $B-aA+J$ in class $2B-u$. This is an exact Cartesian product. For a fixed first order the other candidates differ by steps of $Q$ in an interval of length $H$. The forbidden congruence $y\equiv x\bmod p$ removes at most one since $(p,Q)=1$ and $H<pQ$. The same holds reversing the signs. Thus there is no hidden loss of a positive fraction from the ordinarity test at the asymptotic scale.

**Disjointness.** The positive intervals for a given $p$ are disjoint by rounding. The negative intervals are also disjoint, since changing $a$ by two translates the full half-open interval of length $2A$ by $-2A$. The signs are separated by $p^3$ for large $p$ because $a\ge2$ and $-p^2/2-O(p)\le x,y\le3p^2/2+O(p)$. Each counted pair determines its bin and $a,b,c$ uniquely. Distinct fields count separately.

## 2. A sufficient discrepancy bound, and why it holds

There are $\asymp P/D$ prime fields in the specified range by the prime number theorem. For each field the original interval has length $p^{5/2}/16$, cut into $O(\sqrt p)$ rounding intervals. Less than $H$ integers per interval are lost, or $O(p^2)$ altogether. Hence the number of complete bins is $\asymp P$ per field, uniformly.

Index cells $i$ by $(p,a,J,u)$ for reduced $u\bmod Q$. Let $f_i$ and $g_i$ be the sums of log primes on the two sides in the paired residues just specified. Set
$$
\mu_i=H/\varphi(Q),\qquad
M=\sum_i\mu_i^2=\sum_{p,a,J}H^2/\varphi(Q)\gg P^4/D,\qquad
V=\sum_i \big((f_i-\mu_i)^2+(g_i-\mu_i)^2\big).
$$
The lower bound uses $\varphi(Q)\le Q\asymp P$ and $H\asymp P^{3/2}$. These statistics require only marginal prime counts. Expanding the dot product and applying Cauchy–Schwarz gives
$$
\sum_i f_i g_i\ \ge\ M-\sqrt{2MV}-V/2. \tag{1}
$$
In fact the two linear errors have sum at most $\sqrt{2MV}$ in magnitude and the last inner product costs at most $V/2$.

A sufficient marginal criterion is $V\le\kappa M$ for any fixed $\kappa<6-4\sqrt2$, the positive threshold from $1-\sqrt{2\kappa}-\kappa/2>0$. This is a threshold of inequality (1), with no necessity claim. More generally if $\rho=1-\sqrt{2V/M}-V/(2M)>0$, (1) gives at least $\rho M/\log^2(2R)$ ordered prime pairs before testing ordinarity. A crude bound on all rejects is $O(P^{7/2}/D)$, at most one per first prime and even fewer than the number of first integers. Thus $\rho/(P^{-1/4}D^3)\to\infty$ already suffices for $T_R/R^{5/4}\to\infty$. Equal total masses alone cannot work: two vectors supported on disjoint halves may each have the desired total and zero dot product.

**Unconditional estimate.** Apply the [distribution proposition](DISTRIBUTION.md) to the two collections of intervals separately, using $q_p=Q$. They have the required lengths, interior location and distance from $p^3$, with no overlap within either collection at one field. Permuting the negative residues leaves its squared error unchanged. Hence $V\ll_{B_0}P^4 D^{-B_0}$ for every fixed $B_0>0$. In particular $V=o(M)$. The log weights in each paired product are at most $\log^2(2R)$, so
$$
T_R\ge \frac{(1-o(1))M}{\log^2(2R)}-O(P^{7/2}/D)\gg P^4/D^3.
$$
The prime theorem for the entire first interval in L8 would not give this result alone. It supplies neither paired residue overlap nor short-interval concentration.

There is a fieldwise refinement. For each field $M_p\gg P^3$. For any fixed $A_0>0$, all but $O_{A_0}(P D^{-A_0})$ fields satisfy $V_p\le M_p/10$ by taking $B_0$ sufficiently large. For each of these fields the same argument gives $\gg P^3/D^2$ pairs even after subtracting $O(P^{5/2})$ possible rejects. This quantifier is over the specified interior field range.

## 3. From pairs to genuine plane-quartic Jacobians

We use the [L8 construction](https://github.com/isogeny-labs/crypto/blob/aa2026b73867915348cfce37a2408ecad1f1c78c/research/quartic_weil_family_20261211/README.md) and its [geometric proof](https://github.com/isogeny-labs/crypto/blob/aa2026b73867915348cfce37a2408ecad1f1c78c/research/quartic_weil_family_20261211/DESCENT.md). Here is the hypothesis check.

* The box on $a,b,c$ makes the real cubic $z^3+az^2+(b-3p)z+c-2pa$ alternate in sign at $-2\sqrt p,-\sqrt p,\sqrt p,2\sqrt p$. Hence $F$ is a Weil polynomial. The odd middle coefficient and even $a,b$ give the irreducible reduction $\Phi_9$ modulo two. Excluding $p\mid c$ gives the ordinary slopes. Honda–Tate realizes a simple ordinary threefold. Nonzero $a$ and the inert prime two give absolute simplicity by the trace argument of L8.
* Howe's odd-dimensional ordinary result provides a principally polarized representative. Its geometric indecomposability gives a genus-three Jacobian over the algebraic closure. Arithmetic Torelli descends a curve with one of the two signs. Frobenius on two-torsion has order nine, impossible for a permutation of eight hyperelliptic branch points. The descended curve therefore has a smooth canonical plane quartic model over the ground field.
* Both possible orders are prime. No sign choice is assumed. For fixed field, the two-element polynomial sets $\{F(T),F(-T)\}$ are disjoint across the retained family because all original $a$ are positive and $r,t$ recover the coefficients under the rounding rule. Thus choosing one descended Jacobian per retained pair cannot collapse distinct pairs. The finite certificates have this same meaning. They do not explicitly construct an equation for every counted class.

## 4. Both exception sets and sampling laws

Fix either order $s$ in the block. The Weil interval implies $p=s^{1/3}+O(\sqrt P)$, so there are $O(\sqrt P)$ possible fields. For fixed $p,s$, either sign gives
$$
s=B\pm aA+(p+1)b\pm c.
$$
The last two terms are $O(P^2)$, so there are $O(1)$ possible $a$. Then the bound on $c$ restricts $b$ to an interval of length $O(\sqrt P)$ and fixes $c$ once $b$ is chosen. Thus each order has multiplicity $O(P)$ **for each sign**. For any realized genus-three Jacobian polynomial the same estimate follows from the coefficient bounds $6\sqrt p,15p,20p^{3/2}$, without the rounding rule, as in [L7's transfer note](https://github.com/isogeny-labs/crypto/blob/081330d80600fe92021db9722835f6e230e4fcda/research/quartic_prime_blocks_20261211/TRANSFER.md).

The common L7 exceptional set has size at most $2R^{11/12}$. Discard any pair meeting it on **either** sign. The union costs $O(PR^{11/12})=O(R^{5/4})$, a fraction $O(R^{-1/12}D^3)$ of the lower bound. Consequently there are $\gg R^{4/3}/D^3$ realized distinct ground-field and Jacobian polynomial pairs whose possible orders are both good. For the full population of distinct realized prime-order field and Jacobian polynomial pairs in the block, the same multiplicity upper bound and denominator lower bound give the stated exceptional fraction. There are also $\gg R/D^3$ distinct realized prime orders, giving the same bound for uniform sampling of distinct realized orders.

For uniform choice of an interior prime field followed by uniform choice among its distinct realized prime-order Jacobian polynomials in the block, the fieldwise result applies except on a vanishing fraction of fields. On the remaining fields each denominator is $\gg P^3/D^2$. Summing the exceptional numerators and averaging over $\asymp P/D$ fields bounds their contribution by $O(R^{-1/12}D^3)$. Fields without an eligible polynomial are among the exceptional fields in this argument. Conditioning the sampling law to exclude them changes the bound by a factor tending to one. This does not cover an adversarial choice of one curve per field, arbitrary weights on isomorphism classes, or a uniform distribution on equations.

## 5. Scope of the lower bound

For every good order use [L7](https://github.com/isogeny-labs/crypto/blob/081330d80600fe92021db9722835f6e230e4fcda/research/quartic_prime_blocks_20261211/README.md) with its full model. A rational origin exists for large fields by Weil. The base of size $O(\sqrt p)$, bounded signed representation list and public menu are fixed independently of the input. The generator is sampled once by either specified law. The entire history is retained, each stride and paid prefix are selected before its fresh start with the required conditional atom cap, and the first linked row is necessary. All cold charges apply. Constant success requires $\Omega(r^{5/18})$ work at $m=O(r^{2/5})$ and $\Omega(r^{101/400})$ at $m=O(r^{1/2})$. The common cutoffs in L7 allow an overall success guarantee under the sampling laws above by adding the vanishing bad mass to the early success probability. The L6 uniform fallback remains valid for exceptional orders.

This transfers a restricted mathematical lower bound. It gives no running-time measurement, recovery procedure or unrestricted discrete-log lower bound.
