# A first-link lower bound for sampled plane-quartic Jacobians

**Result.** In [model L1](MODEL.md), for any constant success probability, the signed linked collector requires cold work
$$
\Omega(p^{5/6}) = \Omega(r^{5/18}),\qquad 5/18-1/4=1/36.
$$
The same bound holds for expected work at constant success. The gap comes from a constraint on the first linked descent row before the first matrix solve. Elimination can be free. The restriction on base width comes from the sampled-base rule itself. The generator is sampled **once per input**, then held fixed across all walk steps and restarts. The conclusion also holds conditionally for all but a vanishing fraction of generators, in the sense specified below.

The theorem concerns a collector that requires a linked row before recovery. It leaves open algorithms that use a different success condition, larger bases, or walk-dependent precomputation. The frozen records let us check the implementation and observed quantities. A finite list of seeded curves cannot certify the distributional assumptions or the exponent.

## Assumptions and accounting

Fix the curve and origin first. For a smooth plane quartic of genus three the Weil bounds give $N=p+O(\sqrt p)$ rational points and $r=p^3+O(p^{5/2})$ for the full Jacobian order. We restrict to prime $r$ and make no assertion about the frequency of such curves. Interpret the asymptotic statements along any unbounded family satisfying these assumptions. The target can be conditional on the generator. Its distribution plays no role in the count.

The base $F$ has size $B=O(\sqrt p)$ including the origin. Condition on a precomputation schedule independent of the generator and target. The dictionary $D_W$ consists of $F$ and **all** residual point labels in the first $W$ possible line attempts. It includes disconnected components, and $|D_W|\le B+2W$. Giving the analysis a superset of the labels covers early stopping. An admitted row has three rational entries, at least one in $F$. A fixed ordered triple denotes at most $s=O(1)$ classes under the allowed conventions. Both the ordinary triple with a canonical offset and the signed triple satisfy this condition. Count repeated entries and all orderings.

Work includes public input checks, base setup, all attempts, graph updates, descent, matrix construction, peeling, reduction, linear algebra, retries and certification. We use only the facts that each line attempt and each descent trial costs at least one unit and that every other cost is nonnegative. In particular, if the surviving matrix at attempt $j$ has dimensions $u_j\times v_j$, the actual matrix cost on those dimensions enters the total. Our inequality still holds upon setting that cost to zero. No lower bound on $u_j$, $v_j$, density or rank is used. Curve generation is part of the input distribution.

## Two ways to obtain a first link

Call a trial linked when all its off-base labels are root-connected immediately **before** insertion. Before the first link in a walk, the trial class at index $i$ is $X+iG$. Each possible starting point has conditional probability at most $1/(r-1)$ given the input and earlier history. For $X=aG+bT$ with fresh independent nonzero uniform scalars, condition on $b$ and use injectivity in $a$. Successive positions are correlated through the fixed stride. At a restart, clear the descent edges and keep the same stride and precomputation schedule.

Define $A$ as the set of classes admitting a triple wholly in $D_W$ with a base entry. For each off-base point $z$, define $S_z$ as the set of classes admitting a triple with $z$ and a base entry, regardless of acceptance by the implementation. These sets are fixed before sampling $G$. Counting the positions of the specified entries gives
$$
 |A|\le 3sB(B+2W)^2,\qquad |S_z|\le 6sBN,\qquad
 \sum_z |S_z|^2\le 36s^2 B^2N^3.
$$

A first linked row either lands in $A$ or contains an off-base label $z$ outside $D_W$. In the second case $z$ already belongs to the graph and its first occurrence must have been an earlier descent insertion in this walk. Thus two distinct trial positions lie in $S_z$. This argument needs no assumption on graph randomness or on the order of components.

**Why the full dictionary matters.** The second bound in [the archived draft](https://github.com/isogeny-labs/crypto/blob/bb66ae924fb0d20d91194d6851eda1de635c4ed4/docs/research/plane-quartic-synthetic-findings.md) uses the size of the initial root component. Restricting the dictionary to that component and the base misses a graph history. Start with an isolated root and a separate edge $u$–$v$. An unlinked row with just $u$ off base joins the whole component to the root. A subsequent row with just $v$ off base is linked and shares no off-base entry with the first descent row. This refutes the root-only implication as a graph statement. It makes no assertion about the realizability of an arbitrary graph history on a particular curve. Using all precomputation labels repairs the argument at the same $O(W)$ scale.

## The finite counting lemma

For an integer $1\le W<r$ and a fixed nonzero generator $g$, put
$$
 H_W(g)=\sum_{z}\sum_{d=1}^{W-1}
 |\{y\in S_z:y+dg\in S_z\}|.
$$
For **each** $g$, the probability of a link by work $W$, including allowed restarts, is at most
$$
 \frac{W}{r-1} \bigl(|A|+H_W(g)\bigr). \tag{1}
$$
Indeed, in a planned prefix of length $m\le W$ at most $m|A|$ starts can hit $A$. For a pair at lag $d$, each eligible earlier value $y$ and earlier index $i$ determine one start $y-ig$. There are at most $m$ choices of $i$. Summing over labels and lags gives at most $m H_W(g)$ additional starts. A candidate pair after an earlier link is harmless overcounting because only the prefix through the first link is needed.

At each start clip its predeclared trial limit to the remaining global budget. Until the first link, completed prefixes pay their whole length. The last clipped prefix fits the remaining budget even if some of it goes unused. Hence the sum of clipped lengths over started prefixes is pathwise at most $W$. Apply the conditional start bound at each reached prefix and sum expectations. This proves (1) even when the next planned length depends on $g$ and preceding failures. Choosing lengths after seeing a fresh start and abandoning a prefix at no cost would invalidate this accounting.

Now sum over possible generators. For each $1\le d<W$, multiplication by $d$ permutes the nonzero group elements. Each ordered pair of different elements of $S_z$ gives exactly one $g$ satisfying the lag equation. Consequently
$$
 \sum_{g\ne0} H_W(g)=(W-1)\sum_z |S_z|(|S_z|-1). \tag{2}
$$
An independent verification of the identity uses the difference counts $c_z(h)=\sum_y 1_{S_z}(y)1_{S_z}(y+h)$. Their sum over all $h$ is $|S_z|^2$ by translation, and $c_z(0)=|S_z|$. Removing zero and reindexing by $h=dg$ gives (2). For a single length-m walk the number of pairs of hits in a set S, summed over starts and nonzero strides, is exactly $\binom m2 |S|(|S|-1)$. For any chosen indices, two distinct hit values determine the unique stride and start by subtraction and division by their nonzero index gap. The [finite checker](src/bin/check.rs) also counts hits by enumerating complete short walks.

## The generator distribution

For a uniform nonzero generator, each atom has mass $1/(r-1)$. The archived sampler instead adds three rational point classes and rejects zero. Model the three points as independent uniform draws with replacement. Let $E$ be their effective divisor of degree three. The sampled class is $[E-3P_0]$.

By Riemann–Roch, $\ell(E)=1+\ell(K-E)$. A special $E$ has a canonical section vanishing on it. The canonical embedding of a smooth plane quartic is the given plane model. Such an $E$ is therefore contained, with multiplicities, in a line section defined over the ground field. Descent to the ground field here follows from the rational linear conditions of vanishing on $E$. Each of the $p^2+p+1$ lines has a section of degree four with at most four degree-three subdivisors, each giving at most six ordered triples. Thus $L=24(p^2+p+1)$ bounds the total number of special ordered triples. Each nonspecial class determines a unique effective divisor, hence at most six ordered triples.

At most $L+6$ triples give the zero class. After conditioning on acceptance, discard special draws at cost at most $\epsilon=L/(N^3-L-6)=O(1/p)$ for sufficiently large $p$. The remaining **subprobability** at each generator is at most $\mu=6/(N^3-L-6)=O(1/r)$. A finite number of independent rejection attempts conditioned on finding a nonzero generator has the same accepted law. In the uniform case set $\epsilon=0$ and $\mu=1/(r-1)$.

## Consequences

Weight (1) by the generator law and apply (2) only to the pair term. The special-draw cost enters once per input. In bounding the pair term the subprobability mass at any fixed generator is at most $\mu$, so its weighted sum of correlations is at most $\mu \sum_{g\ne0}H_W(g)$. With $P_W$ denoting success by cold work $W$,
$$
 P_W \le \epsilon +
 \frac{3sWB(B+2W)^2}{r-1}+
 \frac{36s^2\mu W(W-1)B^2 N^3}{r-1}. \tag{3}
$$
Take $W=\lfloor c p^{5/6}\rfloor$ for a fixed positive $c$. The direct term is $O(c^3)+o(1)$ and the averaged pair term is $O(c^2p^{-1/3})$. For any fixed success threshold $\eta>0$, choose $c$ small enough that the direct term is below $\eta/4$ for large $p$. The remaining terms tend to zero. This proves the claimed lower bound. In particular at $W=O(r^{1/4}\log^k r)$ the direct and pair terms are respectively $O(p^{-1/4}\log^{3k}p)$ and $O(p^{-1/2}\log^{2k}p)$ for fixed $k\ge0$.

**Fixed inputs.** By Markov's inequality the generator mass for which the conditional pair term in (1) exceeds $\eta/4$ is at most $\epsilon+O_\eta(p^{-1/3})$. Outside that exceptional set the success probability by $W$ is below $\eta/2$, with the same generator held fixed even across restarts. This statement conditions on a fixed curve and schedule. For a randomized independent schedule one can average (1) over that schedule before applying Markov. The exceptional set may depend on the schedule or its law. A particular archived generator can pass the nonspecial-divisor check and still have large $H_W(g)$. No pointwise bound for every generator follows from (2).

**Expected cost.** For an algorithm with eventual success probability at least $\eta$, success by $W$ has probability below $\eta/2$. Hence the probability of spending more than $W$ is at least $\eta/2$, and expected cold work is at least $\eta W/2$. This argument applies to the joint distribution, or conditionally on a nonexceptional generator with conditional eventual success at least $\eta$. It covers Las Vegas algorithms by taking $\eta=1$.

**Width dependence.** More generally, writing $B=O(r^\beta)$ for $0\le\beta<1/4$, (3) gives $\Omega(r^{(1-\beta)/3})$ by the same argument. At this scale the pair term is $O(r^{(4\beta-1)/3})$. At $\beta=1/4$ the strict exponent gap vanishes from this calculation. Dropping a quadratic elimination assumption alone does not justify replacing a free width parameter by $\sqrt W$. The measured width schedule supplies the needed restriction independently.

See [the evidence audit](AUDIT.md) for the signed implementation, explicit exclusions and reproducibility instructions.
