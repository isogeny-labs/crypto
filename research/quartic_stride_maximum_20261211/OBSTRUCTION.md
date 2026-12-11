# Why the abstract incidence bound can keep the full menu penalty

The [geometric maximum](NOTE.md) uses more than the size restrictions in L2. Here is a counterexample to the corresponding estimate for arbitrary assignment of classes to triples. It concerns a union-bound expression, with no assertion of recovery or attainability by plane-quartic divisors.

Use a prime cyclic group of order $r$, identified with its scalar residues by a reference generator chosen before the random input. Take $N=\Theta(r^{1/3})$ labels and $B=\Theta(r^{1/6})$ base labels. Put $L=BN$, $w=\lfloor r^{1/4}\rfloor$, $m=\lfloor r^{1/6}\rfloor$, and $D=\lfloor r/(mw)\rfloor$. Thus $D=\Theta(r^{7/12})$. All constructions below are independent of the eventual generator draw.

## A common support with many moderately heavy differences

Set $a=\lfloor L/2\rfloor$ and $b=\lfloor L^2/(8D)\rfloor$. In the interval $[0,D)$ take the set $S$ comprising all of $[0,a)$ and the residues less than $b$ in every block of length $a$. For large $r$ we have $b<a<D/2$ and $|S|\le a+\lceil D/a\rceil b\le L$. Each integer $1\le h\le D/2$ has at least $b$ ordered witnesses in $S$ with difference $h$. In fact the interval $[h,h+a)$ contains each residue modulo $a$ once. For the first $b$ residues the larger member is in $S$ and the smaller member is in the full first block.

For each off-base $z$, assign the $BN$ ordered triples $(z,f,y)$, with $f$ a base label and $y$ any label, onto $S$ in the same enumeration. All other triples may be left unused. Each triple denotes at most one class, and the incidence set of every $z$ is exactly $S$, even when another off-base label occurs in the third slot. This meets the cardinality-only rules. It assigns many representations to some classes and does not respect signed sums on a curve.

## Many useful directions for the maximum

Let $R_v$ be the residues $h/d$ with $1\le h\le\lfloor D/2\rfloor$, $1\le d<v$ and $\gcd(h,d)=1$. Use $v=w$ or $v=\lceil w\log r\rceil$. The ratios are distinct because $Dv<r$ for large $r$ and equality modulo $r$ then gives equality of the reduced fractions over the integers. At least a quarter of the rectangle survives, since the proportion with a common divisor is at most $\sum_{k\ge2}1/k^2<3/4$. Hence $|R_v|=\Theta(Dv)$. For $ug\in R_v$ one lag alone gives $H_u(g)\ge(N-B)b$.

A uniform menu of $m$ distinct nonzero multipliers misses $R_v$ after scaling by any fixed $g\ne0$ with probability at most $\exp(-m|R_v|/(r-1))$. For $v=w$ this gives a constant positive expected fraction of generators covered. For the larger horizon the expected fraction missed tends to zero. A single deterministic menu family achieves both properties. Indeed a random menu covers at least half the first expected fraction with probability bounded below by a positive constant, while Markov's inequality makes the larger-horizon missed fraction vanish with probability tending to one, for instance at the square root of its expectation.

For this fixed public menu and a uniform nonzero input, at $W=w$ we obtain

$$
 \mathbb E_g\max_{u\in U}H_u(g)
 \ \ge\ \Omega(Nb)
 \ =\ \Omega\!\left(\frac{m w N L^2}{r}\right).
$$

A single stride has mean exactly $(w-1)(N-B)|S|(|S|-1)/(r-1)$ by the difference permutation. Since $|S|=\Theta(L)$, the maximum costs a factor $\Theta(m)$ in this example. At $W=\lceil w\log r\rceil$, for a fraction tending to one of generators, $W\max_u H_u(g)/(r-1)\ge W(N-B)b/(r-1)=\Omega(\log r)$. Even clipping this pair term at one before averaging leaves a mean tending to one. Larger horizons only increase it.

Thus replacing the sum by a maximum cannot by itself force a small pair estimate above the fourth-root scale in the unrestricted model. Actual first-link probability may still be small. The geometric theorem exploits a different fact, a small second moment of the label-incidence correlations. That moment condition is sufficient. Its necessity for every possible proof remains open.
