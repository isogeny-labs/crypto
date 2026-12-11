# First linkage with retained history and selectable strides

**Result.** Under the [frozen L2 assumptions](MODEL.md), let $m=O(r^\alpha)$ be the number of public stride multipliers, with $0\le\alpha\le1$. For any fixed positive success probability the cold work and its expectation are at least $\Omega(r^{e(\alpha)})$, where

$$
e(\alpha)=\max\left\{\frac16,\ \min\left(\frac5{18},\,\frac13-\frac{\alpha}{2}\right)\right\}.
$$

The $5/18$ exponent survives through $\alpha=1/9$. The bound is strictly above $1/4$ for $\alpha<1/6$. These thresholds describe the worst-case guarantee from the counting estimate below. They are not upper bounds on the work of a particular collector. This is a conditional mathematical result. [pcc:unverified]

| Growth exponent for the public stride family | Work exponent guaranteed | Gap above 1/4 |
| ---: | ---: | ---: |
| 0 through 1/9 | 5/18 | 1/36 |
| 1/8 | 13/48 | 1/48 |
| 1/6 | 1/4 | 0 |
| 1/3 through 1 | 1/6 | No positive gap from this estimate |

## Setup and dependencies

Fix a smooth plane quartic over a prime field of size $p$, rational origin and full prime group order $r$. The Weil bounds give $N=\Theta(p)$ rational points and $r=\Theta(p^3)$. Work along any such unbounded family. Condition on the base $F$ of size $B=O(\sqrt p)=O(r^{1/6})$, the assignment of at most $s=O(1)$ classes per ordered triple, and the public menu $U$ of nonzero residues. These objects are jointly independent of the draw of the generator $G$. The target can depend on $G$.

Draw $G$ once. We use a decomposition of its law into exceptional mass at most $\epsilon=O(1/p)$ and remaining atom masses at most $\mu=O(1/r)$. A uniform nonzero generator has $\epsilon=0$ and $\mu=1/(r-1)$. For the sum of three independent uniform point classes conditioned on being nonzero, Riemann–Roch gives a unique effective degree-three divisor outside the special fibres. This gives at most six ordered triples per ordinary class. Each special triple lies on a rational canonical line. There are at most $L=24(p^2+p+1)$ such triples, since a line section has at most four degree-three subdivisors. Rejection therefore leaves a denominator of at least $N^3-L-6$, giving $\epsilon=L/(N^3-L-6)$ and $\mu=6/(N^3-L-6)$ for large $p$. The [fixed-stride note](../L1/NOTE.md) details the argument. A seeded archive cannot establish the generator or fresh-start distribution.

Charge all cold work, including input, base, unsuccessful lines, graph processing, descent misses, matrix construction, peeling, work on each actual surviving matrix, restarts and certification. We only use one unit for each line and trial and nonnegativity elsewhere. The bound even permits free elimination and instant connectivity of previously exposed labels. It requires a linked row before recovery.

## Condition on the past, then draw the start

Fix an integer work horizon $1\le W<r/2$. Before walk $j$, the collector can inspect the entire earlier graph and transcript, including $G$ and the target, and can choose extra lines. Let $D_j$ include the base and every label exposed by earlier charged lines and admitted rows. It contains all components. Its size is bounded by $B+4W$ pathwise. Lines expose at most four new points and a descent row at most two. Conditioning on the history fixes $D_j$ even if it was chosen specifically for this generator.

A triple entirely in $D_j$ with a base entry represents one of at most
$A_W=3sB(B+4W)^2$ classes. Use the size bound here. Averaging the identity of this set over $G$ as though it were predetermined would be invalid.

For any off-base label $z$, let $S_z$ contain all classes represented by a triple with $z$ and a base entry. These sets use only the fixed base and representation conventions. The six assignments of the two specified positions give $|S_z|\le 6sBN$. If the first linked row has an entry $z$ outside $D_j$, that entry had to appear in an earlier admission **in this same walk**. Indeed, no line is queried within a walk, and connectivity is tested before insertion. Two walk positions then lie in $S_z$. This dichotomy includes links through a previously disconnected component inherited from any past walk.

## One envelope for all allowed strides

For $h$ in the group define the symmetric count
$C(h)=\sum_{z\notin F}|S_z\cap(S_z-h)|$.
Use residues modulo $r$ up to sign and form the set

$$
Q_W=\{\pm du : u\in U,\ 1\le d<W\}/\{\pm1\},\qquad
q_W=|Q_W|\le\min\{m(W-1),(r-1)/2\}.
$$

Take either representative for each sign pair. For a fixed $g\ne0$, put $H_W(g)=\sum_{a\in Q_W} C(ag)$. The key point is that **within one selected stride**, distinct positive lags below $W$ give distinct sign pairs. Equality would force $d=d'$ or $d+d'=r$, and the second option is impossible here. Thus the sum for any selected stride is bounded by the same $H_W(g)$, even when the choice uses $g$ and the full history. Coincidences between different strides are counted once.

Before drawing the start, clip the planned length to the remaining global budget and call the result $n_j$. The start has conditional atom masses at most $1/(r-1)$. For a fixed index, at most $A_W$ starts yield a direct hit. For a pair at lag $d$, choosing the earlier index and its class $y$ determines the unique start $y-iug$. There are at most $n_j$ indices and at most $C(dug)$ earlier values counted with multiplicity. A union bound gives the conditional first-link probability in this walk at most
$n_j(A_W+H_W(g))/(r-1)$.
This argument only uses the hypothetical progression through the first link. A false positive after an earlier success causes harmless overcounting.

On every path, the sum of clipped lengths of walks reached before or at the first link is at most $W$. Completed walks pay their lengths and the last clipped walk fits in the remainder. Conditioning at each reached start and summing expectations therefore gives

$$
\Pr(\text{success by }W\mid G=g)\le \frac{W}{r-1}\bigl(A_W+H_W(g)\bigr). \tag{1}
$$

There is no independence requirement between restarts. No factor for the number of possible histories is needed.

## Average once over the input

For each nonzero $a$, the mapping $g\mapsto ag$ permutes the nonzero elements. Every ordered pair of distinct members of $S_z$ has one nonzero difference. Hence

$$
\sum_{g\ne0} H_W(g)=q_W\sum_{z\notin F}|S_z|(|S_z|-1)
\le 36s^2q_W B^2N^3.
$$

The direct term of (1) is uniform in $g$. Discard the exceptional generator mass once and weight only the correlation term by the regular atom cap. We obtain

$$
P_W\le\epsilon+\frac{3sWB(B+4W)^2}{r-1}
+\frac{36s^2\mu Wq_WB^2N^3}{r-1}. \tag{2}
$$

For $W$ at least a constant multiple of $r^{1/6}$, the two nonexceptional terms are $O(W^3/r^{5/6})$ and $O(Wq_W/r^{2/3})$. Using $q_W\le mW$ yields the tradeoff
$\Omega(\min\{r^{5/18},r^{1/3}/\sqrt m\})$ whenever that minimum is at least of order $r^{1/6}$. At the boundary $W=\lfloor c r^{1/6}\rfloor$ use the original direct term, which tends to zero. For every menu, a first admission also requires a base entry. There are at most $3sBN^2$ eligible classes. Summing the per-index start bounds over planned prefixes gives $P_W\le 3sWBN^2/(r-1)=O(W/r^{1/6})$, independently of $G$.

For success threshold $\eta>0$, choose $W=\lfloor c r^{e(\alpha)}\rfloor$. When $e>1/6$, the direct and pair terms are bounded asymptotically by constants times $c^3$ and $c^2$ respectively. When $e=1/6$ use the admission bound. For a sufficiently small fixed $c$, success by $W$ has probability below $\eta/2$ for all large inputs. Eventual success with probability at least $\eta$ therefore implies $\mathbb E[\text{work}]\ge W\eta/2$. This includes all charged retries.

For $\alpha<1/9$ at the $5/18$ horizon, the mean regular pair term is $O(r^{\alpha-1/9})$. Markov's inequality yields the same exponent conditionally outside a generator set of mass $O_\eta(\epsilon+r^{\alpha-1/9})$. At equality the proof gives the stated average bound. It does not imply a vanishing exceptional fraction at a fixed constant on that boundary.

## Why the thresholds stop here

At work $r^{5/18}$ the menu penalty in (2) scales as $m/r^{1/9}$. At $r^{1/4}$ it scales as $m/r^{1/6}$. Both are worst-case statements. Replacing $mW$ by the observed offset count can give a stronger result for particular menus.

The size estimate for the offset union can be attained in the relevant range. Once $k$ multipliers have been chosen, at most $2k(W-1)^2$ nonzero candidates collide with earlier offsets, since a collision forces $u=\pm d' u'/d$. Whenever $2(m-1)(W-1)^2<r-1$, one can choose disjoint lag sets successively. This holds for the two threshold pairs above and for slightly larger menu exponents. Larger menus can contain such a subfamily.

Even the incidence sum in the envelope can have full order. For ordinary unsigned divisor classes, fix an off-base point $z$, a base point $f$ and a distinct off-base point $y$ outside the line through $z,f$. There are at least $N-B-4$ choices of $y$ for each $f$. The noncollinear divisor has a unique effective representative by Riemann–Roch, so these choices yield distinct classes for fixed $z$. With $B=\Theta(\sqrt p)$ this gives $\sum_z |S_z|(|S_z|-1)=\Theta(B^2N^3)$. For uniform generators both counts thus occur together. The envelope itself cannot maintain its small-probability guarantee past those thresholds solely from menu size. In particular at $\alpha=1/6$ any positive increase in the work exponent makes that worst-case pair estimate grow. This concerns the envelope, which sums many potential hits. It supplies no matching success construction or lower bound on actual success probability.

See [the independent checks](CHECKS.md) for finite models and explicit failures of relaxed premises.
