# Individual primes in short intervals with a moving modulus

This is the analytic step of the [two-sign argument](README.md). The main outside input is a **maximal**, almost-all-intervals result for individual von Mangoldt sums. There is no prime-pair conjecture in the argument.

## Proposition

Write $P=R^{1/3}$, $D=\log R$. Let $p\asymp P$ range over a subset of the integers, with distinct moduli $q_p=4(p+1)$. For each $p$ take intervals $I$ of consecutive integers satisfying

* $|I|\asymp P^{3/2}$ and every $n\in I$ has $|n-p^3|\ll P^{5/2}$,
* all intervals lie in $[1.1R,1.9R]$ and their overlap for a fixed $p$ is bounded by an absolute constant.

All implicit geometric constants are fixed. For each reduced residue $u\bmod q_p$ put
$$
B(I,q_p,u)=\sum_{\substack{n\in I,\ n\equiv u\bmod q_p\\ n\ {\rm prime}}}\log n .
$$
For every fixed $B_0>0$,
$$
\sum_{p,I}\ \sum_{u\bmod q_p}^{*}
\left|B(I,q_p,u)-\frac{|I|}{\varphi(q_p)}\right|^2
\ll_{B_0} P^4 D^{-B_0}. \tag{1}
$$
Here the star on a residue sum means reduced classes. The bound is absolute in scale. It need not be small compared with the main term for an arbitrarily sparse choice of intervals.

## 1. Outside input and scale

Use K. Matomäki, M. Radziwiłł, X. Shao, T. Tao and J. Teräväinen, [*Higher uniformity of arithmetic functions in short intervals II. Almost all intervals*, arXiv:2411.05770v2](https://arxiv.org/abs/2411.05770v2), Theorem 1.1(ii), with (1.1) and (1.4). We use the following specialization of the stated unconditional theorem.

Let $z=\exp(D^{1/10})$, $W_z=\prod_{\ell<z,\ \ell\ {\rm prime}}\ell$, and put
$$
\Lambda^\sharp(n)=\frac{W_z}{\varphi(W_z)}\mathbf1_{(n,W_z)=1},
\qquad f=\Lambda-\Lambda^\sharp,\qquad e(t)=\exp(2\pi i t).
$$
Fix $J_0\asymp P^{3/2}=R^{1/2}$. For every fixed $A>0$, except on a measurable set of starts $s\in[R,2R]$ of measure $O_A(RD^{-A})$,
$$
\sup_{\theta\in\mathbf R}\ 
\sup_{I\subset (s,s+J_0]}
\left|\sum_{n\in I} f(n)e(n\theta)\right|
\ll_A J_0D^{-A}. \tag{2}
$$
The inner supremum here needs only consecutive integer intervals. The theorem allows all arithmetic subprogressions in its maximal sum. Take the fixed circle, its linear filtration and the exponential function, with a sufficiently small constant complexity parameter. Its polynomial sequences include every linear phase, uniformly in the frequency. One can use real and imaginary parts separately. The length lies between $R^{1/3+\epsilon}$ and $R^{1-\epsilon}$ for $\epsilon=1/12$ and large $R$. The theorem uses the same approximant throughout this ambient block. By Mertens' product estimate $\|f\|_\infty\ll D$ on the intervals in use.

## 2. Group the intervals before applying (2)

Take an integer $h\asymp P^{3/2}$ larger than the maximum interval length. Use windows $(s,s+2h]$ with starts $s=\tau+jh$ in $[R,2R]$. Averaging over $0\le\tau<h$ gives a grid with $O_A((R/h)D^{-A})$ bad starts for (2), with $J_0=2h$. Fix this grid. Assign each interval to the window whose first half contains its first integer. The interior restriction keeps every required start in range. Each interval is contained in its assigned window. This argument passes from a measure estimate to a count without assuming predetermined grid points are typical.

For one window, all assigned fields satisfy $p=s^{1/3}+O(P^{1/2})$, by the mean value theorem. Their moduli are in an interval of length $O(P^{1/2})$ and are comparable to $P$. A fixed modulus has $O(1)$ assigned intervals by their length and overlap. In particular there are $O(P^{1/2})$ intervals per window and $O(P^2)$ in total.

For a bad window each residue contains $O(h/P)$ terms. Bounding each by $O(D)$ shows that its total squared error for the sums of $f$ is
$$
O(P^{1/2}h^2 D^2/P).
$$
Summing over bad windows gives $O_A(P^4 D^{2-A})$.

## 3. A local spacing alternative

In a good window partition the frequency circle into half-open cells of length $1/h$. Put all fractions $a/q$ in the cells, one set $0\le a<q$ for every assigned interval. Use **all** numerators and count duplicates. Fix $K=D^b$ for a fixed $b>0$. Call a cell heavy if it contains more than $P^{1/2}/K$ entries.

**Claim.** For each individual modulus $q$, at most $O(K^3)$ of its numerators are in heavy cells.

Take the center $\theta$ of a heavy cell. Since $q<h$, a given denominator contributes at most one numerator per copy. Thus $\gg P^{1/2}/K$ distinct integers $q$ in an interval of length $O(P^{1/2})$ satisfy $\|q\theta\|_{\mathbf R/\mathbf Z}\le C P^{-1/2}$. Two of them differ by $1\le d\ll K$. Consequently $\theta=v/d+\eta$ modulo one with $|\eta|\ll1/(dP^{1/2})$.

If $\eta\ne0$, group the candidate denominators by their residue modulo $d$. On each progression the fractional part of $qv/d$ is fixed, and $q\eta$ varies over an interval of length $O(1/d)$ with step magnitude $d|\eta|$. The progression therefore meets only $O(1)$ relevant integer neighborhoods, each of width $O(P^{-1/2})$. Across all progressions the number of hits is
$$
O\!\left(d+\frac{1}{P^{1/2}|\eta|}\right).
$$
Since $d\ll K=o(P^{1/2}/K)$, heaviness forces $|\eta|\ll K/P$. The same conclusion holds for $\eta=0$. Every heavy fraction is therefore within $O(K/P)$ of one of $O(K^2)$ rationals of denominator $O(K)$, including zero. For each such rational the grid of one modulus has $O(K)$ possible numerators. This proves the claim. No primality, randomness or spacing of the fields beyond distinct integers was used.

## 4. Light frequencies and varying subintervals

For an assigned $I$ write $V_I(\theta)=\sum_{n\in I} f(n)e(n\theta)$. Additive Parseval on the residue group gives
$$
\sum_{u\bmod q}\left|\sum_{n\in I,\ n\equiv u\bmod q} f(n)\right|^2
=\frac1q\sum_{a=0}^{q-1}|V_I(a/q)|^2. \tag{3}
$$

Here the transform varies with $I$. To control this variation, pad the window by zeros to the next power of two and use a dyadic decomposition of its integer positions. Each assigned interval is the disjoint union of at most two dyadic pieces per level. Cauchy–Schwarz bounds its squared transform by $O(D)$ times the sum of the squared transforms of the selected pieces.

For any one piece $J$, remove the first frequency in its trigonometric polynomial by multiplying by a phase so the exponents start at zero. This leaves the absolute value unchanged and gives derivative norm at most $O(h)\|V_J\|_2$. On each frequency cell $E$,
$$
\sup_E |V_J|^2\le h\int_E |V_J|^2+2\int_E|V_J'||V_J|
$$
where the derivative is of this shifted polynomial. This follows by comparing the squared magnitude at two points and averaging the second point. Sum the cells and apply Cauchy–Schwarz and Parseval. The total of the cell suprema is $O(h\sum_{n\in J}|f(n)|^2)$.

At a fixed piece the selected light frequencies are a submultiset of the original light entries, hence at most $P^{1/2}/K$ per cell. At each level the pieces are disjoint. Summing over $O(D)$ levels and including the interval Cauchy factor, the light contribution to (3), summed over one window's assignments, is
$$
\ll P^{-1}(P^{1/2}/K)\,h D^2\sum_{n\ {\rm in\ window}}|f(n)|^2
\ll P^{-1/2}h^2 D^4/K.
$$
For the heavy entries, (2) and the claim give $O_A(P^{-1/2}h^2 K^3 D^{-2A})$ per good window. There are $O(R/h)$ windows. The total for $f$, including bad windows, is therefore
$$
\ll_A P^4\left(D^{2-A}+D^{4-b}+D^{3b-2A}\right).
$$
For instance take $b=B_0+6$, $A=3b+B_0+10$. Using only the worst multiplicity $O(P^{1/2})$ in the light estimate would leave a logarithmic loss at exactly the scale where a saving is needed. The uniformity in (2) is used only on the heavy entries.

## 5. The small-prime model in each reduced class

For a reduced class $u\bmod q$, the candidate integers already avoid the primes dividing $q$. Let $S$ be the primes below $z$ not dividing $q$. By the Chinese remainder theorem, for each product $d$ of distinct members of $S$, the number of candidates divisible by $d$ is $|I|/(qd)+O(1)$. Apply the two adjacent Bonferroni truncations at depths $j$ and $j+1$ with $j=\lceil(\log D)^2\rceil$. The total rounding error is $O(z^{j+1})=R^{o(1)}$, since each such product has a unique factorization. The normalized difference from the full product is bounded by
$$
\frac{(\sum_{\ell\in S}1/\ell)^{j+1}}{(j+1)!}
\ll_C D^{-C}
$$
for every fixed $C$, by Mertens' estimate $\sum_{\ell<z}1/\ell=O(\log D)$ and Stirling's bound. Here normalized means relative to $|I|/q$ before multiplying by the sieve weight. This bound also follows by applying Bonferroni to independent divisibility events in a full residue period.

Multiplication by $W_z/\varphi(W_z)$ leaves the main factor $\prod_{\ell\mid q,\ \ell<z}(1-1/\ell)^{-1}$. Extending to all prime factors of $q$ has relative error $O(D/z)$ since there are $O(D)$ factors. Both this factor and the initial sieve weight are $O(D)$, and $|I|/q\asymp P^{1/2}$. The model sum on the class is thus $|I|/\varphi(q)+O_C(P^{1/2}D^{-C})$ for arbitrary $C$.

Removing prime powers from $\Lambda$ costs $O(D^2)$ per interval, since for each exponent at least two the spacing of consecutive powers near $R$ is at least a constant times $\sqrt R$ and there are $O(D)$ exponents. There are $O(P^3)$ interval and residue combinations. Squaring, summing and choosing $C$ sufficiently large proves (1).

The proposition is an averaged estimate across this specific moving set of moduli. It does not give a prime number theorem for every individual residue class or every field.
