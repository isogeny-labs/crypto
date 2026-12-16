# Genus-2 hyperelliptic generalization of the elliptic-net / theta / Gaussian-sum $L[1/2]$ ECDLP method

**Subagent note — 2026-12-15**
**Scope:** assess extending the method of *Elliptic Curve Discrete Logarithms in $L[1/2]$ Time* (Kaiyi Zhang, preprint 2026-12-16) from genus 1 to genus-2 hyperelliptic curves / their Jacobians.

**Deliverables in this directory**
- `genus2_obstruction_note.md` (this note)
- `toy_theta_spurious.py` — a small finite-field check of the main obstruction
- `toy_theta_spurious_output.txt` — its output on four small genus-2 curves

**Bottom line up front.** A naive genus-2 extension fails at the central structural step, not merely at a technical estimate. The genus-1 method uses a scalar elliptic net $W_v$ whose zero set is exactly the relation $R_v = O\in E$. On a genus-2 Jacobian $J$ (an abelian surface), the natural hyperelliptic net vanishes on the **theta divisor** $\Theta\subset J$, a curve of about $q$ rational points, not at the identity $O\in J$ alone. More generally, no nonconstant rational function on an abelian surface has an isolated zero; every scalar gate built from a net can at best be supported on a divisor. Consequently the support-isolation lemma and the gate construction do not generalize directly, and a $q$-sized spurious support is quantitatively fatal (it is exponential in $\log q$, whereas the target $L[1/2]$ time is only $2^{O(\sqrt{\log q\log\log q})}$).

Many other ingredients do generalize: hyperelliptic nets exist (Uchida–Uchiyama), genus-2 division polynomials exist (Kanayama/Uchida/Grant), theta/Kummer and level-$2$ theta coordinates exist, and the rational shell weights, exact lifting, Gaussian-sum evaluation, and window theorems are largely genus-independent. The note separates what transports, what fails, and what a conditional genus-2 theorem would require.

---

## 1. The genus-1 mechanism and where genus enters

In the elliptic preprint, set $n=3+\lceil\log_2 q\rceil$, $X_n=\sqrt{n\log_2 n}$. The main steps are:

1. **Net with exact support.** For points $R_1,\dots,R_s\in E(k)$ (generic), an elliptic net $W_v$ is a rational function of $v\in\mathbb Z^s$ such that
   \[
     W_v=0\iff R_v:=\sum_j [v_j]R_j=O.
     \]
   The normalization uses the Weierstrass sigma function $\sigma$:
   \[
     W_v=\frac{\sigma(\sum_j v_j z_j)}
       {\prod_j\sigma(z_j)^{A_j(v)}
        \prod_{i<j}\sigma(z_i+z_j)^{B_{ij}(v)}} .
     \]
   This uses crucially that on an elliptic curve $\sigma(z)=0\iff z\equiv0\pmod\Lambda$.

2. **Regular multiplication quotient and gate.** For odd $b$, there is a regularized quotient $C_{b,v}$ satisfying
   $W_{bv}=W_v C_{b,v}$ and $C_{bc,v}=C_{b,cv}C_{c,v}$, and a telescoping identity
   \[
     \Omega(v)=\sum_{j<t} C_{b_j,v} W_{(A_{j+1}+A_j)v+2e}
        \prod_{h\ne j,j+1}W_{A_hv+e}^2
   \]
   whose support on the annihilated odd block is exactly $R_v=O$. Proposition 3.2 of the preprint proves this using the Ward/polar identity
   $W_{u+v}W_{u-v}=(x(R_v)-x(R_u))W_u^2W_v^2$
   and the structure of division polynomials.

3. **Sphere query and isolation.** Sum $\Omega(v)$ over integer vectors $x$ with $\sum_j x_j^2=J$, for $i=C+\sum B^j x_j$. The balanced-digit isolation lemma shows that, near the unknown order/solution, only the desired relation contributes to at least one sphere sum. Nonzero sphere sums can be descended one digit at a time.

4. **Nodal degeneration and theta expansion.** Move the whole curve and all points along a one-parameter family to the nodal cubic $y^2+xy=x^3$, using a single Tate parameter $t$ and the Jacobi theta function
   $\Theta(Z,t)=\sum_{l\in\mathbb Z}(-1)^l t^{l(l-1)/2}Z^l$. On this family $W_v$ and $C_{b,v}$ become products of single-variable theta factors with quadratic exponents. A signed cone/reflection pairing reduces each quotient factor to a finite univariate difference.

5. **Shell weights, lifting, Gaussian sums, windows.** Lemma 5.1 replaces a high-dimensional quadratic digit constraint by rational weights using theta functions of the rank-$2$ lattice $L_B$ and a modular-forms degree bound. Section 6 splits a signed cone by slope into at most $d$ affine interval restrictions. Section 7 lifts denominators divisible by $p$ to $\mathbb Z/p^{e+1}\mathbb Z$ and interpolates before dividing. Sections 8–9 evaluate the resulting sums by deterministic lattice Gaussian summation; the single-tape cost analysis gives
   \[
     T\le 2^{O(\sqrt n)}\bigl(Y^{10}+Y^6 n^{d/2}\bigr)
   \]
   with $d\sim \alpha\sqrt{n/\log_2 n}$ and $\log_2 Y\sim n/d$, optimized at $\alpha=\sqrt{12}$.

**Genus-specific points:** steps 1, 2, 4 (and parts of 5's degree bookkeeping tied to division-polynomial degrees). Steps 3, 5's lattice identity, 7's lifting mechanism, 8, 9 are mostly arithmetic and algebraic and do not depend on the curve's genus, provided a scalar weight with the required shape exists.

---

## 2. Genus-2 analogues that do exist

Let $C:y^2=f(x)$ be a genus-2 hyperelliptic curve over a field $k$ of odd characteristic, with $f$ monic squarefree of degree $5$ and unique point $\infty$. Let $J=\operatorname{Jac}(C)$ and embed $C\to J$ by $P\mapsto [P-\infty]$. A point of $J(k)$ has a reduced Mumford representation $(u,v)$ with $u$ monic, $\deg u\le2$, $\deg v<\deg u$, $u\mid f-v^2$.

The **theta divisor** with respect to $\infty$ is
\[
  \Theta=\{[P-\infty]:P\in C\}\subset J
        =\{D-\deg(D)\infty:\ D\text{ reduced of degree}<g=2\}.
\]
In particular the identity $O\in J$ lies on $\Theta$ (it corresponds to $P=\infty$).

### 2.1 Hyperelliptic nets (Uchida–Uchiyama)

L. Uchida and S. Uchiyama, *The Tate–Lichtenbaum pairing on a hyperelliptic curve via hyperelliptic nets* (Pairing 2012, LNCS 7708), define hyperelliptic nets for general genus $g$. For $g=2$ and $P_1,\dots,P_s\in J$ avoiding the poles (denominators), the net values are
\[
  \Phi_v(P_1,\dots,P_s)=
  \frac{\sigma\bigl(\sum_j v_j u^{(j)}\bigr)}
  {\prod_j \sigma(u^{(j)})^{A_j(v)}
   \prod_{i<j}\sigma(u^{(i)}+u^{(j)})^{B_{ij}(v)}},
\]
with the same exponents $A_j(v)=2v_j^2-v_j\sum_i v_i$ and $B_{ij}(v)=v_iv_j$ as in the elliptic case, now with the hyperelliptic Klein sigma function $\sigma:\mathbb C^2/\Lambda\to\mathbb C$ of the genus-2 Jacobian. (The hyperelliptic sigma function is not a simple scalar sigma of one variable: its zero divisor is the theta divisor $\Theta\subset J$.)

They prove a Pfaffian recurrence: for $g=2$, taking $m=6>2^g$, vectors $v^{(i)}\in(\frac12\mathbb Z)^s$ with sums/differences integral, the $6\times6$ matrix
\[
  A_{ij}=\Phi_{v^{(i)}+v^{(j)}}\Phi_{v^{(i)}-v^{(j)}}
  \quad\text{has}\quad \operatorname{pf}(A)=0,
\]
and an addition formula of the shape
\[
  \frac{\Phi_{v+w}\Phi_{v-w}}{\Phi_v^2\Phi_w^2}
   =\mathcal F_2(R_v,R_w),
\]
where $\mathcal F_2(P,Q)=\Phi_{(1,-1)}(P,Q)$ is a rational function on $J\times J$ (a hyperelliptic analogue of $x(P)-x(Q)$). They also give a Tate–Lichtenbaum pairing formula and a double-and-add algorithm for $W(m,0),W(m,1)$.

**Critical fact.** For $v\ne0$ and on the open set where all denominator factors are nonzero,
\[
  \Phi_v(P_1,\dots,P_s)=0
  \iff \sum_j [v_j]P_j\in\Theta,
\]
not $\iff \sum_j[v_j]P_j=O$. The denominator factors vanish when some $u^{(j)}\in\Theta$ or $u^{(i)}+u^{(j)}\in\Theta$; these are excluded in the definition.

In rank one, with one point $P$ and $v\in\mathbb Z$, the hyperelliptic net is just the genus-2 division polynomial
\[
  \Phi_v(P)=\frac{\sigma(v u_P)}{\sigma(u_P)^{v^2}},
  \qquad \operatorname{div}(\Phi_v)=[v]^*\Theta-v^2\Theta .
\]
Its zeros are the full curve $[v]^{-1}\Theta$, not the finite kernel $J[v]$.

### 2.2 Genus-2 division polynomials and multiplication formulae

Division polynomials $\phi_m$ on $J$ exist (Grant 1990; Kanayama 2005/2010; Uchida 2011; de Jong–Müller 2013; see also recent explicit Mumford-coordinate formulas). They are rational functions on $J$ satisfying
\[
  \operatorname{div}(\phi_m)=[m]^*\Theta-m^2\Theta,
  \qquad
  \phi_{mn}(z)=\phi_m(nz)\,\phi_n(z)^{m^2},
  \qquad
  \frac{\phi_m(u+v)\phi_m(u-v)}{\phi_m(u)^2\phi_m(v)^2}
  =\mathcal F_m(\dots).
\]
They are expressible in the $\wp$-functions (second and third logarithmic derivatives of the hyperelliptic sigma function), which in turn are polynomial/rational functions of Mumford coordinates $(u,v)$. Uchida's formulas require inverting a fixed integer $D$ (conjecturally $D=1$); the standard formulas use $2$ invertible in the easiest presentation.

Again, $\phi_m(P)=0\iff [m]P\in\Theta$, not $[m]P=O$. The kernel $J[m]$ has codimension $2$ in $J$; it is not the zero divisor of one rational function.

### 2.3 Kummer surface and theta coordinates

For genus 2, $J/\{\pm1\}$ is the Kummer surface $K$, a quartic in $\mathbf P^3$ (for odd characteristic) with $16$ nodes corresponding to $J[2]$. Level-2 and level-4 theta coordinates provide rational maps between Mumford coordinates and theta coordinates on $K$ or $J$ (Cosset–Robert; Chudnovsky–Chudnovsky; Gaudry). Scalar multiplication and addition are flexible and fast in theta coordinates.

However:
- $K$ is a surface; the image of $O$ is one of the $16$ nodes (a point, codimension 2).
- A single rational function on $K$ has a curve as zero divisor, not a point.
- The theta coordinates give a **vector** embedding (four level-2 theta-square coordinates, up to scaling), so equality with $O$ is three independent conditions on the projective point, not one.

Thus Kummer/theta coordinates are useful for arithmetic and maybe for a multi-equation identity test, but they do not by themselves supply the scalar support weight used by the summation method.

---

## 3. Exact obstructions

### O1. Theta divisor versus identity (main obstruction)

For a genus-2 curve over $k=\mathbb F_q$ with unique rational point at infinity,
\[
  \Theta(\mathbb F_q)=\{O\}\cup\{[P-\infty]:P\in C(\mathbb F_q)\},
\]
because every degree-$<2$ reduced divisor has degree $0$ or $1$. Since the Abel map $P\mapsto[P-\infty]$ is injective on $C$,
\[
  |\Theta(\mathbb F_q)|=|C(\mathbb F_q)|=q+1+O(\sqrt q)
\]
by the Hasse–Weil bound. By contrast, $|J(\mathbb F_q)|\approx q^2$.

If $J(\mathbb F_q)$ has prime odd order $r\approx q^2$ (the cryptographically generic case), then $J(\mathbb F_q)=\langle P\rangle$ is cyclic and the map $i\mapsto iP$ is a bijection $\mathbb Z/r\to J(\mathbb F_q)$. For fixed $Q$, the set
\[
  \{i\in\mathbb Z/r:\ iP-Q\in\Theta\}
\]
has cardinality $|\Theta(\mathbb F_q)|=q+O(\sqrt q)$: the condition $iP\in Q+\Theta$ is satisfied by one index for every rational point of the translated theta divisor. If $Q$ is in the image of the relevant line, one of these indices is the true discrete logarithm; the other roughly $q$ indices are **false positive relations**.

This is not a small constant or a negligible probability: it is a deterministic $q$-sized spurious support. Since $q=2^{\log_2 q}$ whereas an $L_q[1/2]$ time bound is only $2^{O(\sqrt{\log q\log\log q})}$, even listing or sieving the false witnesses costs $q$, i.e. the generic square-root/exponential scale, destroying the $L[1/2]$ gain.

The toy script `toy_theta_spurious.py` verifies this directly in small examples. For curves with cyclic full Jacobian:
- $y^2=x^5+x^2+1$ over $\mathbb F_7$: $|J|=84$, $|\Theta|=11$; every generator of order $84$ has exactly $10=|\Theta|-1$ nonzero multiples lying in $\Theta$.
- $y^2=x^5+x^3+2x+1$ over $\mathbb F_7$: $|J|=39$, $|\Theta|=7$; every generator has exactly $6$ nonzero theta hits.
- Index-$2$ subgroups over $\mathbb F_{11}$ have $6$–$8$ hits, consistent with $|\Theta|-1=17$ spread over two cosets.

The same phenomenon occurs for rank-2 searches: for each index $i$, $iP-Q$ varies through $J(\mathbb F_q)$, and membership in $\Theta$ is a codimension-1 condition with density $|\Theta|/|J|\sim1/q$.

### O2. Why no scalar algebraic gate can repair this naively

The obstruction is algebraic-geometric, not just a defect of the particular net formula. On an irreducible algebraic surface $J$ of dimension $2$, any nonzero rational function $f$ has a divisor $\operatorname{div}(f)$ of pure codimension $1$; its zero locus on $J$ is a curve (if nonempty). It can never be a single point as a geometric zero locus. If $f$ is defined over $\mathbb F_q$ and has small/algebraically controlled degree, its zero curve has $\asymp q$ rational points (by Weil bounds for components defined over $\mathbb F_q$), so among $\approx q^2$ rational group elements it vanishes on a whole fraction $\sim1/q$.

The elliptic-net gate is special because $J=E$ has dimension $1$, so points are codimension $1$. On a Jacobian of dimension $g=2$ one needs at least $g=2$ independent equations (or a genuine zero-dimensional scheme) to cut out $O$. The net/division-polynomial machinery only supplies one equation (membership in a theta translate).

### O3. Regularized quotient, Ward identity, and telescoping fail to have the required support

In genus 1, the quotient $C_{b,v}$ is regular and its zero/nonzero pattern combined with $W_v$ gives the support of the gate $\Omega(v)$: on an annihilated block one uses $W_{Mv}=0$ and $W_v=0\iff R_v=O$ to show $\Omega(v)\ne0\iff R_v=O$.

In genus 2:
- $W_v=\Phi_v$ vanishes on the whole curve $[v]^{-1}\Theta$ (plus poles on other theta translates), not on $[v]^{-1}\{O\}$.
- The quotient $\phi_b(vP)\cdot \Phi_v^{b^2-1}$ is a rational function with zeros/poles along theta translates; its regularization at a point of $\Theta$ involves a ratio of sections vanishing on different curves. It no longer has the clean "quotient vanishes unless relation" dichotomy.
- The genus-2 hyperelliptic recurrence is a Pfaffian identity of size $6$ (or larger for higher rank), not the simple three-term Ward identity. A telescoping identity with exactly the desired support would have to be derived anew, and even if a telescoping identity existed it would be supported on unions/intersections of theta-translated curves unless a genuine identity-cutting construction is added.

### O4. Input points on the theta divisor and exclusion counts

The hyperelliptic net normalization requires
$P_i\notin\Theta$ and $P_i+P_j\notin\Theta$ so that the denominator sigma factors do not vanish (or require a confluent regularized definition). In the elliptic case the forbidden set is essentially $\{O,\pm P_j\}$, so $O(s)$ shifts avoid it. In genus 2, $\Theta(\mathbb F_q)$ has $\sim q$ points. For worst-case inputs $P,Q$ may lie on $\Theta$ or have sums on $\Theta$; a deterministic shift search that tries $O(\sqrt n)$ shifts is not automatically guaranteed to avoid a $\Theta$ of size $q$. Even if random inputs avoid $\Theta$ with probability $1-O(1/q)$, the theorem is required to be worst-case for all valid inputs. This requires either a confluent/limit formula for the net at denominator zeros, or a deterministic method to move off the theta divisor (for example converting/choosing another Abel base point or proving small multiples escape), neither of which is in the literature for this purpose.

### O5. Tate nodal degeneration, theta expansion, and lifting in genus 2

The genus-1 Section 5 uses a one-parameter family to the nodal cubic $y^2+xy=x^3$, with one Tate parameter $t$, one-variable Jacobi theta $\Theta(Z,t)$, a scalar Tate curve $S(t)$, and integral power series over $\mathbb Z[[t]]$ (division by $12$ is integral for the chosen coefficients). This yields:
- a scalar sigma/theta expansion with **one** quadratic exponent;
- a signed cone with **one** linear direction/one interval condition per quotient after reflection pairing;
- compatibility with the lifting ring $\mathbb Z/p^{e+1}\mathbb Z[[t]]$.

For genus 2, a stable degeneration of a genus-2 curve is not a one-parameter nodal rational curve with a single node. Maximal (totally degenerate) degeneration gives a stable curve with dual graph of genus $2$ (e.g. two $\mathbb P^1$'s meeting in three nodes, or a Mumford curve), whose generalized Jacobian is a torus $\mathbb G_m^2$; a generic semi-abelian degeneration has toric rank $1$ or $2$ and abelian part of dimension $2-r$. The uniformization is $\mathbb C^2/\Lambda$ with a $2\times2$ period matrix (or two Tate parameters in the split totally degenerate case). The genus-2 sigma function is a multivariate theta-type function times an exponential; in a degeneration its expansion is a **rank-$2$ Siegel theta series**
\[
  \sum_{l\in\mathbb Z^2} (\text{sign})\,t^{Q(l)}\,Z_1^{l_1}Z_2^{l_2}
\]
with a positive-definite binary quadratic form $Q$ (or a product of two univariate thetas only in a split product degeneration, which is a special locus, not the generic input curve). Consequently:
- the cone decomposition has a two-dimensional exponent lattice and more linear inequalities per factor, not the single signed difference of the univariate genus-1 theta;
- one must build an integral Tate/Mumford uniformization over the input field and over $\mathbb Z/p^{e+1}\mathbb Z$, with controlled denominators, before lifting/interpolation applies;
- the pairing/reflection cancellation of the $l=0$ slice becomes a higher-dimensional lattice pairing, and the truncation argument must be redone.

These are substantial but conceptually plausible analytic tasks; they are not the fatal obstruction, but they would involve new lemmas absent from the genus-1 paper.

### O6. Degree, height, and characteristic restrictions

- **Characteristic.** Standard genus-2 Mumford/Cantor arithmetic, theta coordinates of level $2$ or $4$, and many division-polynomial formulas assume $\operatorname{char} k\ne2$ (and sometimes level structures require $\operatorname{char}\nmid 2\cdot\text{level}$). The genus-1 paper handles all characteristics, including $2$ and $3$, using confluent determinant nets and rational residue weights. A genus-2 extension in characteristic $2$ (hyperelliptic models $y^2+h(x)y=f(x)$) would need separate integral models; this is an open technical restriction. Characteristic $3$ may also need care for division polynomials/theta characteristics.
- **Degree/height.** Genus-2 multiplication-by-$b$ has degree $b^4$ on $J$ (dimension 2), even though the theta divisor class scales by $b^2$. The elliptic proof clears denominators with degree $O(b^2)$ in the base coefficients and bound $\deg G\le K\asymp Y^2$ (Eq. (5.4)/(5.6)). For genus 2, one must prove analogous bounds for the regularized theta/division-polynomial quotient: the number of Mumford coefficients grows, division polynomials in the $\wp$-functions have degree/weight growing with $b$, and the denominator clearing exponents must remain $\mathrm{SM}\cdot Y^{O(1)}$ with the same $Y$ powers (or the cost model changes). No such explicit regular-model bound for a genus-2 identity gate is currently proved. This is a necessary estimate, not a known theorem.

---

## 4. What survives unchanged or nearly unchanged

### 4.1 Rational shell weights (Lemma 5.1)

The identity on simultaneous residue classes uses only the rank-$2$ lattice
\[
  L_B=\{(v,w)\in\mathbb Z^2:v+Aw\equiv0\pmod B\}
\]
with Gram matrix $G=2B\begin{pmatrix}B&-A\\-A&1\end{pmatrix}$, theta functions of the finite quadratic module $L_B^h$, and the valence formula for scalar modular forms on $\mathrm{SL}_2(\mathbb Z)$. None of this depends on the curve's genus. It can be reused verbatim, with the same bounds $H_h=\lfloor hN_0^2/12\rfloor$ and polynomial-time construction of rational weights and common denominators, as long as the query sum is still a sum of products of theta-like factors over quadratic digit constraints.

### 4.2 Lifting before division (Section 7)

The lifting mechanism is arithmetic: clear rational denominators of the shell weights, work in $R=(\mathbb Z/p^{e+1}\mathbb Z)[t_0]/(\tilde f)$ with shared lifts of unit series, interpolate, and divide low coefficients. It does not use any elliptic-specific identity except that all factors in the degenerate theta expansion are Laurent monomials in unit bases with integer-valued quadratic exponents, and all negative exponents occur only off the support where cancellation is exact. If a genus-2 identity gate can be expressed in this same class of expressions, the lifting section transports. The extra issue is constructing the integral Tate/Mumford uniformization of O5 over $R$.

### 4.3 Exact integer reconstruction, auxiliary primes, Gaussian sums, window evaluation (Sections 8–10)

These are general algorithms for sums over $\mathbb Z^s$ with positive-definite quadratic Gaussian, quadratic phase, and affine interval restrictions:
- deterministic lattice Gaussian summation Theorem A.1 is dimension-independent up to $2^{O(s)}$;
- proof of Theorem 9.1 (windows) uses only Gaussian smoothing, Poisson summation, interpolation in a shared damping parameter, and short-box shell weights;
- the arithmetic/CRT reconstruction in Section 8 uses polynomial arithmetic and finite-table evaluation, with no curve-specific structure;
- the single-tape locality lemma and splitting into two work regions are algorithmic.

They apply to genus 2 conditional on the input expression having the same shape (a bounded number of factors, positive-definite quadratic forms, and affine interval restrictions). The leading cost changes only through the **number of interval restrictions per query** and the **degree/height bounds** feeding the truncation sizes.

### 4.4 Primary decomposition / order machinery

Point counting on fixed-genus hyperelliptic curves over finite fields is polynomial-time in $\log q$ by Schoof–Pila-style methods, so removing the $2$- and $p$-primary parts and working on the odd prime-to-$p$ block should generalize in principle. The algebraic work of constructing torsion quotient algebras and splitting components is more involved in genus 2 $(J[\ell]\cong(\mathbb Z/\ell)^4)$ but remains polynomial-time for fixed $\ell$ and polynomial-size primes. This is not the bottleneck.

---

## 5. Conditional research theorem and cost model

The analysis above suggests stating a conditional result with explicit hypotheses, rather than claiming an unconditional genus-2 $L[1/2]$ theorem. The following is a **conditional cost model**, not a proved theorem.

### Hypotheses (all unproved for genus 2 at present)

**H1 (Identity gate).** For a genus-2 hyperelliptic curve $C$ over $\mathbb F_q$ (odd characteristic, degree-$5$ model) and generic odd-block points $P,Q$, there exists a rational weight $\Omega_v(P,Q)$ computable from hyperelliptic nets/theta functions such that, for all digit vectors in the search range,
\[
  \Omega_v \ne 0 \quad\Longleftrightarrow\quad [v_1]P+[v_2]Q=O
\]
(on the odd prime-to-$p$ block), with the same isolation behavior as the elliptic gate: no spurious nonzero contributions on the spheres used, and nonzero weight at the true relation.

**H2 (Theta-product expression).** After the same kind of nodal/Tate degeneration, each query sum is a $\mathrm{SM}$-sized sum of expressions that are products of at most $h_0=O(d)$ ordinary theta factors and at most $h_1\le d$ regularized quotient factors, each admitting a line-bundle/theta expansion whose exponent is a quadratic form in a bounded rank ($\le 2$) and whose support on the truncated degrees is described by at most $\gamma$ affine interval/cone conditions per quotient factor. (For the genus-1 proof $\gamma=1$; a rank-$2$ Siegel theta naturally suggests $\gamma=2$ unless a cleverer pairing reduces it.)

**H3 (Degree/height and truncation).** The regularized quotient factors have base-coefficient/denominator degree $O(b^2)$ in the quotient multiplier $b$ (or at worst no worse than the genus-1 $O(b^2)$ bound in the relevant weighted degree), so after clearing and free-basis reduction the interpoland degree $K$ and node count $N$ satisfy
\[
  K,N \le \mathrm{SM}\cdot Y^2,
\]
and the live-array/transfer estimates of Lemmas 10.1–10.4 retain the same $Y$-powers.

**H4 (Integral degeneration/lifting).** There is an integral genus-2 Tate/Mumford degeneration and a shared-lift interpolation procedure over $\mathbb Z/p^{e+1}\mathbb Z$ for the factors in H2, including denominators divisible by $p$ and the exceptional cases where input points or intermediate sums meet the theta divisor.

**H5 (Characteristic and input restrictions).** Either characteristic is restricted to odd primes (at least $p\ne2$), or the required hyperelliptic/confluent nets and integral uniformization are extended to characteristic $2$; and the deterministic exclusion/shift argument avoids the $q$ rational points of the theta divisor or handles them by regularization.

### Conditional cost calculation

Assume H1–H4. Let $r$ be the order of the relevant group (a subgroup of $J(\mathbb F_q)$), let
\[
  N:=\lceil\log_2 r\rceil \sim 2\log_2 q
\]
in the generic genus-2 case $r\asymp q^2$. Use the same rounding rules as the paper with $N$ in place of $n$:
\[
  a=\lceil\sqrt N\rceil,\qquad
  d=\Bigl\lceil\sqrt{\frac{12N}{\lceil\log_2 N\rceil}}\Bigr\rceil,\qquad
  g=\lceil a/d\rceil,\quad B=A_{\rm rad}^2+1,\quad Y=B^g .
\]
The number of nodes/queries is $\mathrm{SM}\cdot Y^2$, the outer array work is $\mathrm{SM}\cdot Y^8$ operations of cost $Y^2$, and the local node calculation costs
\[
  \mathrm{SM}\cdot Y^4\cdot (\text{window cost per interval tuple}).
\]
By Theorem 9.1, a tuple with $d'$ interval restrictions costs
\[
  2^{O(\sqrt N+d'\log\log(N+4))}(1+\log_2(2L)+\log_2(N+2))^{d'}N^{O(1)}
  \le \mathrm{SM}\cdot N^{d'/2},
\]
provided $\log_2(2L)=O(\sqrt{N\log N})$. By H2, $d'\le\gamma d$ with $\gamma=1$ or $2$ in the natural cases. Thus
\[
  T\le \mathrm{SM}\Bigl(Y^{10}+Y^6 N^{\gamma d/2}\Bigr).
\]
Let $d\sim \alpha\sqrt{N/\log_2 N}$. Then $\log_2 Y\sim N/d$ and
\[
  \limsup_{q\to\infty}\frac{\log_2 T}{X_N}
  \le \max\Bigl\{\frac{10}{\alpha},\;
                    \frac{6}{\alpha}+\frac{\gamma\alpha}{2}\Bigr\},
  \qquad X_N=\sqrt{N\log_2 N}.
\]
Optimizing over $\alpha>0$: the second term is minimized at $\alpha=\sqrt{12/\gamma}$ with value
\[
  c_N(\gamma)=\sqrt{12\gamma}
\]
(and at that point the first term is at most the second when $\gamma\le4$). Therefore the conditional time bound in group-order normalization is $L[1/2,\sqrt{12\gamma}]$ in $\log_2 r$ (i.e. $2^{(c_N(\gamma)+o(1))\sqrt{N\log N}}$). Converting to field-size normalization $n=\log_2 q$ uses $N\sim 2n$ and $X_N\sim\sqrt2\,X_n$, giving
\[
  c_q(\gamma)=\sqrt{24\gamma}.
\]

| interval multiplicity per quotient $\gamma$ | conditional constant in $X_N$ (group order) | conditional constant in $X_n$ (field $q$) |
|---:|---:|---:|
| $\gamma=1$ (if a univariate reduction exists) | $\sqrt{12}\approx3.464$ | $\sqrt{24}\approx4.899$ |
| $\gamma=2$ (natural rank-2 Siegel theta) | $\sqrt{24}\approx4.899$ | $\sqrt{48}=4\sqrt3\approx6.928$ |

**Caveats.** This table is only a cost model. It assumes H3 in particular: if the genus-2 quotient degree grows like $b^4$ rather than $b^2$, or if the number/height of ordinary theta factors causes $K,N$ to scale as $Y^\delta$ with $\delta>2$, the powers of $Y$ and the optimal constant change (and can deteriorate significantly). It also assumes the isogeny of ideals/torsion/order machinery has only $\mathrm{SM}$ overhead. None of the H1–H5 hypotheses is currently established for general genus-2 Jacobians.

---

## 6. Possible escape routes and research proposal

Given the obstruction O1/O2, any successful genus-2 extension needs a genuine new idea for isolating $O\in J$ without degree-$\sim q$ machinery. Some candidates, ordered by plausibility:

### Route A (multi-divisor + anisotropic norm / product gates)

On $J$, choose theta-divisor conditions whose rational intersection is small. A natural first pair is $\Theta$ and a theta translate $\Theta+b$ through $O$. For $b=-[T-\infty]$ with $T\in C$, intersection theory on a principally polarized abelian surface gives
\[
  \Theta\cdot(\Theta+b)=\Theta^2=g!=2,
\]
and geometrically the two intersection points are
\[
  O,\qquad [T-\infty]
\]
(the second point is the translate parameter itself, since $[T-\infty]-[T-\infty]=O\in\Theta$ and $O-[T-\infty]=[\iota(T)-\infty]\in\Theta$; the two classes $[T-\infty]$ and $[\iota(T)-\infty]$ are negatives and both lie in the symmetric divisor $\Theta$). If $T$ is a rational Weierstrass point, then $[T-\infty]$ is a nonzero rational $2$-torsion point, and removing the $2$-primary component isolates $O$ on the odd block. A rational Weierstrass point other than $\infty$ is not guaranteed (e.g. $f$ may have no rational root), and if $J(\mathbb F_q)$ has odd order then every rational theta point has odd order. A generic third theta translate through $O$ avoids the finitely many unwanted intersection points, so three translates should generically cut out $O$ among rational points.

Thus, **if** one can build gates $\Omega^{(1)}_v,\Omega^{(2)}_v(,\Omega^{(3)}_v)$ supported (on the rational odd-order subgroup) on theta translates whose intersection is $\{O\}$ in the odd block, then the product
\[
  \Omega_v=\Omega^{(1)}_v\,\Omega^{(2)}_v\,(\Omega^{(3)}_v)
\]
is supported exactly on the relation. Equivalently, over $\mathbb F_q$ one can encode two (or more) conditions in anisotropic quadratic norms such as $f_1^2-\nu f_2^2$ with $\nu$ a nonsquare (or $f_1^2+f_2^2$ if $q\equiv3\bmod4$), whose rational zero set is the intersection $f_1=f_2=0$ although its geometric zero divisor is a curve. (Any quadratic form in at least three variables over a finite field is isotropic, so several conditions must be encoded iteratively by binary norms, not by one sum of squares in many variables.)

**Serious difficulties.** (i) Translated theta functions must still arise from periodic rational nets with usable recurrence/multiplication quotients; the standard hyperelliptic net has zero locus one fixed $\Theta$, not an arbitrary translate. Adding an extra point $T$ with coefficient $1$ changes the recurrence rank and requires $T$ to avoid denominator theta divisors; if $T\in\Theta$ (needed to make the translate pass through $0$) the naive net formula has a zero denominator and requires a regularized/confluent definition. (ii) Products of gates expand into many products of theta factors; the shell/window arithmetic can in principle handle a bounded number of extra factors (absorbed into $\mathrm{SM}$), but the degree/truncation bounds H3 must be reproved. (iii) The resulting zero divisor over the algebraic closure is still a curve; the theta degeneration/expansion is over $\bar k$-geometry, so the signed-cone pairing/reflection argument must be compatible with the norm combination and must not introduce cancellations that destroy the support. This is a substantial new algebraic construction, not a straightforward corollary.

### Route B (vector-valued theta/Kummer equations with a scalar Weil-sum/norm encoding)

Use the two or more independent Mumford coordinates $(u_1,u_0,v_1,v_0)$ (or four Kummer theta coordinates) of $[v_1]P+[v_2]Q$ and encode "all zero" by an anisotropic norm or product. The same issue as Route A appears: the algorithm's summation machinery is built for products of scalar theta factors, not arbitrary polynomial combinations/resultants; also the anisotropic norm has degree $2$ in functions that themselves have divisor degrees growing with the integer indices, and the expansion is no longer a single net product. A possible partial result: for genus-2 curves with a split Jacobian (isogenous to a product of elliptic curves), the problem reduces to two elliptic DLPs and the genus-1 method applies directly (with CRT combining logs). That is a special-family result, not a general genus-2 extension.

### Route C (new analytic character / indicator)

Try to express $\mathbf 1_{R=O}$ on the finite group $J(k)$ using characters or additive Gauss sums over $J(k)$, e.g. a Fourier expansion over the dual group. A character of $J(k)$ of large order has high-degree theta/Miller representation; summing over all characters costs $\approx |J|\approx q^2$. Low-degree rational functions only give divisor conditions by O2. No low-degree scalar character-like function with isolated support is known. This route seems least promising unless combined with a new algebraic representation of the group algebra element $\delta_0$ of small theta rank.

### Proposed work packages (if pursuing this research)

1. **Formalize the obstruction.** Prove a clean no-go statement: any scalar rational function on $J$ coming from a fixed-degree theta/sigma expression has zero locus a divisor with $\asymp q$ rational points; hence a single theta-net zero test cannot isolate $O$ on a prime-order $J(\mathbb F_q)$ in $L[1/2]$ time. This would save others from attempting a direct generalization.
2. **Construct a two-theta identity gate (Route A).** Work out:
   - regularized hyperelliptic nets for translated theta divisors $\Theta+b$, including the case $b=-[T-\infty]$ and the confluent formula at $T$;
   - a telescoping/Pfaffian gate identity whose support is the zero divisor of the translated net (or at least identifies vanishing);
   - prove that the product/anisotropic-norm combination isolates $O$ on the odd-order subgroup using $\Theta\cdot(\Theta+b)=2$ and the $2$-torsion second intersection.
   If this cannot be made to work, Route A fails.
3. **Genus-2 integral Tate/Mumford degeneration.** Choose a stable degeneration (e.g. totally degenerate banana curve or a boundary of a genus-2 Mumford family) and derive explicit integral theta expansions of the gate factors, a higher-dimensional signed-cone/reflection pairing, and the truncation bound. Verify that every quotient factor yields at most $\gamma=2$ interval restrictions (or find a smaller $\gamma$).
4. **Degree/height bounds.** Prove the genus-2 analogues of Lemma 3.1 and Eq. (3.5), obtaining $K,N\le\mathrm{SM}Y^2$ (or determine the true exponent $\delta$ and update the cost model).
5. **Characteristic and exceptional inputs.** Extend to characteristic $2$ or state odd-characteristic restriction; handle $P,Q$ or partial sums lying on theta divisors. Decide whether the algorithm can be made worst-case deterministic for all inputs, or must assume the projected points avoid $\Theta$ and pairwise theta translates.
6. **Toy algebra checks.** Implement hyperelliptic nets/division polynomials for small genus-2 curves over $\mathbb F_q$ (not done here) to verify the translated-theta/Pfaffian identities and the anisotropic-norm support; our present toy check only verifies the theta-support obstruction.

### Feasibility assessment

- **Full unconditional genus-2 $L[1/2]$ theorem via the same architecture:** currently not available; main obstruction is structural (O1–O3). It requires a new identity-isolation mechanism (or a reason the method can work with $q$ false positives, which we do not see).
- **Conditional theorem under H1–H5:** feasible to state and prove once a gate satisfying H1–H4 is supplied; the rest of the genus-1 machinery can be generalized with moderate but nontrivial algebra (the rank-$2$ theta expansion and integral degeneration being the largest technical chores).
- **Special families / split Jacobians:** straightforward reduction to genus 1 (or product of elliptic logs); not a general genus-2 result.
- **Likely cost if a gate exists:** conditional constants $c_N=\sqrt{24}$ in group-order normalization (or larger, e.g. $\sqrt{24}$ vs $\sqrt{12}$ depending on interval multiplicity and degree scaling); still $L[1/2]$ shape and still beats generic $q$ asymptotically, but with a larger constant and substantially more complicated proof.
- **Risk:** high that the scalar-net route cannot isolate identity at all in the required theta-product class; a successful extension may need a genuinely different summation target (multi-equation/anisotropic norm or non-abelian/finite-group Fourier technique) rather than a direct genus-2 rewording of Sections 3–10.

---

## 7. Summary table: genus-1 ingredient vs genus-2 status

| Genus-1 ingredient | Genus-2 analogue | Status |
|---|---|---|
| Weierstrass sigma/nets with $W_v=0\iff R_v=O$ | Uchida–Uchiyama hyperelliptic nets, Klein sigma | Exists, but $W_v=0\iff R_v\in\Theta$ (divisor), **not** $=O$ |
| Regularized multiplication quotient $C_{b,v}$, Ward telescoping gate supported on solution | Genus-2 division polynomials $\operatorname{div}\phi_b=[b]^*\Theta-b^2\Theta$, $6\times6$ Pfaffian recurrence | Exists as theta-divisor quotients; no support-on-identity gate; **fail** |
| Nodal Tate cubic, single parameter $t$, univariate $\Theta(Z,t)$, signed cone/reflection | Stable/Mumford degeneration, rank-$2$ Siegel theta/sigma, rank-2 quadratic exponents and multiple cone inequalities | Plausible but major new analytic/integral work; not done |
| Division polynomial degree $O(b^2)$, $K,N\lesssim\mathrm{SM}Y^2$ | Genus-2 division polynomials in $\wp_{ij},\wp_{ijk}$; theta class scales $b^2$ but map degree $b^4$ | Existence yes; required regular-model degree/height bounds **open** |
| Rational shell weights Lemma 5.1 | Same lattice theta / modular form identity | Transports unchanged |
| Lifting denominators via $\mathbb Z/p^{e+1}\mathbb Z$, shared lifts | Same arithmetic scheme on integral Tate/Mumford factors | Transports conditional on integral degeneration |
| Gaussian-sum theorem, window theorem, single-tape cost | Same general algorithms | Transport unchanged (constants depend on interval count/degree) |
| Primary decomposition, Schoof point counting | Genus-2 Schoof–Pila counting and torsion algebra | Polynomial-time in principle; more complex but not obstruction |
| Works all characteristics including $2,3$ | Standard genus-2 theta/Mumford/division polynomials often need char $\ne2$ | Likely restriction to odd characteristic, or major new confluent/integral work |
| Input exclusions only $O(\sqrt n)$ points | Forbidden theta divisor has $\sim q$ rational points | Worst-case exclusion/regularization issue open |

---

## 8. Toy check details

`toy_theta_spurious.py`:
- Enumerates all reduced Mumford divisors $(u,v)$ over $\mathbb F_p$ for four genus-2 curves, checking $u\mid f-v^2$ and $\deg u\le2$, to obtain the full finite abelian group $J(\mathbb F_p)$.
- Implements Cantor's algorithm (composition + reduction) for $y^2=f(x)$ and verifies group closure/orders.
- Identifies $\Theta(\mathbb F_p)$ as the set of reduced divisors of degree $<2$ (identity plus degree-$1$ divisors), and asserts its cardinality equals $1+\#C_{\rm affine}(\mathbb F_p)=\#C(\mathbb F_p)$.
- For generators of large cyclic subgroups, prints all nonzero multiples $[i]P$ that lie in $\Theta$.

Results (full output in `toy_theta_spurious_output.txt`):
- $C_A:y^2=x^5+x+1/\mathbb F_5$: $|J|=36$, $|\Theta|=6$; $J$ is noncyclic with exponent $6$, subgroup hits $0$–$2$.
- $C_B:y^2=x^5+x^2+1/\mathbb F_7$: $|J|=84$, $|\Theta|=11$; generators of order $84$ have exactly $10=|\Theta|-1$ nonzero theta hits (the subgroup is all of $J$).
- $C_C:y^2=x^5+x^3+2x+1/\mathbb F_7$: $|J|=39$, $|\Theta|=7$; generators of order $39$ have exactly $6=|\Theta|-1$ hits.
- $C_D:y^2=x^5+x^4+x+1/\mathbb F_{11}$: $|J|=220$, $|\Theta|=18$; index-$2$ subgroups have $6$–$8$ hits, roughly half of $|\Theta|-1=17$.

This is exactly the obstruction O1: a theta-divisor zero test has $O(|\Theta|)\sim q$ spurious rational hits on a full cyclic Jacobian, not a unique witness.

---

## 9. References

1. K. Zhang, *Elliptic Curve Discrete Logarithms in $L[1/2]$ Time*, preprint, 16 December 2026 (TeX in `upstream/.../build/`).
2. K. E. Stange, *Elliptic nets and elliptic curves*, Algebra & Number Theory 5 (2011), 197–229.
3. Y. Uchida and S. Uchiyama, *The Tate–Lichtenbaum pairing on a hyperelliptic curve via hyperelliptic nets*, Pairing-Based Cryptography – Pairing 2012, LNCS 7708, Springer (2013), 218–233.
4. Y. Uchida, *Division polynomials and canonical local heights on hyperelliptic Jacobians*, manuscripta math. 135 (2011).
5. D. Grant, *Formal groups in genus two*, J. reine angew. Math. 411 (1990); and *Division polynomials and multiplication formulae of Jacobian varieties of dimension 2*, Math. Proc. Cambridge Philos. Soc. 139 (2005).
6. R. de Jong and J. S. Müller, *Canonical heights and division polynomials*, arXiv:1306.4030 (2013).
7. R. Cosset and D. Robert, *Computing $(\ell,\ell)$-isogenies in polynomial time on Jacobians of genus 2 curves*, Math. Comp. 84 (2015) (theta coordinates and conversion to Mumford coordinates).
8. H. W. Braden, V. Z. Enolskii, A. N. W. Hone, *Bilinear recurrences and addition formulae for hyperelliptic sigma functions*, J. Nonlinear Math. Phys. 12 (2005) (Klein sigma function genus 2).
9. C. Tran, *Addition formulae on Jacobians of hyperelliptic curves: application to cryptography*, PhD thesis (2014) (hyperelliptic nets and theta addition formulae).
10. P. Gaudry, *Fast genus 2 arithmetic based on theta functions*, J. Math. Cryptol. 1 (2007); Chudnovsky–Chudnovsky theta/Kummer arithmetic.
