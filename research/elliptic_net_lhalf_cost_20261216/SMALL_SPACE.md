# Small-space version of the $L_q[1/2,\sqrt{12}]$ elliptic-curve discrete-logarithm bound

Date: 15 December 2026 (workspace date).
Scope: theorem-level analysis only; no upstream sources were modified.

## 0. Result in one paragraph

A deterministic **single-tape** machine with worst-case bit time $L_q[1/2,\sqrt{12}]$
and working space $2^{O(\sqrt n)}$ bits already follows rigorously from the
15 December preprint together with the standard multitape-to-single-tape
simulation: its multitape time bound is
$T\le \SM(Y^{12}+Y^6 n^{(1/2+o(1))d})$ and its space bound is $S\le\SM$ bits, with
$\SM=2^{O(\sqrt n)}$. The simulation multiplies time by at most a factor
$O(S)$ (hence by at most $\SM$), and
$\log_2\SM=O(\sqrt n)=o(X_n)$ does not change the leading constant in
$X_n=\sqrt{n\log_2 n}$. Alternatively, porting the 15 December
recomputation/streaming method into the 16 December single-tape accounting
gives the same small-space bound directly with time
$T\le\SM(Y^{12}+Y^6 n^{d/2})$, while the dense-array 16 December proof has
$T\le\SM(Y^{10}+Y^6 n^{d/2})$ but space $\SM Y^2=2^{\Theta(X_n)}$. The
extra recomputation changes the intermediate $Y^{10}$ term to $Y^{12}$ but
does **not** change the optimized leading constant: at
$\alpha=\sqrt{12}$ both $12/\alpha$ and $6/\alpha+\alpha/2$ equal
$\sqrt{12}$. The only remaining work is if one insists on a literal port
inside the 16 December characteristic-independent rational-weight / $p$-adic
lifting formalism (see Section 4); no obstruction exists for the theorem-level
corollary itself.

---

## 1. Notation and source facts

Let
\[
 n=3+\lceil\log_2 q\rceil,\qquad X_n=\sqrt{n\log_2 n},\qquad
 L_q[1/2,c]=\exp\big((c+o(1))\sqrt{\ln q\ln\ln q}\big)
             =2^{(c+o(1))X_n}.
\]
Write $\SM$ for a factor of the form $2^{O(\sqrt n)}$, with independent
absolute constants across occurrences. Products and fixed powers of $\SM$
are again of the form $\SM$, and
\[
 \log_2\SM=O(\sqrt n)=o(X_n),
 \qquad
 \frac{\sqrt n}{X_n}=\frac1{\sqrt{\log_2 n}}\longrightarrow0.
\]

### 15 December preprint (multitape, small space)

Paths below are relative to the workspace root. In
`upstream/kzoacn-math/preprints/A-deterministic-subexponential-algorithm-for-elliptic-curve-discrete-logarithms-December-15-2026/build/`:

* `introduction.tex`, Theorem 1.1 (`theorem:search`): a deterministic
  **multitape** algorithm satisfies
  \[
    \log_2 T\le(\sqrt{12}+o(1))X_n,\qquad S\le 2^{O(\sqrt n)}\ \text{bits}.
  \]
* `storage.tex`, Section `sec:storage`:
  - streaming geometric interpolation weights take $O(N)$ field operations
    and polynomial working bits (`storage.tex`, lines 5–24);
  - the finite residue formula (`eq:residue`, lines 26–43) replaces coefficient
    truncation by scalar extraction;
  - Lemma `lemma:pernode` (lines 47–87): evaluation of the degree-$K$
    representative of any integer power of
    $U_i,\Theta(U_i,t),\Theta(U_iU_j,t),\gamma,\Lambda(t)$ at a specified
    scalar takes $K^5 n^{O(1)}$ bit time and **$n^{O(1)}$ working bits**;
  - “One outer node at a time” (`eq:transpose`, lines 89–108) computes each
    interpolation node's direct contribution to the final coefficient, so no
    array of $N$ node values and no degree-$K$ coefficient array is stored.
* `cost.tex`, proof of Theorem `theorem:search`, equation `eq:total`:
  \[
    T\le\SM\bigl(Y^{12}+Y^6 n^{(1/2+o(1))d}\bigr),
    \qquad S\le\SM\ \text{bits}.
  \]
  In particular the bound holds on multiple tapes, and the text explicitly
  says that short tables fit in this space even under sequential scans.
* `shells.tex`, Lemma `lemma:shells`, constructs weights in $\F_p$ using
  a choice of $A$ with $p\nmid N_0$ (in odd characteristic: $A$ even and
  $p\nmid B=A^2+1$; in characteristic two: $\epsilon=1$, $B=A^2+A+1$ with
  $3\mid A$). `arithmetic.tex` lifts nonzero field bases and weights to
  integer polynomials, reconstructs a scalar value, and reduces modulo
  $(p,f)$; it does not need a $p$-adic ring.

### 16 December preprint (single tape, dense arrays)

In
`upstream/kzoacn-math/preprints/Elliptic-Curve-Discrete-Logarithms-in-L-half-Time-December-16-2026/build/`:

* `introduction.tex`, Theorem `theorem:search`: a fixed deterministic
  **single-tape** machine has worst-case bit time $L_q[1/2,\sqrt{12}]$ for
  both output formats. Parameters are
  \[
    a=\lceil\sqrt n\rceil,\quad
    d=\Bigl\lceil\sqrt{12n/\lceil\log_2 n\rceil}\Bigr\rceil,\quad
    g=\lceil a/d\rceil,\quad
    B=A_{\rm rad}^2+1,\quad Y=B^g
  \]
  (`search.tex`, `eq:parameters`), so $d\sim\sqrt{12}\sqrt{n/\log_2 n}$ and
  $\log_2Y=(1/\sqrt{12}+o(1))X_n$.
* `cost.tex`, Lemma `lem:arrays`: $N\le\SM Y^2$ nodes,
  $G\le\SM Y^8$ outer short-record operations, retained dense arrays and
  outer data occupy $\SM Y^2$ bits.
* `cost.tex`, Lemma `lem:nodeinput` and `lem:nodework`: one node receives
  at most $\SM$ bits and performs at most $\SM Y^4 n^{d/2}$ short-record
  operations using at most $\SM$ live bits.
* `cost.tex`, Lemma `lem:locality`, `eq:stagecosts`, `eq:clockfinal`:
  \[
    \begin{aligned}
      G&\le\SM Y^8, & S&\le\SM Y^2, & R_0&\le\SM,\\
      N_0&\le\SM Y^2, & L_0&\le\SM Y^4 n^{d/2}, & S_0&\le\SM,
    \end{aligned}
  \]
  and
  \[
    T\le\SM\bigl(Y^{10}+Y^6 n^{d/2}\bigr),
    \qquad \text{occupied tape length}\le\SM Y^2\ \text{bits}.
  \]
* `lifting.tex`, Section `sec:lifting`: rational shell weights with common
  denominator $D_{\rm w}=p^eD'$ ($p\nmid D'$) are handled in
  \[
    M_0=p^{e+1},\qquad
    R=(\Z/M_0\Z)[t_0]/(\widetilde f),
  \]
  using shared lifts of units, interpolation over $R$, then division by
  $p^e$ on the low coefficients after interpolation. `shells.tex`,
  Lemma `lemma:shells`, proves rational weights with a common denominator of
  polynomial bit length, and the example has denominator $3$ (which can be
  divisible by the input characteristic).
* `arithmetic.tex`, Proposition `proposition:frequencies`: at most
  $\SM Y^4$ Gaussian/interval calls per node with $s=O(\sqrt n)$ and
  $\le d$ intervals; `windows.tex`, Theorem `theorem:windows`, and
  `gaussian.tex` give workspace $2^{O(s+d\log\log n)}n^{O(1)}=\SM$.

---

## 2. Proved corollary: small space on a single tape

### Corollary A (small-space single-tape search)

For each of the two output formats (search-only / search with order; see
Remark 2.1), there exists a fixed deterministic single-tape machine solving
the problem on every valid input over $k=\F_q$ in worst-case bit time
\[
 T\le 2^{(\sqrt{12}+o(1))X_n}=L_q[1/2,\sqrt{12}]
\]
and working space
\[
 S\le 2^{O(\sqrt n)}\ \text{bits}.
\]
More generally, for every fixed $\alpha>0$, using $d\sim\alpha\sqrt{n/\log_2 n}$
in the 15 December streaming algorithm gives
\[
 \log_2 T\le
 \left(\max\left\{\frac{12}{\alpha},\,\frac6\alpha+\frac\alpha2\right\}+o(1)\right)X_n,
 \qquad S\le 2^{O(\sqrt n)}\ \text{bits}.
\]

### Proof

**Step 1 (15 December machine and its bounds).**
Take the deterministic multitape algorithm of the 15 December preprint with
the parameters $a=\lceil\sqrt n\rceil$, $d$ as above, $g=\lceil a/d\rceil$,
odd $B$ with $\log_2B=n/a+O(1)$ and $B^a>2^n$, $Y=B^g$. The same parameter
rule as in the 16 December `eq:parameters` is admissible in the 15 December
argument. By 15 December `cost.tex`, equation `eq:total`,
\[
 T_{15}\le\SM\bigl(Y^{12}+Y^6 n^{(1/2+o(1))d}\bigr),
 \qquad S_{15}\le\SM\ \text{bits}.
\]
The two factors in $T_{15}$ come from the streaming evaluation of fixed
bases (`storage.tex`, Lemma `lemma:pernode`: $K^5\le\SM Y^{10}$ per node,
$N\le\SM Y^2$ nodes) and from the Gaussian/interval sums at each node
(Theorem `theorem:windows` together with `arithmetic.tex`).

**Step 2 (multitape-to-single-tape simulation).**
A deterministic $k$-tape Turing machine with total working space $S$ and
running time $T$ can be simulated on one two-sided tape with a fixed finite
number of tracks and alphabet size depending only on $k$: store the $k$
track symbols per cell, mark the $k$ head positions, and simulate each
transition by one sweep over the occupied interval. If $k$ is fixed or
$k\le\SM$, the simulation uses $O(kS)$ cells and $O(kS)$ transitions per
simulated transition, hence
\[
 T_{\rm single}\le C_k\,T_{15}S_{15},\qquad
 S_{\rm single}\le C_k'\,S_{15}.
\]
Both factors are absorbed into the class $\SM$:
\[
 S_{\rm single}\le\SM\ \text{bits},
 \qquad
 T_{\rm single}\le\SM\cdot \SM\bigl(Y^{12}+Y^6 n^{(1/2+o(1))d}\bigr)
 \le \SM\bigl(Y^{12}+Y^6 n^{(1/2+o(1))d}\bigr).
\]
Equivalently, at the level of logarithms,
\[
 \log_2 T_{\rm single}
 \le \log_2 T_{15}+\log_2 S_{15}+O(1)
 = (\sqrt{12}+o(1))X_n+O(\sqrt n)
 = (\sqrt{12}+o(1))X_n,
\]
because $\sqrt n=o(X_n)$.

**Step 3 (evaluating the exponent).**
With $g=\lceil a/d\rceil$ and $\log_2B=n/a+O(1)$,
\[
 \log_2Y=g\log_2B=\frac nd+O(\sqrt n)
 = \left(\frac1\alpha+o(1)\right)X_n.
\]
Also
\[
 \log_2\bigl(n^{(1/2+o(1))d}\bigr)
 = \left(\frac12+o(1)\right)d\log_2 n
 = \left(\frac\alpha2+o(1)\right)X_n.
\]
Therefore
\[
 \frac{\log_2T_{\rm single}}{X_n}
 \le \max\left\{\frac{12}{\alpha},\,\frac6\alpha+\frac\alpha2\right\}
 +o(1).
\]
For every $\alpha>0$,
\[
 \frac6\alpha+\frac\alpha2
 =2\sqrt3+\frac{(\alpha-\sqrt{12})^2}{2\alpha}
 =\sqrt{12}+\frac{(\alpha-\sqrt{12})^2}{2\alpha}
 \ge\sqrt{12}.
\]
At $\alpha=\sqrt{12}$ one has $12/\alpha=\sqrt{12}$ and
$6/\alpha+\alpha/2=\sqrt{12}$. Hence
\[
 \min_{\alpha>0}\max\left\{\frac{12}{\alpha},\,\frac6\alpha+\frac\alpha2\right\}
 =\sqrt{12},
\]
attained at $\alpha=\sqrt{12}$. This proves Corollary A.

**Remark 2.1 (second output format).**
The 15 December theorem statement covers search/nonmembership. Its search
algorithm already computes the base order in each projected block
(`search.tex`, paragraph on removing primary components, retaining the
actual base order $r_j$). To return the order even on failure, add the
instruction already present in the 16 December `search.tex` (continue to
compute the order in every block even after a projected failure, with the
trivial/zero cases handled directly). This changes only the control flow,
not the number of query types, and the query count remains
$\SM$; the same time and space bounds apply.

**Remark 2.2 (model and verification status).**
Both the 15 and 16 December explicit-constant proofs are primarily
AI-generated mathematical arguments awaiting independent review. The Lean
development proves Theorem `thm:formal` for a **different** algorithm with
an unspecified existential constant; neither the 15 December nor the 16
December $\sqrt{12}$ sphere algorithm has end-to-end Lean verification
(16 December `formal.tex`, `cost.tex` “Scope of verification”). Corollary A
inherits exactly the mathematical-proof status of the 15/16 December
manuscripts, not the machine-checked status of Theorem `thm:formal`.

---

## 3. Why the dense single-tape proof is not small-space, and what the 15 December method changes

### 3.1 Space of the 16 December dense single-tape proof

In 16 December `cost.tex`, the machine keeps degree-$K$ coefficient arrays
on the right of the origin, with
\[
 K\le\SM Y^2,\qquad N\le\SM Y^2,\qquad
 S\le\SM(K+N)\le\SM Y^2\ \text{bits}.
\]
Since $\log_2Y\ge cX_n$ for a fixed $c>0$ (at the chosen parameters,
$\log_2Y\sim X_n/\sqrt{12}$),
\[
 \log_2 S=\Theta(\log_2Y)+O(\sqrt n)=\Theta(X_n)
 \quad\Longrightarrow\quad
 S=2^{\Theta(\sqrt{n\log_2 n})},
\]
which is not $2^{O(\sqrt n)}$. Its time advantage is that each node only
needs Horner evaluation of the already stored fixed polynomials plus the
local Gaussian sum, yielding the first term $Y^{10}$ (outer record
operations $G\le\SM Y^8$ times scan length $S\le\SM Y^2$) instead of the
streaming $Y^{12}$.

### 3.2 Mechanism of the 15 December streaming/recomputation proof

The 15 December storage mechanism removes both long objects:

1. **No coefficient arrays:** geometric interpolation weights
   $x_j=\xi^{-j}$ are generated from recurrences
   $(1-\xi^i)p_i=(\xi^N-\xi^{i-1})p_{i-1}$ and
   $d_{j+1}/d_j=(1-\xi^{-j-1})/(1-\xi^{N-1-j})$ in $O(N)$ field operations
   and polynomial space (`storage.tex`, lines 5–24).
2. **No truncation matrix:** the finite residue formula
   \[
     [A(v)]_{\le K}
     =\bigl[[V^m]A(V)\mathcal R_m(f,V)\bigr]_{\le K}
   \]
   with $\mathcal R_m=(f_V/c)\sum_{i=0}^m V^{m-i}(V-f/c)^i$ reduces
   truncated composition to scalar evaluations (`eq:residue`).
3. **Associated scalar evaluations:** Lemma `lemma:pernode` evaluates each
   fixed base power at a scalar using a product grid
   ($O(K^2)$ nodes in $t$, $O(K)$ in each of $S,V_i,V_j$ in the two-point
   case), running in $K^5 n^{O(1)}$ bit time with **$n^{O(1)}$ working
   bits**; no long coefficient list is ever stored.
4. **No node-value array:** `eq:transpose` rewrites the final coefficient
   as a sum over interpolation nodes where each node's contribution is
   computed and accumulated directly:
   \[
     \widehat H(\lambda)\,[S^K]\,
       W_\epsilon(S)(1+S+\cdots+S^K)L_\lambda(t(S)).
   \]
   Thus the $N$ node values are not retained.
5. Only short shell tables and the current lattice Gaussian calculation
   use more than polynomial space; both are $\le\SM$ bits (15 December
   `windows.tex`, Theorem `theorem:windows`, and `gaussian.tex`).

Consequently the 15 December proof has $S\le\SM$ but replaces the dense
$Y^{10}$ term by $Y^{12}=(\text{cost per node }K^5)\times(\SM Y^2\text{ nodes})$.
At $\alpha=\sqrt{12}$ this extra factor costs nothing in the leading
$X_n$-normalized constant because $12/\alpha$ meets the unavoidable
$6/\alpha+\alpha/2$ at its minimum $\sqrt{12}$.

---

## 4. Can the recomputation method be ported directly into the 16 December single-tape accounting?

### 4.1 What is immediate

Yes at the theorem level, either by Corollary A (simulate the 15 December
machine) or by the following direct accounting argument. Remove the
right-hand dense intervals from the 16 December schedule and evaluate one
node at a time with the 15 December streaming primitives. Then the outer
machine has no interval of length $\SM Y^2$; its live data fit in
$\SM$ bits, and each node call also uses $\SM$ bits (the Gaussian and
shell-table workspace) with $N_0\le\SM Y^2$ calls. Applying either the
16 December Lemma `lem:locality` with
\[
 S\le\SM,\quad S_0\le\SM,\quad R_0\le\SM
\]
or the standard single-tape simulation of Section 2 gives
\[
 T\le\SM\bigl(Y^{12}+Y^6 n^{d/2}\bigr),\qquad S\le\SM\ \text{bits}.
\]
The local numerical term $Y^6 n^{d/2}$ is unchanged; only the first term
changes from $Y^{10}$ (stored-array Horner) to $Y^{12}$ (streaming
recomputation). Optimizing over $\alpha$ gives $\sqrt{12}$ again, as in
Section 2.

### 4.2 Additional changes for a literal port inside the 16 December formalism

The 16 December paper changed two components relative to 15 December:

1. **Shell weights:** 16 December `shells.tex` proves a rational identity
   over $\Q$ (Lemma `lemma:shells`) with common denominator possibly
   divisible by the input characteristic; 15 December `shells.tex` instead
   chose $A$ with $p\nmid N_0$ so the weights live directly in $\F_p$,
   with a separate characteristic-two choice $\epsilon=1$.
2. **Division and lifting:** 16 December `lifting.tex` clears denominators
   $D_{\rm w}=p^eD'$, works in
   $R=(\Z/p^{e+1}\Z)[t_0]/(\widetilde f)$, uses one shared lift for all
   occurrences of a unit, interpolates over $R$, and **only after
   interpolation** divides low coefficients by $p^e$. This avoids any
   division by $p$ in $R$ and handles zero/nonunit values of $U(\lambda)$
   by using positive shifts $U^{P+J_0}(U')^{J_0}$.

A literal port of the 15 December streaming/transposition calculation into
the 16 December $R$-valued pipeline therefore requires one of:

* **(a) Field-valued route:** use the 15 December $\F_p$-valued shell
  construction (avoiding $p\mid N_0$) throughout, with the 15 December
  integer reconstruction modulo $(p,f)$, and keep the 16 December search,
  Tate, windows and head-scheduling arguments. This is self-contained only
  after redoing the shell parameter choices and downstream constants; the
  complete 15 December proof already does this, so it is easier to cite it
  directly (Corollary A).
* **(b) $R$-valued streaming lemma:** prove the analogue of 15 December
  Lemma `lemma:pernode` over $R$ with mod-$p^e$ coefficients and geometric
  nodes lifted from $k$, and show that the transposed functional
  `eq:transpose` is $R$-linear so that the factor $p^e$ can be divided at
  the very end. The needed denominators are units at zero
  (16 December `tate.tex` Jacobian and localization; 15 December
  `storage.tex`, lines 60–71, geometric differences $1-\xi^i$ are units
  because $\xi$ has order $>D_1$ in $k^\times$), and positive shifts avoid
  inverses of $U(\lambda),U'(\lambda)$ at nodes. The finite residue
  binomial recurrence uses $p$-adic valuation splitting
  (`storage.tex`, line 43) and needs to be checked over $\Z/p^{e+1}\Z$;
  the only subtle point is verifying that the combined transposed
  functional applied before division preserves the divisibility by $p^e$
  and commutes with reduction mod $p$. This is **not written in either
  upstream source** and is the exact remaining gap for a literal
  16 December lifting-style streaming proof.

### 4.3 Obstruction to keeping the intermediate $Y^{10}$ term in small space

The 15 December streaming scalar evaluation costs $K^5$ per node because
the two-point residue extraction uses a four-dimensional product grid:
$O(K^2)$ nodes on the $t$-axis and $O(K)$ on each of three other axes
($S,V_i,V_j$; `storage.tex`, lines 73–86). No $K^4$ streaming evaluation
of the fixed two-point bases is proved upstream. Thus a small-space literal
port naturally lands on $Y^{12}$ rather than $Y^{10}$. This is not an
obstruction to retaining $L_q[1/2,\sqrt{12}]$, because at
$\alpha=\sqrt{12}$ the $Y^{12}$ term equals the second term $\sqrt{12}$;
it would only matter if one later tried to improve the $n^{d/2}$ term or
the leading constant below $\sqrt{12}$.

---

## 5. Explicit time–space tradeoff

Let $\alpha>0$ be fixed and $d\sim\alpha\sqrt{n/\log_2 n}$. The bounds are:

| method | time bound | space bound | normalized time | normalized log-space |
|---|---|---|---|---|
| 16 Dec dense single tape | $\SM(Y^{10}+Y^6n^{d/2})$ | $\SM Y^2$ bits | $\max\{\frac{10}{\alpha},\frac6\alpha+\frac\alpha2\}+o(1)$ | $\frac2\alpha+o(1)$ |
| 15 Dec streaming / Corollary A | $\SM(Y^{12}+Y^6n^{d/2})$ | $\SM$ bits | $\max\{\frac{12}{\alpha},\frac6\alpha+\frac\alpha2\}+o(1)$ | $O(\sqrt n/X_n)=o(1)$ |

Here normalized time divides $\log_2 T$ by $X_n$ and normalized log-space
divides $\log_2 S$ by $X_n$. For both methods,
\[
 \frac6\alpha+\frac\alpha2
 =\sqrt{12}+\frac{(\alpha-\sqrt{12})^2}{2\alpha}\ge\sqrt{12},
\]
so neither can beat $\sqrt{12}$ by changing $\alpha$; both attain
$\sqrt{12}$ at $\alpha=\sqrt{12}$, where $12/\sqrt{12}=\sqrt{12}$ and
$10/\sqrt{12}=5/\sqrt3< \sqrt{12}$. The dense method gives a genuine
time–space tradeoff in $\alpha$: increasing $\alpha$ shrinks its space
exponent $2/\alpha$ but increases its time constant above $\sqrt{12}$. The
streaming method removes the $Y^2$ space factor completely at no leading
constant penalty.

A quick numerical check is in `cost_check.py`; it confirms the identities
and the minimizing $\alpha$.

---

## 6. Exact remaining gaps / conclusion

1. **Theorem-level corollary is proved now:** deterministic single-tape
   time $L_q[1/2,\sqrt{12}]$, space $2^{O(\sqrt n)}$ bits, for the search
   problem (and with the standard continuation instruction, the joint order
   output). Proof: 15 December multitape algorithm + standard
   multitape-to-single-tape simulation; see Section 2.
2. **No change in leading constant from recomputation:** the 15 December
   streaming time term $Y^{12}$ equals the optimal $\sqrt{12}$ term at
   $\alpha=\sqrt{12}$.
3. **Remaining formal gap for a literal 16 December pipeline port:**
   proving the streaming/transposition evaluation over the $p$-adic ring
   $R=(\Z/p^{e+1}\Z)[t_0]/(\widetilde f)$ with rational shell weights and
   checking that division by $p^e$ can be deferred to the transposed final
   scalar, including at zero/nonunit node bases. Alternatively, use the
   15 December $\F_p$-valued shell construction. Neither is needed for the
   theorem-level small-space corollary because Corollary A already supplies
   it, but both would be required to claim a line-by-line port of the
   16 December `lifting.tex` file rather than of the overall algorithm.
4. **Verification status:** inherited from 15/16 December mathematical
   proofs; no end-to-end Lean proof of the $\sqrt{12}$ algorithm exists
   upstream. Do not confuse with the Lean existential-constant theorem
   `thm:formal`.
