# Averaging the first-link estimate over prime orders

**Theorem.** For every sufficiently large dyadic $R$ there is a set of at most $2R^{11/12}$ exceptional primes in $[R,2R)$. At every other prime $r$ in the block, the signed plane-quartic model below has the following expected cold-work lower bounds for any fixed positive success probability.

| Number of public multipliers | Expected cold work |
|---|---|
| $m=O(r^{2/5})$ | $\Omega(r^{5/18})$ |
| $m=O(r^{1/2})$ | $\Omega(r^{101/400})$ |

The second exponent exceeds $1/4$ by $1/400$. The same exceptional set works for both statements, all admissible curves of each such order, fixed bases and public menus, and both generator laws. The constants may depend on the model bounds and required success probability. [pcc:unverified]

This is a result about prime **orders**. It makes no claim about the proportion of curves, fields or realized orders satisfying the stronger bounds. [Transfer criteria and an obstruction](TRANSFER.md) explain this distinction. For every order including exceptions, the [uniform L6 estimates](https://github.com/isogeny-labs/crypto/blob/5e4524c87d986f33f5c11f4f508559073b25984a/research/quartic_spectral_tail_20261211/README.md) still apply. See also the [frozen protocol](MODEL.md) and [finite checks](CHECKS.md).

## Fixed model and inherited reduction

Take a smooth plane quartic over a prime field of size $p$ with rational origin, full prime Jacobian order $r$ and $N=\Theta(p)$ rational point classes $P$. We have $r=\Theta(p^3)$. Identify the group additively with $\mathbf F_r$ before sampling. Independently of generator, target and trials fix a base $F\subset P$ containing zero with size $B=O(\sqrt p)$, a menu $U\subset\mathbf F_r^\times$ of size $m\ge1$ and a list of $s=O(1)$ signed sums of triples with coefficients $\pm1$ and fixed offsets. Allow filtering and permutations. Condition on any independent public coins.

Keep the [L2 rules](https://github.com/isogeny-labs/crypto/blob/8a72f285699d3f7522d0e5450cbada3a036fb9d3/research/quartic_linked_bounds_20261211/L2/MODEL.md). Draw $g$ once, uniformly nonzero or as the sum of three independent uniform point classes with zero rejected. The target is any nontrivial multiple. Before each walk the policy may retain all history and graph labels including disconnected components and make charged line queries exposing at most four labels each. It commits to a multiplier $u\in U$ and a paid positive prefix before drawing the fresh start. Given all this history, the input and these choices, every possible start has probability at most $1/(r-1)$. Positions are $X+iug$ with no intervening lines. A trial admits at most one triple containing a base entry, exposing at most two new off-base labels. There are no other free graph labels.

Recovery requires a first linked row with all off-base entries root-connected before insertion. A walk ends at this event, its planned length or truncation. Voluntary early restarts pay the entire reservation. Cold work includes setup, lines, trials, graph operations, elimination on surviving dimensions, descent, retries and certification. The proof needs one unit per base entry, line and trial, and nonnegative other charges.

For $z\in P\setminus F$ let $S_z$ contain the classes representable with $z$ and a base entry. Write $C(h)=\sum_z|S_z\cap(S_z-h)|$. For $1\le L<r$, set

$$
A_k(r,L)=\sum_{\chi\ne1}\left|\sum_{d=1}^L\chi(d)\right|^{2k}
$$

over multiplicative characters modulo $r$. For $2\le W\le L+1$ and $W<r/2$, the probability of success by work $W$ satisfies

$$
P_W\ll p^{-1}+Wr^{-1/2}+W^3r^{-5/6}
+Wr^{-2/3}\left(L+m^{(k-1)/(2k)} A_k(r,L)^{1/(2k)}\right). \tag{1}
$$

Here are the ingredients of the reduction, using L6 sections 1–2.

* The dictionary before a walk has size at most $B+4W$. A link supported there is covered by $3sB(B+4W)^2$ classes. Any first link outside it repeats an off-base label earlier in that walk. Count possible starts by choosing the earlier index and a value in a lag intersection. A clipped prefix of length $n$ costs at most $n$ times the sum of the dictionary count and $\max_{u\in U}\sum_{d\le L} C(dug)$ in this union bound. Nonnegativity permits extending the lag interval to any $L\ge W-1$. Apply the conditional atom bound and sum over reached walks. Clipped prefix lengths total at most $W$ pathwise.
* The [L3 geometric energy inequality](https://github.com/isogeny-labs/crypto/blob/483720f7290333fc07c3fea55816d933c098a1d8/research/quartic_stride_maximum_20261211/NOTE.md) gives $\sum_h C(h)^2=O(N^2r)$ using degree-two rigidity, the curve character bound and signed convolution majorants. Thus the uniform nonzero mean and centered norm of $C$ are $O(N)$. The constant mode contributes $O(LN)$. For the other modes, select one maximizing multiplier per input. The number of inputs mapped to each residue by this selection is at most $m$ and has mean one. Its normalized Fourier coefficients have modulus at most one and total nonconstant squared mass at most $m-1$. The lag operator has eigenvalues $\sum_{d\le L}\chi(d)$. Parseval, Cauchy–Schwarz and Hölder bound the centered mean maximum by $O(N m^{(k-1)/(2k)}A_k^{1/(2k)})$. No independence between lags or policy decisions is used.
* Under the three-point law the special degree-three tuples lie on canonical lines, at most $24(p^2+p+1)$ ordered triples. Ordinary classes have at most six tuples by Riemann–Roch. Conditioning on rejection of zero leaves $\Theta(r)$ tuples. The special portion costs $O(1/p)$ once per input and the remaining subprobability has bounded density relative to uniform. Apply this density bound to the nonnegative maximum before separating the constant. This establishes (1) for either law.

## A prime-block sieve with the principal term removed

Use one common integer $L<R$ throughout the block. Fix a positive integer $k$, set $X=L^k$ and let $D(n)$ count ordered products of $k$ factors from $[1,L]$ equal to $n$. Write $E=\sum_{n\le X}D(n)^2$. Then

$$
\sum_{R\le r<2R,\ r\ {\rm prime}} A_k(r,L)
\le (4R^2+13X) E,\qquad
E\le 4^{k-1} X (1+\log L)^{(k-1)^2}. \tag{2}
$$

**Integer energy.** As in L6, equal-product tuples can be realized as the row and column products of a positive integer $k$ by $k$ matrix. Distribute the valuations of each prime between rows and columns with the prescribed totals. Counting matrices upper bounds the number of tuple pairs. Fix the upper left $(k-1)$ by $(k-1)$ block of product $D_0$, with row and column products $u_i,v_j$. The last column and row outside the corner satisfy $x_i\le L/u_i$, $y_j\le L/v_j$. The corner is at most $L/\sqrt{\prod_i x_i\prod_j y_j}$. Summing by $\sum_{n\le Y}n^{-1/2}\le2\sqrt Y$ gives at most $4^{k-1}X/D_0$ completions. Sum independently over block entries up to $L$ to obtain (2).

**Primitive characters.** Let $e(t)=\exp(2\pi i t)$ and $V(t)=\sum_{n\le X}D(n)e(nt)$. Every nonprincipal character modulo a prime is primitive. No product is divisible by $r$ since $L<r$. For a nonprincipal character, the sum of $\overline{\chi(a)} V(a/r)$ over $1\le a<r$ equals $\tau(\overline\chi)\sum_n D(n)\chi(n)$ by changing $a$ to $an$. Here the Gauss sum has squared modulus $r$. Indeed expand the square and group the two nonzero indices by their ratio. The inner additive sum is $r-1$ for ratio one and $-1$ otherwise, and the character sums to zero. The principal transform is $\sum_{a=1}^{r-1}V(a/r)=-X$. Thus multiplicative orthogonality gives the exact identity

$$
r A_k(r,L)=(r-1)\sum_{a=1}^{r-1}|V(a/r)|^2-X^2. \tag{3}
$$

In particular $A_k$ is bounded by the displayed additive energy for that prime. Distinct products congruent modulo $r$ are retained. The subtraction in (3) would be invalid if the principal character were treated as primitive with the same Gauss norm.

**Spacing proof.** All reduced fractions $a/r$ above are distinct on the circle and separated by at least $\Delta=1/(4R^2)$, by cross multiplication including across zero. Center disjoint arcs of length $\Delta$ on them, ignoring endpoints. For a center $t$ and its arc $I$, the fundamental theorem of calculus gives

$$
|V(t)|^2\le\Delta^{-1}\int_I|V|^2+2\int_I|V'||V|.
$$

This follows by comparing with every point of the arc and averaging. Sum the arcs, then use Cauchy–Schwarz and Parseval with $\|V'\|_2\le 2\pi X\|V\|_2$. The total is at most $(4R^2+4\pi X)E$. Since $4\pi<13$, this proves (2) with no unreported sieve loss.

## Exceptions, common horizons and optimized powers

For $0<\delta<1$ declare $r$ exceptional for $(L,k)$ if

$$
A_k(r,L)>\frac{(4R^2+13X)E}{R^{1-\delta}}.
$$

By (2) there are at most $R^{1-\delta}$ such primes. This gives a vanishing fraction even relative to the primes in a dyadic block by the prime number theorem. We can union a fixed number of such sets, as for the two targets. Each set depends on the block, lengths and moment parameters alone.

Let $m=O(r^\alpha)$, $0\le\alpha\le1$, and $1/4\le w\le5/18$. Put $L=\lfloor R^w\rfloor$ and $W=\lfloor c L\rfloor$ with $0<c\le1$. This choice makes $D(n)$ common to every prime. The proof does not replace $R$ by a different $r$ inside the character sums. The larger lag interval is valid in (1) for every shorter prefix and the resulting exceptional set is independent of $c$. Since $R\le r<2R$, the common scale is comparable to $r^w$.

Outside the exceptional set the centered term of (1) is at most a constant times

$$
c R^{F_k} \log(2R)^{(k-1)^2/(2k)},\qquad
F_k=\frac{3w}2-\frac23+\frac{\alpha}2+
\frac{\max(2,kw)-1+\delta-\alpha}{2k}. \tag{4}
$$

Indeed the powers from (2) are $\max(2,kw)+kw$ before dividing by $R^{1-\delta}$. Formula (4) is the tradeoff of **this estimate**. For given $w,\alpha,k$ strict slack requires
$\delta<1+\alpha-\max(2,kw)+2k(2/3-3w/2-\alpha/2)$.
The noncentered lag contribution is $O(cR^{2w-2/3})=o(1)$, the dictionary terms are $o(1)+O(c^3)$, and the special mass is $o(1)$.

| $w$ | $\alpha$ | $\delta$ | $k$ | $kw$ | $F_k$ |
|---:|---:|---:|---:|---:|---:|
| $5/18$ | $2/5$ | $1/12$ | 7 | $35/18$ | $-1/840$ |
| $101/400$ | $1/2$ | $1/12$ | 8 | $101/50$ | $-1/4800$ |

In each row the negative power absorbs the logarithm. Use the union of these two exceptional sets. For eventual success probability at least $\eta>0$, choose $c$ small enough and then $R$ large enough to make (1) less than $\eta/2$. Thus paths costing more than $W$ have probability at least $\eta/2$. This proves the expected-work claims. Floors cost only a constant for sufficiently large $R$. The small margins in this table are asymptotic and imply no useful finite crossover by themselves.

**All fixed integer moments.** For $k\le7$ we have $kw<2$ and $(1+\delta-\alpha)/(2k)$ decreases in $k$. For $k\ge8$ we have $kw\ge2$ and the final fraction in (4) is $w/2-(1+\alpha-\delta)/(2k)$, increasing in $k$. Only 7 and 8 can minimize the envelope. The work-power ceiling from these bounds, before the dictionary cap, is the larger of

$$
w_7=\frac{25-18\alpha-3\delta}{63},\qquad
w_8=\frac13+\frac{1-\delta-7\alpha}{32}.
$$

Use the minimum of this ceiling and $5/18$ when the ceiling is at least $1/4$. Strict slack at the cap gives a pure power. At $F_k=0$ take $L=\lfloor R^w/\log(2R)^b\rfloor$ in the sieve and still take $W=\lfloor cL\rfloor$. For $kw<2$, or at equality, $b=(k-1)^2/(3k)$ suffices since the lag term scales as $L^{3/2}$. For $kw>2$, $b=(k-1)^2/(4k)$ suffices since it scales as $L^2$. This leaves an $O(c)$ term which can be made small. These are separate parameter choices, each with its stated exception budget. A single set for a continuum of parameters is not asserted.

At $w=1/4$, $F_7-F_8=(1+\delta-\alpha)/112>0$. As both functions increase strictly in $w$, a strict fourth-root gap from this envelope is possible exactly when

$$
\alpha<\frac{11-3\delta}{21}.
$$

For $\delta=1/12$ this is $\alpha<43/84$. Allowing any fixed positive saving in the exceptional count gives all fixed $\alpha<11/21$. At equality with that supremum the estimate supplies no positive saving and strict work gap together. This is no impossibility result about other arguments or algorithms.

**Fallback.** Without any exception, [L6](https://github.com/isogeny-labs/crypto/blob/5e4524c87d986f33f5c11f4f508559073b25984a/research/quartic_spectral_tail_20261211/README.md) retains work $\Omega(r^{5/18})$ for $\alpha<8/27$, and $\Omega(r^{1/3-3\alpha/16}/\log(2r)^{9/16})$ for $8/27\le\alpha<4/9$. At $\alpha=4/9$ it gives $\Omega(r^{1/4}/\log(2r)^{3/4})$. The original L3 bound $\Omega(\max\{r^{1/6},\min\{r^{5/18},r^{1/3}m^{-1/4}\}\})$ also remains valid at every order. One may always keep the stronger applicable bound.
