# Lowering the explicit constant: exact cost thresholds and an obstruction audit

Scope: deterministic worst-case bit time for ECDLP on arbitrary smooth long
Weierstrass curves over explicit finite fields, as in the 16 December 2026
preprint *Elliptic Curve Discrete Logarithms in $L[1/2]$ Time* (tag
`ec-dlog-sqrt12-v1`).  Write
$n=3+\lceil\log_2 q\rceil$ and $X_n=\sqrt{n\log_2 n}$, so an upper bound
$\log_2 T\le(c+o(1))X_n$ has time constant $c$.  No GRH is used.

## 1. Executive summary

1. **The explicit cost tuple of the current paper is $(A,v,R)=(6,\tfrac12,10)$,
   not $(6,\tfrac12,12)$.**  Equation `(clockfinal)` of `cost.tex` in the
   16 December preprint is
   $$
     T\le 2^{O(\sqrt n)}\bigl(Y^{10}+Y^6 n^{d/2}\bigr),
     \qquad \log_2 Y=\frac{n}{d}+O(\sqrt n).
   $$
   The roadmap `supplement/roadmap/constants.md` of the 15 December preprint
   used $R=12$ from a different small-space recomputation count.  Both tuples
   have the same minimizer $t=\sqrt{12}$ and optimum $\sqrt{12}$, because both
   satisfy $R\le 2A=12$.
2. **In the current model $R=10$, reaching $\sqrt{10}$ requires only $A\le5$
   at $v=\frac12$** (for example $(5,\frac12,10)$ with $t=\sqrt{10}$).  More
   generally, in the current model the exact frontier for $A=6-\delta$,
   $v=\frac12-\varepsilon$ is
   $$
     \sqrt{10}\text{ is attained}\iff (6-\delta)(\tfrac12-\varepsilon)\le\tfrac52
     \iff \delta+12\varepsilon-2\delta\varepsilon\ge1 .
   $$
   In the older $R=12$ model the same target needs
   $5\delta+72\varepsilon\ge6$.
3. The roadmap condition $\delta+16\varepsilon\ge2$ is exact for $c=3$ when
   $R=12$.  With the current $R=10$ it is still sufficient (take $t=4$), but
   it is **not necessary**.  The exact current condition for $c=3$ is
   $$
   \begin{cases}
     \delta+12\varepsilon-2\delta\varepsilon\ge \tfrac32, & 0\le\delta\le1,\\[2pt]
     9\delta+100\varepsilon\ge14, & 1<\delta<6.
   \end{cases}
   $$
   In particular $(6,\frac38,10)$ reaches $3$; and with $v=\frac12$ the
   boundary value is $A=40/9$ (not $A=4$).  The tuple $(4,\frac12,10)$ gives
   $c=5/\sqrt3<3$.
4. **No upstream note proves an unconditional reduction of $A$ or $v$ for
   general inputs.**  The only proved positive reduction I found is the
   conditional/structural one already present in the notes (special families
   and pairing/elimination-number methods), plus the explicit reparameterised
   **effective block size** theorem in Section 5 below.  The main research
   obstacles are isolated in Section 4.
5. **New rigorous special-case corollary.**  If the odd prime-to-$p$ block
   $M$ of $\#E(\mathbb F_q)$ (after removing the $2$- and $p$-primary parts,
   as in `search.tex`) has bit length $b$, the same single-tape proof with
   $b$ replacing $n$ in the search parameters gives
   $$
      \log_2 T\le (\sqrt{12}+o(1))X_b
      \quad\text{and}\quad
      \limsup\frac{\log_2 T}{X_n}\le
      \sqrt{12}\limsup\sqrt{\frac{b\log_2 b}{n\log_2 n}} .
   $$
   Hence $b\le(\gamma+o(1))n$ yields $c\le\sqrt{12\gamma}$: in particular
   $\gamma=5/6$ gives $\sqrt{10}$, $\gamma=3/4$ gives $3$, and
   $\gamma=1/2$ gives $\sqrt6$.  Since $M$ is computable from Schoof's
   $\#E(\mathbb F_q)$, no promise or order input is needed for this statement.
   It does not improve the uniform worst case, where $M$ may have $b=n-O(1)$
   (e.g. prime $\#E$).

---

## 2. Exact cost model and derivation

The 16 December paper records the two contributions (`introduction.tex` table
and `cost.tex`, Lemmas `lem:arrays`, `lem:nodework`, `lem:locality`):

| stage | count | cost per item | total |
| --- | ---: | ---: | ---: |
| dense-array / outer work | $Y^8$ | $Y^2$ (live bits, single-tape locality) | $Y^{10}$ |
| local node evaluation | $Y^2$ | $Y^4 n^{d/2}$ | $Y^6 n^{d/2}$ |

All entries suppress $2^{O(\sqrt n)}$ factors.  The first row includes the
$K^4+NK+N^3$ outer arithmetic with $K,N\le Y^2 2^{O(\sqrt n)}$ and the
single-tape movement charge $(G+N_0+1)(1+S+S_0)$ with
$G\le 2^{O(\sqrt n)}Y^8$, $S\le 2^{O(\sqrt n)}Y^2$.  The second row is
$N_0\le 2^{O(\sqrt n)}Y^2$ nodes times the local bound
$L_0\le 2^{O(\sqrt n)}Y^4 n^{d/2}$ (Proposition `proposition:frequencies`
gives at most $2^{O(\sqrt n)}Y^4$ frequency tuples per node, and Theorem
`theorem:windows` costs $n^{(1/2+o(1))d}$ per tuple).  This is precisely the
model in `constants.md` with
$$
  A=6,\qquad v=\frac12,\qquad R=10.
$$

### Proposition 2.1 (optimization of the profile)

For $A,v>0$, $R\ge0$ and $t>0$ put
$F(t)=\max\{A/t+vt,\ R/t\}$.  Then
$$
  \min_{t>0} F(t)=
  \begin{cases}
    2\sqrt{Av}, & R\le 2A,\quad \text{attained at }t=\sqrt{A/v},\\[2pt]
    R\sqrt{\dfrac{v}{R-A}}, & R>2A,\quad \text{attained at }t=\sqrt{\dfrac{R-A}{v}}.
  \end{cases}
$$
Consequently for a target $c>0$ there exists $t>0$ with $F(t)\le c$ if and
only if
$$
  c\ge 2\sqrt{Av}\quad\text{and}\quad
  \bigl(R\le 2A\ \text{ or }\ c^2(R-A)\ge R^2 v\bigr).
\tag{2.1}
$$
(When $R>2A$, the second inequality implies the first since
$R^2/(R-A)-4A=(R-2A)^2/(R-A)\ge0$.)

*Proof.*  $g(t)=A/t+vt$ is strictly convex on $(0,\infty)$ with derivative
$-A/t^2+v$, minimum $2\sqrt{Av}$ at $t_0=\sqrt{A/v}$.  If $R\le2A$, then
$R/t_0=R\sqrt{v/A}\le2\sqrt{Av}=g(t_0)$, so $F(t_0)=2\sqrt{Av}$ and no
smaller value is possible.  If $R>2A$, at $t_0$ the second term exceeds the
first; $R/t$ is decreasing and $g$ is increasing for $t\ge t_0$, while for
$t<t_0$ the maximum is at least $R/t>R/t_0$.  Hence the minimum is unique at
the crossing $g(t)=R/t$, i.e. $vt^2=R-A$, $t=\sqrt{(R-A)/v}$, with common
value $R/t=R\sqrt{v/(R-A)}$.  For (2.1), $F(t)\le c$ is
$t\ge R/c$ and $vt^2-ct+A\le0$; the quadratic interval is nonempty iff
$c^2\ge4Av$, and its upper endpoint is at least $R/c$ exactly in the second
alternative.  (A direct check at $t=R/c$ gives
$vR^2\le c^2(R-A)$.) $\square$

### Corollary 2.2 (current paper and targets)

Write $A=6-\delta$, $v=\frac12-\varepsilon$ with $0\le\delta<6$ and
$0\le\varepsilon<\frac12$.  Then:

* **Current baseline** ($R=10,\delta=\varepsilon=0$): value $2\sqrt{3}=\sqrt{12}$
  at $t=\sqrt{12}$; the two terms are $\sqrt{12}$ and $10/\sqrt{12}< \sqrt{12}$.
* **$c=\sqrt{10}$ in the current model ($R=10$):**  exact condition
  $$
     \delta+12\varepsilon-2\delta\varepsilon\ge1.
  \tag{2.2}
  $$
  In particular $(\delta,\varepsilon)=(1,0)$ (i.e. $A=5$, $v=\frac12$) and
  $(0,\frac1{12})$ (i.e. $A=6$, $v=\frac5{12}$) both attain $\sqrt{10}$.
* **$c=3$ in the current model ($R=10$):** exact condition
  $$
     \begin{cases}
       \delta+12\varepsilon-2\delta\varepsilon\ge\frac32, & 0\le\delta\le1,\\
       9\delta+100\varepsilon\ge14, & 1<\delta<6.
     \end{cases}
  \tag{2.3}
  $$
  Equivalently: $(6,\frac38,10)$ attains $3$ (at $t=4$), while for
  $v=\frac12$ the exact threshold is $A=40/9$ (at $t=10/3$).
* **Older $R=12$ model (`constants.md`):** the $\sqrt{10}$ condition is
  $$
     5\delta+72\varepsilon\ge6,
  $$
  and the $c=3$ condition is exactly the roadmap's
  $$
     \delta+16\varepsilon\ge2.
  \tag{2.4}
  $$

*Proof.*  Since $R=10$:
$R\le2A\iff\delta\le1$.  For $\delta\le1$, (2.1) gives $4Av\le c^2$.
For $c^2=10$,
$$
  4Av-10=2(2\delta\varepsilon-\delta-12\varepsilon+1)
  =-2(\delta+12\varepsilon-2\delta\varepsilon-1);
$$
for $c^2=9$,
$$
  4Av-9=4\delta\varepsilon-2\delta-24\varepsilon+3
  =-2\Bigl(\delta+12\varepsilon-2\delta\varepsilon-\frac32\Bigr).
$$
For $\delta>1$, $R>2A$ and (2.1) gives $R^2v\le c^2(R-A)$.  At $R=10$:
$$
  100v-10(10-A)=-10(\delta+10\varepsilon-1),
$$
and for $c^2=9$:
$$
  100v-9(10-A)=-(9\delta+100\varepsilon-14).
$$
For $c^2=10$ and $\delta>1$ the condition $\delta+10\varepsilon\ge1$ is
automatic, and $\delta+12\varepsilon-2\delta\varepsilon
=\delta+2\varepsilon(6-\delta)\ge\delta>1$, so (2.2) holds throughout the
domain.  For $\delta>1$, (2.3) reduces to the displayed second line.
For $R=12$, $R\le2A$ only at $\delta=0$; the first-line condition at
$\delta=0$ is $\varepsilon\ge1/12$, and the second-line condition
$144v\le c^2(12-A)$ factors as $12[12v-c^2(12-A)]$:
at $c^2=10$ it is $-2(5\delta+72\varepsilon-6)\ge0$, and at $c^2=9$ it is
$-9(\delta+16\varepsilon-2)\ge0$.  The two lines agree at $\delta=0$.
$\square$

The verification script `verify_cost.py` checks these algebraic factors,
the closed form against numerical minimization on a grid of $(A,v,R)$, all
boundary sample tuples, and the block-size constants below.

### Remark on the $R=12$ versus $R=10$ discrepancy

`constants.md` says "only lowering $A$ from six to five, if $R=12$ is still
counted, gives $12/\sqrt{14}$."  In the 16 December paper the first term is
$Y^{10}$, so lowering $A$ to five gives exactly $\sqrt{10}$.  This is the
single most consequential bookkeeping update for the extension.  Lowering
$R$ alone (for instance to the $R=8$ feasible in a modified connection-family
estimate of `residue-space.md` §7) cannot lower $\sqrt{12}$ or $\sqrt{10}$:
as long as $R\le 2A$, $R$ is off the binding branch.  It only relaxes the
mixed $c=3$ threshold slightly (for $v=\frac12$, $R=8$ gives
$4Av\le9$, i.e. $A\le 9/2$, versus $40/9$ at $R=10$).

---

## 3. What would suffice in the current algorithm

From the two-row table, the local sum term is
$Y^{6+o}n^{(1/2+o)d}$.  In exact cost-tuple terms:

* **Sufficient for $\sqrt{10}$:** reduce the total constrained-sum factor
  from $A=6$ to $A\le5$, keeping $v\le\frac12$ and $R\le10$.  Concretely
  either
  (i) reduce the number of node calls $N_0$ from $2^{O(\sqrt n)}Y^2$ to
      $2^{O(\sqrt n)}Y^{1+o(1)}$ (for example by shortening the interpolation
      degree in $t$), or
  (ii) reduce the per-node frequency count $N_f$ from
      $2^{O(\sqrt n)}Y^4$ to $2^{O(\sqrt n)}Y^{3+o(1)}$ while preserving
      all lifting, precision and window estimates.
  Reducing the $Y^4$ frequency product by one power gives $A=5$; then the
  local exponent is $5/t+t/2$ and the outer term is $10/t$, whose maximum
  is $\sqrt{10}$ at $t=\sqrt{10}$.
* **Sufficient for $3$:** either lower $A$ to at most $40/9$ at
  $v=\frac12$ (with $R=10$), or lower $v$ to at most $3/8$ at $A=6$;
  more generally satisfy (2.3).
* **In terms of the shell prefix:** `shell-cutoff.md` §3 proves that if
  for every used modulus and number of coordinates the one-level shortest
  prefix satisfies $m_h\le B^{3/2+o(1)}$ (or each pair of adjacent levels can
  be replaced by a common table of length $B^{3+o(1)}$), with no new cost,
  then the $2g$-level frequency product is $Y^{3+o(1)}$.  In the current
  $R=10$ model this now **directly implies**
  $$
     L_q[1/2,\sqrt{10}]
  $$
  (not merely $12/\sqrt{14}$ as under the old $R=12$ bookkeeping).  To reach
  $A=4$ one would need the corresponding lengths $B^{1+o(1)}$ or
  $B^{2+o(1)}$.  The finite certificates in `shell-cutoff.md` do not prove
  these asymptotic bounds; no proof of them was found.

---

## 4. Audit of the relevant upstream notes

The question was whether any existing note already proves a valid reduction of
$A$ or $v$ for general curves in the current model.  The answer is **no**;
the notes either prove special-case results, are conditional, or give
obstructions.  Summary:

| note | what is actually proved | valid general reduction? | precise gap / obstruction |
| --- | --- | --- | --- |
| `research/joint-windows.md` | common rational shell weights, simultaneous Fourier interpolation and short-box recursion; yields $v=\frac12$, frequency product $Y^4$ | no | supplies the current $Y^4$ and $n^{(1/2+o)d}$ costs; does not shorten them |
| `research/shell-cutoff.md` | dual certificate of minimal prefix for specified lattice/weights; 15 finite systems; superadditivity $m_{h+j}\ge m_h+m_j$; finite table for $B=5,17,37,65$ | no | sufficient $m_h\le B^{3/2+o(1)}$ not proved; finite values do not give an asymptotic bound for growing $B$ or arbitrary $h$ |
| `research/primitive-shells.md` | for arbitrary positive integer quadratic form, quotient automorphisms and joint rearrangements, if all digits are lifted completely and paid by group index times rearrangements, product is $\ge Y^{4-o(1)}$ | no (obstruction) | rules out the usual lattice-change/merge estimate as a route to $A=5$; explicitly does not rule out short non-continuous shell weights or arbitrary joint evaluation |
| `research/common-energy.md` | with four positions sharing total degree, every nonzero coefficient has a short unweighted representation; keeping old cone signs forces some $|k|\gtrsim Y^{3/2}$; cyclically invariant trait weights force some $|k|\gtrsim Y^2$ | no | the weights do not transfer to the short box; §5 states the missing weight/reconstruction conditions explicitly |
| `research/periodic-probes.md`, `divisor-probes.md`, `isolated-probes.md` | reduces unknown-order ECDLP to two periodic sums / a small divisor search; isolated version needs only $d$ long windows | conditional only | correctness reduction is proved; evaluating the product-index sum is left to the next item |
| `research/cubic-convolution.md` | given a deterministic algorithm for a cubic-phase convolution sum in $D_*n^{(v_c+o)d}$ time and $D_*$ space, gets $c\le\max\{\sqrt6,2\sqrt{2v_c}\}$; $v_c=5/4$ gives $\sqrt{10}$, $9/8$ gives $3$, $1$ gives $2\sqrt2$, $3/4$ gives $\sqrt6$; §6 gives a quadratic-algorithm sufficient condition via the kernel size $H\le n^{(\alpha+o)d}$ with $v_c=1/2+\alpha$ (isolated version) | conditional only | **no cubic sum algorithm is proved**; naive enumeration of $\lambda$ costs $\kappa^{m_0}=2^{O(n)}$; the kernel-size bound is not proved for the actual phases (and $Q=\sum u_h^2$ with even $\kappa$ gives the worst-case $H=(\kappa/2)^{m_0}$) |
| `notes/residue-space.md` | streaming interpolation and evaluations; §§1--5 give $R=10$ type estimates, §7 gives $R=8$ under a modified connection family | no (no $A$ or $v$ change) | changing $R$ alone leaves the optimum at $\sqrt{12}$ when $A=6,v=\frac12$; in the current paper $R=10$ already suffices for the $\sqrt{10}$ target once $A=5$ |
| `research/new-support.md` §§7--9 | shorter $Y^{1+o(1)}$ geometric axes via $(b+1)$-decomposition, reducing low frequency product to $Y^{2+o(1)}$ | no | introduces **two** interval constraints per quotient, giving $v=1$ and $(A,v,R)=(4,1,8)$ with constant $4$ (the note itself says this route is $L[1/2,4]$); the $Y^4$ node/frequency combination is not reduced to $A\le5$ at $v=\frac12$ |
| `research/short-characters.md` | in a commutative algebra over $\mathbb F_p$ of fixed dimension/tower, with known elimination number $M$ and $G^M=H^M=1$, multiplicative character sums give candidate $c\le2$ in terms of $\log M$ | not general ECDLP | applies to multiplicative characters (e.g. via a pairing into a field extension); roadmap §3 lists the consequences/exceptions for small embedding degree or large smooth factors.  For a general curve with large prime-order group and large embedding degree there is no pairing representation producing a multiplicative group element in a small algebra; the note does not remove this obstruction |
| `research/smooth-part.md`, `short-intervals.md`, `three-quarter.md`, etc. | improve counting of curve isomorphism classes whose group order has a large smooth factor; reduce remaining block bit length to $\le(\frac34+o)n$ for $c\le3$ | special-case / counted family only | not all curves; exceptions remain; does not change the general worst-case tuple |
| `research/positive-windows.md`, `global-windows.md`, `notes/quadrature-limit.md`, `affine-strips.md` | lower bounds on restricted windows/positive weights/strips | no (obstructions) | model-restricted lower bounds; they do not prove general lower bounds nor construct improvements |

The one place where the notes already contain a *valid* improvement over
$\sqrt{12}$ is the collection of special families (characteristics 2 and 3,
subfields with $\Theta(\sqrt n)$ bit length, small discriminant/smooth
conductor ordinary curves, pairings/elimination-number cases, counted
families with $\sqrt6$ or $\sqrt3$).  Those are already recorded in
`constants.md` §3 and the roadmap/README; they are not general-input
reductions.  In the present note we do not re-prove them.

### Why the natural shortcuts fail (summary of obstructions)

* Saving one $Y$ in the **number of nodes** requires lowering the degree
  $N\le 2^{O(\sqrt n)}Y^2$ of the interpolated polynomial in the lifting
  variable; its dominant terms are $E_*\le Y^2 2^{O(\sqrt n)}$ and
  $K r_0 J_0\le Y^2 2^{O(\sqrt n)}$.  A shorter long-index identity is needed;
  `new-support.md` does shorten individual axes but buys a second interval
  constraint ($v$ doubles), losing more than is gained.
* Saving one $Y$ in **frequency count** requires the product over $2g$
  low levels of one-level shell table lengths to be $Y^{3+o}$ rather than
  $Y^{4+o}$.  `shell-cutoff.md` supplies the exact sufficient condition
  $m_h\le B^{3/2+o(1)}$ (or pairwise $B^{3+o}$) but not a proof;
  `primitive-shells.md` proves that the standard group-index/rearrangement
  estimate cannot give $Y^{3+o}$ under complete digit lifting.
* Saving in **$v$** requires reducing the cost of the $d$ interval
  restrictions in Theorem `theorem:windows`.  The existing note
  `global-windows.md` proves lower bounds for the restricted uniform
  pointwise approximation model, `positive-windows.md` for positive weights,
  and `affine-strips.md` for two-short-coordinate strips; none constructs a
  faster general algorithm.  The periodic-probe reduction would bypass this
  only if the cubic convolution sum has a fast algorithm, which is open.

---

## 5. A proved special-case: effective block size $b$

This section states a rigorous corollary of the current proof.  It does not
change the worst-case constant, but it is an unconditional algorithmic
improvement for inputs whose obstruction lives on a block of bit length
$b=o(n)$, and in particular gives explicit $c\le\sqrt{10},3,\sqrt6$ on
computable subclasses.

### Theorem 5.1 (block-size reparameterization)

Let $E/\mathbb F_q$ and $P,Q\in E(\mathbb F_q)$ be valid input, with
$n=3+\lceil\log_2 q\rceil$ and $X_n=\sqrt{n\log_2 n}$.  Run Schoof's
algorithm to compute $N_E=\#E(\mathbb F_q)$ in polynomial bit time, and
remove the exact powers of $2$ and $p$ as in `search.tex`:
$$
  N_E=2^{a}\,p^{b_0}\,M,\qquad \gcd(M,2p)=1,
  \quad\text{(with $p=2$ removing the $2$-power only once),}
$$
so the only block needing the subexponential search is $M$.  If $M=1$ the
problem is solved in polynomial time.  Otherwise set
$$
  b=3+\lceil\log_2 M\rceil \qquad(1<M<2^b).
$$
Then, for every fixed $\alpha>0$, the same single-tape construction, with
$n$ replaced by $b$ only in the search parameters
$$
  a=\lceil\sqrt b\rceil,\quad
  d=\left\lceil\alpha\sqrt{\frac{b}{\lceil\log_2 b\rceil}}\right\rceil,\quad
  g=\left\lceil\frac{a}{d}\right\rceil,\quad
  B=A_{\rm rad}^2+1,\quad
  A_{\rm rad}=2^{\lceil b/(2a)\rceil},\quad
  Y=B^g,
$$
(all field arithmetic and input lengths remaining those of the original
field $q$), satisfies
$$
  \log_2 T\le
  \left(\max\left\{\frac{10}{\alpha},\frac6\alpha+\frac\alpha2\right\}+o(1)\right)X_b
  +O(\sqrt b+\log n+\log b),
  \qquad X_b=\sqrt{b\log_2 b}.
\tag{5.1}
$$
In particular, taking $\alpha=\sqrt{12}$,
$$
  \log_2 T\le(\sqrt{12}+o(1))\sqrt{b\log_2 b}
  +O(\sqrt b+\log n+\log b),
\tag{5.2}
$$
and therefore
$$
  \limsup_{q\to\infty}\frac{\log_2 T}{X_n}
  \le\limsup\sqrt{\frac{12\,b\log_2 b}{n\log_2 n}}.
\tag{5.3}
$$

### Corollary 5.2 (explicit block-size thresholds)

For any fixed $\gamma\in(0,1]$:
* if $b\le(\gamma+o(1))n$ along a sequence of inputs, then
  $c\le\sqrt{12\gamma}+o(1)$;
* in particular
  $$
  \begin{array}{c|c}
    b\le(\gamma+o(1))n & c\le \\ \hline
    \frac56 n & \sqrt{10}\\
    \frac34 n & 3\\
    \frac12 n & \sqrt6\\
    \frac13 n & 2
  \end{array}
  $$
* if $b=o(n)$ (more generally $b\log_2 b=o(n\log_2 n)$), then
  $\log_2 T=o(X_n)$, i.e. the algorithm is sub-$L[1/2]$ in the field size.

If the order $r=\operatorname{ord}(P)$ is supplied in the input, the same
proof with $b=3+\lceil\log_2 r\rceil$ works (the $2$- and $p$-parts of $r$
are again polynomial by digit recovery), yielding the same bound with
$r$ in place of $M$.  This recovers the older "known order" corollary with an
explicit constant and the current $R=10$ bookkeeping.

### Proof of Theorem 5.1 (parameter check)

We follow the proof of Theorem `theorem:search` in the 16 December paper and
check every place where the field bit length $n$ appears in an exponential.
The paper only uses $n$ in the subexponential section through the following
parameter constraints:

1. $B^a>2^n$, $a=\lceil\sqrt n\rceil$, so that every integer in the search
   range ($<2^n$) has a base-$B$ expansion of at most $a$ digits.  Since
   $M<2^b$ and the base point has order $r\le M$, all integers to be
   represented in the order/logarithm search are $<2^b$; replacing $n$ by
   $b$ gives $B^a>2^b$, $g d\le a+d$, $\log_2 B=b/a+O(1)$, and
   $\log_2 Y=b/d+O(\sqrt b)=X_b/\alpha+O(\sqrt b)$.  The isolation and
   order/logarithm search arguments (`search.tex`, Lemmas `lemma:isolation`
   and `proposition:gate`) use only $r<2^b$ and oddness of $B$.
2. The number of columns is $O(a+gd)=O(\sqrt b)$, so $s=O(\sqrt b)$ and
   $2^s=2^{O(\sqrt b)}$; the truncation parameters satisfy
   $K\le 2^{O(\sqrt b)}Y^2$.  The node count is
   $N\le 2^{O(\sqrt b)}Y^2$ (`lifting.tex`, eq. `(nodes)`), the frequency
   count per node is at most
   $2^{O(\sqrt b)}Y^4$ (`arithmetic.tex`, proof of
   Proposition `proposition:frequencies`, using $g=O(\sqrt{\log b})$ and
   bounding $(8h)^h b^{O(g)}=2^{O(\sqrt{\log b}\log b)}\le 2^{O(\sqrt b)}$),
   and each tuple is bounded as follows.  Theorem `theorem:windows` gives
   $(1+\log_2(2L)+\log_2(n+2))^d n^{O(1)}$ with
   $\log_2(2L)=O(\log_2 Y+\sqrt b)=O(X_b)$ and
   $\log_2(n+2)=O(\log n)$.  If $X_b\ge \log n$, then
   $\log_2(1+O(X_b+\log n))=\tfrac12\log_2 b+o(\log b)$ and the factor is
   $b^{(1/2+o(1))d}$; this gives local cost per node
   $2^{O(\sqrt b)}Y^4 b^{(1/2+o(1))d}$ and total local time
   $2^{O(\sqrt b)}Y^6 b^{(1/2+o(1))d}$.  If $X_b<\log n$, then
   $b=O((\log n)^2/\log\log n)$, so $d=O(\log n/\log\log n)$ and
   $d\log_2(1+O(X_b+\log n))=O(\log n)$; together with
   $Y^{10},Y^6\le 2^{O(X_b)}\le 2^{O(\log n)}$ and the $2^{O(\sqrt b)}$
   and $n^{O(1)}$ overheads this whole regime contributes only
   $O(\log n)$ to $\log_2 T$, which is absorbed in (5.2)'s $O(\log n)$
   term.
3. The single-tape outer charge is $(G+N_0+1)(1+S+S_0)$ with
   $G\le 2^{O(\sqrt b)}Y^8$, $S\le 2^{O(\sqrt b)}Y^2$, $N_0\le 2^{O(\sqrt b)}Y^2$,
   giving $2^{O(\sqrt b)}Y^{10}$.  (The dense arrays have length
   $K,N\le 2^{O(\sqrt b)}Y^2$; the interpolation arithmetic
   $K^4+NK+N^3+O(K+N)\le 2^{O(\sqrt b)}Y^8$ is unchanged.)
4. Field arithmetic, solving for the points/curves, Schoof point counting,
   parsing and output cost at most a fixed power of the input bit length
   $n$, hence contribute $O(\log n)$ to $\log_2 T$.  The auxiliary prime
   sizes and precisions in `arithmetic.tex`/`windows.tex` may involve
   polynomial factors in the original input length, still absorbed in this
   $O(\log n)$ term; all remaining $2^{O(\sqrt b)}$ factors contribute
   $O(\sqrt b)$.  There is no remaining factor $Y^{o(1)}$ hidden in the
   field-size polynomial because the frequency count is now bounded with
   $b$ in place of $n$ as above.

Collecting,
$$
  T\le 2^{O(\sqrt b+\log n+o(X_b))}\bigl(Y^{10}+Y^6 b^{(1/2+o(1))d}\bigr).
$$
Using $\log_2 Y=b/d+O(\sqrt b)$ and
$d\sim\alpha\sqrt{b/\log_2 b}$, so
$\log_2 Y/X_b\to1/\alpha$ and
$(d\log_2 b)/(2X_b)\to\alpha/2$, gives (5.1).  Setting $\alpha=\sqrt{12}$,
where $10/\alpha\le 6/\alpha+\alpha/2=\sqrt{12}$, gives (5.2).  Equation
(5.3) follows after dividing by $X_n$, using
$\sqrt b+\log n+\log b=o(X_n)$ (since $b\le n+O(1)$ and $\log n=o(\sqrt{n\log n})$)
and $X_b/X_n=\sqrt{b\log_2 b/(n\log_2 n)}$.  The same argument with $r$ in
place of $M$ proves the supplied-order variant. $\square$

Remarks:
* The point-counting and primary reductions are done once with the original
  input length; the subexponential search is applied to the projected odd
  block $M$.  This is exactly the decomposition already used in
  `search.tex` ("From now on use the remaining odd block"), only with the
  parameter choice now adapted to the computed size of that block.
* This does not improve the worst-case constant: taking $E$ with a prime
  order $\#E\approx q$ gives $b=n-O(1)$ and (5.3) returns $\sqrt{12}$.
  It is consistent with (and makes explicit the constant in) the
  smooth-part counting of `smooth-part.md`: a $Y$-smooth factor removing
  enough bits to leave a $(\frac34+o)n$-bit block is precisely the
  $\gamma=\frac34$ case giving $c\le3$.

---

## 6. Final status: claims and failures

**Claims proved or verified here**

* The current paper's explicit cost tuple is $(6,\frac12,10)$; its optimum
  is $\sqrt{12}$.
* Exact cost-model thresholds for $\sqrt{10}$ and $3$ under $R=10$ and
  $R=12$ (Corollary 2.2), with symbolic verification in
  `verify_cost.py`.
* In the current model, $A\le5$ at $v=\frac12$ alone suffices for
  $\sqrt{10}$; the shell-cutoff sufficient condition $m_h\le B^{3/2+o}$
  would therefore prove $\sqrt{10}$.  For $c=3$ at $A=6$, $v=\frac38$
  suffices; at $v=\frac12$, $A=40/9$ suffices (sharper than the old $A=4$
  sufficient tuple).
* No existing upstream note proves a general-input lowering of $A$ or $v$.
* Theorem 5.1/Corollary 5.2: a rigorous effective-block-size corollary with
  explicit constants and no extra hypotheses (except the computable
  definition of $M$; or a supplied order for the order variant).

**Failures / open points (not claimed)**

* No proof of $A\le5$ or $v< \frac12$ for arbitrary curves; in particular no
  asymptotic shell-prefix bound $m_h\le B^{3/2+o}$ was proved.
* No cubic-phase convolution algorithm; the periodic-probe/cubic route of
  `isolated-probes.md` / `cubic-convolution.md` remains conditional.
* No new general-input improvement below $\sqrt{12}$: the effective-block
  theorem only improves when the odd prime-to-$p$ block $M$ has bit length
  $b< n-o(n)$, which need not hold (e.g. prime order).
* The separate `short-characters.md` route gives candidate $c\le2$ only after
  reducing to a multiplicative character/elimination-number problem (pairings
  with small embedding degree or listed special cases); it does not cover
  arbitrary large-prime-order curves with large embedding degree.
* Upstream files were not modified; the full 16 December paper proof was not
  re-formalized (only the cost-model algebra and the block-size parameter
  substitution were checked here).

---

## 7. Verification

Run:
```sh
python3 extension/constant/verify_cost.py
```
Output (recorded in this environment):
```
PASS: closed form, numerical cross-check, R=10/R=12 target conditions, sample endpoints, block-size constants
```
The script uses SymPy for exact algebraic factor checks and also performs an
independent golden-section numerical minimization of the profile.
