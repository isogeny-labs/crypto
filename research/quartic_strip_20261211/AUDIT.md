# The variance estimate with short pieces

This note re-derives the moving-modulus estimate in [L9](https://github.com/isogeny-labs/crypto/blob/db87ce7f48e95cb4d5586da5991858e5ac89cf70/research/quartic_two_prime_20261211/DISTRIBUTION.md) under a different packing condition. It verifies the specialization of the outside theorem and supplies the uniformity needed in [the full count](README.md). [pcc:unverified]

## Statement

Set $P=R^{1/3}$, $D=\log R$ and $h=\lceil P^{3/2}\rceil$. Take distinct integers $p\asymp P$, one modulus $q=4(p+1)$ per integer. Use consecutive integer intervals $I$ in $[1.1R,1.9R]$ of length at most $h$ with $|n-p^3|\ll P^{5/2}$ on $I$. For each $p$, require at most a fixed number of left endpoints in any interval of length $h$, counting copies. Constants below can depend on these fixed geometric bounds. There is **no lower bound on the length**. For every fixed $N>0$,
$$
 \sum_{p,I}\sum_{u\bmod q}^{*}
 \left|\sum_{\substack{n\in I\ {\rm prime}\\ n\equiv u\bmod q}}\log n
                -\frac{|I|}{\varphi(q)}\right|^2
 \ll_N P^4 D^{-N}. \tag{1}
$$
The star means reduced residues. This controls absolute error summed over the family. Uniform relative accuracy for a single tiny interval does not follow. Intervals of length at most a fixed multiple of $h$ work by increasing $h$ by that factor throughout. L9's comparable lengths and bounded overlap imply the endpoint condition by summing lengths in a bounded enlargement.

## External theorem and quantifiers

I checked [Matomäki, Radziwiłł, Shao, Tao and Teräväinen, *Higher uniformity of arithmetic functions in short intervals II. Almost all intervals*, v2](https://arxiv.org/pdf/2411.05770v2), pp. 2–4, (1.1), (1.4) and Theorem 1.1(ii). The PDF checked has SHA-256 3d37e2a093b2fc0f76f82c3acdd09a5315b1089a70e77cd3375e5278fdd93610.

* Their $X$ is our $R$. Their sieve cutoff is $z=\exp(D^{1/10})$, with $W=\prod_{\ell<z,\ \ell\ {\rm prime}}\ell$. Put $f=\Lambda-(W/\varphi(W))1_{(n,W)=1}$. Mertens gives $|f|\ll D$ here.
* Use $\theta=1/3$, $\epsilon=1/12$, $H_{\rm paper}=2h$ between $X^{5/12}$ and $X^{11/12}$. The nilmanifold is the degree-one circle and the Lipschitz function is $e(t)=\exp(2\pi i t)$. Take a sufficiently small **fixed** complexity parameter $\delta$. The supremum over polynomial sequences already includes $g(n)=n\alpha$ for all real $\alpha$.
* For every fixed $A>0$, outside a set of real starts $s\in[R,2R]$ of measure $O_A(RD^{-A})$, simultaneously for all $\alpha$ and all consecutive subintervals $I\subset(s,s+2h]$ we have
$$
 |V_I(\alpha)|=\left|\sum_{n\in I} f(n)e(n\alpha)\right|\ll_A hD^{-A}.
$$
The paper's maximal sum includes all arithmetic subprogressions. There is no separate exceptional set per frequency or piece. This checks the input as stated in the cited version, without independently proving that paper.

Average the grid $s=\tau+jh$ over real $0\le\tau<h$. Some grid has $O_A((R/h)D^{-A})$ bad starts in the block. Assign each interval to the window whose first half contains its first integer. The margins keep the starts inside the block. Each window contains assignments from $p=s^{1/3}+O(\sqrt P)$ by the mean value theorem. Thus all its moduli occupy an interval of length $O(\sqrt P)$ and each occurs $O(1)$ times by packing.

## A frequency count and two error estimates

For a bad window there are $O(\sqrt P)$ assignments, each with $O(P)$ residues and at most $O(h/P)$ terms per residue. Its cost for squared sums of $f$ is $O(P^{-1/2}h^2D^2)$.

In a good window additive Parseval converts each assignment's squared sums over **all** residues to $q^{-1}\sum_{a=0}^{q-1}|V_I(a/q)|^2$. Place these frequencies, with repetitions and unreduced fractions, in half-open cells of length $1/h$ on the circle. Write $K=D^b$. A heavy cell contains more than $\sqrt P/K$ entries.

For a heavy cell center $\alpha$, at least $c\sqrt P/K$ distinct denominators satisfy $\|q\alpha\|\ll 1/\sqrt P$ for a fixed $c>0$. This uses $q<h$ and bounded copies. Two have gap $1\le d\ll K$, so $\alpha=v/d+\eta$ modulo one with $|\eta|\ll 1/(d\sqrt P)$. If $\eta\ne0$, group the candidate denominators by residue modulo $d$. Within one group $qv/d$ is constant modulo one and $q\eta$ varies over length $O(1/d)$ in steps of magnitude $d|\eta|$ on the full progression. Only a bounded number of integer neighborhoods can meet it. Across the $d$ groups the number of hits is at most
$$
 O\big(d+1/(\sqrt P|\eta|)\big).
$$
Since $d=o(\sqrt P/K)$ this forces $|\eta|\ll K/P$, also valid for zero. Thus heavy entries are within $O(K/P)$ of one of $O(K^2)$ rationals. Each fixed modulus has only $O(K^3)$ such numerators. The maximal theorem bounds the heavy cost per window by $O_A(P^{-1/2}h^2 K^3D^{-2A})$.

For light entries the intervals vary. Pad the window with zeros to a power of two and split each interval into at most two dyadic pieces per level. Cauchy costs $O(D)$ on squaring. For one common piece $J$, shift exponents of $V_J$ to start at zero by a phase, writing $U$ for the result. On a cell $E$ the fundamental theorem of calculus gives
$$
 \sup_E |U|^2\le h\int_E |U|^2+2\int_E |U'||U|.
$$
Summing over cells costs $O(h\sum_{n\in J}|f(n)|^2)$ by Parseval and $\|U'\|_2\ll h\|U\|_2$. For this piece, each light cell is used at most $\sqrt P/K$ times. Pieces at one level are disjoint. Summing levels and including Cauchy and $1/q$ gives $O(P^{-1/2}h^2D^4/K)$ per window. This is where the common pieces and the **upper** length bound matter.

Multiplying by the window counts gives a total
$$
 O_A\big(P^4(D^{2-A}+D^{3b-2A}+D^{4-b})\big).
$$
Choose $b=N+6$, $A=3b+N+10$.

## Removing the approximant

For $(u,q)=1$ sieve only by primes below $z$ coprime to $q$. Each squarefree product $d$ of such primes gives $|I|/(qd)+O(1)$ terms by CRT. Adjacent Bonferroni truncations at $j=\lceil(\log D)^2\rceil$ and $j+1$ bracket the count. Total rounding costs $O(z^{j+1})=R^{o(1)}$ by unique factorization. The full product is between the corresponding main-term truncations, whose gap relative to $|I|/q$ is at most $(\sum_{\ell<z,\ \ell\ {\rm prime}}1/\ell)^{j+1}/(j+1)!$. Mertens and Stirling make this smaller than every fixed inverse log power. After multiplying by $W/\varphi(W)$ the product leaves just the factors $(1-1/\ell)^{-1}$ for $\ell\mid q$ below $z$. Restoring the remaining factors changes it relatively by $O(D/z)$.

Hence the approximant has sum $|I|/\varphi(q)+O_L(P^{1/2}D^{-L})$ for arbitrary fixed $L$, using only $|I|/q\ll P^{1/2}$. Prime powers of exponent at least two cost $O(D^2)$ per interval since consecutive powers for each exponent near $R$ are spaced by $\gg\sqrt R$. There are $O(P^3)$ assignment-residue combinations. Squaring these errors with $L>N+2$ proves (1). The constants can be ineffective.
