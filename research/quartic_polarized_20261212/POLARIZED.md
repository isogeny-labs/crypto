# Forcing a plane Jacobian by counting polarized classes

This is a sufficient criterion and a finite application. It uses the ordinary Deligne correspondence with its polarization criterion (Deligne, *Variétés abéliennes ordinaires sur un corps fini*, and Howe, *Principally polarized ordinary abelian varieties over finite fields*), prime ideals in ray classes, and the genus-three Jacobian theorem with arithmetic Torelli. The proof and native checks await mathematical review. [pcc:unverified]

## The criterion

Fix a separable irreducible ordinary Weil sextic $F$ of an absolutely simple threefold over $\mathbf F_p$, $p>3$. Let $\pi$ be a root, $K=\mathbf Q(\pi)$, $w=\pi+\bar\pi$, $k=\mathbf Q(w)$ and
$$
 R=\mathbf Z[\pi,\bar\pi]=B+B\pi,\qquad B=\mathbf Z[w],\qquad \pi\bar\pi=p.
$$
Here $K$ is CM, $k$ its real cubic and $\bar\pi=w-\pi$. Write $H$ for the number of ground-field isomorphism classes of hyperelliptic curves with polynomial $F$. Count $H$ by [rational branch classes](BRANCHES.md) in this application.

Consider a list of invertible fractional $R$-ideals $I_i$ with
$$
 I_i\bar I_i=u_i R,\qquad u_i\in k^\times\text{ totally positive}.
$$
For $i\ne j$ define the minimum
$$
 m_{ij}=\min_{0\ne x\in I_i I_j^{-1}}
 \operatorname{Tr}_{K/\mathbf Q}\big(x\bar x\,u_j/u_i\big).
$$

**Proposition.** If every $m_{ij}>6$ and the list has size $L>H$, there are at least $L-H$ distinct ground-field principally polarized classes with polynomial $F$ that are geometrically nonhyperelliptic Jacobians. In particular the sign orbit contains a plane-quartic Jacobian over $\mathbf F_p$. This holds in **both** compatible parities. The associated curve can have polynomial $F(-T)$.

### A polarized starting module with multiplier ring exactly R

Let $h$ be the monic minimal cubic of $w$, and $\delta=h'(w)(\pi-\bar\pi)$. The trace dual of $R$ is $\delta^{-1}R$. Indeed $B$ is monogenic with trace dual $h'(w)^{-1}B$, and the free quadratic algebra $R/B$ has relative trace dual $(2\pi-w)^{-1}R$ by its monic quadratic relation. Trace transitivity gives the formula without a maximal-order assumption. Also $\bar\delta=-\delta$.

In the ordinary Deligne equivalence an invertible fractional $R$-ideal $A$ gives a lattice with Frobenius $\pi$ and Verschiebung $\bar\pi$. The ordinary splitting at $p$ follows from the relatively prime unit-root and nonunit-root factors over $\mathbf Z_p$. A trace pairing
$$
 E(x,y)=\operatorname{Tr}_{K/\mathbf Q}(\xi\bar x y)
$$
is a principal polarization when $\xi$ is purely imaginary with the required positivity at the three embeddings of the Deligne CM type and $\xi A\bar A=\delta^{-1}R$. The equality gives a perfect integral alternating pairing by trace duality. Frobenius acts with multiplier $p$. We now ensure the signs, which need not hold for the power basis.

Choose a positive integer $M$ with $M\mathcal O_K\subset R$ and $M\mathcal O_k\subset B$. Enlarge it to include the finite conductor of the quadratic abelian extension $K/k$, so its ray modulus with all real places contains that conductor. We seek $\xi=\varepsilon/(\delta v)$ for a global sign $\varepsilon$ and $v\in k^\times$. The CM type specifies one signature for $v$ for each sign. They are opposite. Since the degree of $k$ is odd, choose the one with an even number of negative entries.

By weak approximation take $v_0$ with this signature and $v_0\equiv1$ at the finite modulus. The ray class of $(v_0)$ restricts trivially to $K/k$. By reciprocity the finite contributions at the modulus are trivial and each negative real place contributes complex conjugation. The remaining product is trivial by the even choice. The prime-ideal theorem for ray classes gives a prime $\mathfrak q$ in this class away from the modulus. It splits in $K$ and has generator $v$ with the same signature and congruence as $v_0$ by the definition of ray equivalence. In particular $v\in B$ since $v$ is integral and lies in $1+M\mathcal O_k$.

Contract either prime of $\mathcal O_K$ over $\mathfrak q$ to $A$ in $R$. Away from $M$ the order is maximal, and at primes dividing $M$ both $A$ and $v$ are units locally. Thus $A$ is invertible and $A\bar A=vR$. This proves the starting assertion. The argument requires no search for this auxiliary prime and no choice of a CM type in the code. An arbitrary polarized member with unknown endomorphism order would not suffice for the next step.

### Equality test and descent

Use $A I_i$ with form parameter $\xi/u_i$. They are principally polarized by the same calculation, and their endomorphism orders equal $R$ because they are invertible. A ground-field isomorphism commutes with $\pi$, so on the rank-one $K$-space it is multiplication by some $x\in K^\times$. From $j$ to $i$ the necessary and sufficient conditions are
$$
 xR=I_i I_j^{-1},\qquad x\bar x=u_i/u_j.
$$
For any nonzero element of this ideal ratio, $z=x\bar x\,u_j/u_i$ is totally positive and belongs to $R\cap k=B$. Its real norm is a positive integer. The trace in $K$ is twice the sum of its three real conjugates and is at least six by AM–GM. Equality forces $z=1$. Then $xR\subset I_i I_j^{-1}$ is equality, since the products with their conjugates coincide and the ideals are invertible. Thus length six detects exactly the polarized collisions. This tests isomorphism over the ground field, allowing all automorphisms.

Absolute simplicity makes every vertex geometrically indecomposable. Over the algebraic closure the genus-three Jacobian theorem supplies a smooth curve. Arithmetic Torelli descends the curve and its Jacobian up to the central quadratic sign. For the hyperelliptic locus the involution already induces minus one, so the polarized variety itself is the Jacobian of a ground-field hyperelliptic curve. Polarized isomorphism classes here equal curve classes by Torelli, including descent of the isomorphism. Consequently at most $H$ of our classes can be hyperelliptic. Every remaining vertex supplies a nonhyperelliptic genus-three curve with a smooth canonical plane model over the ground field. See also [the earlier descent argument](https://github.com/isogeny-labs/crypto/blob/aa2026b73867915348cfce37a2408ecad1f1c78c/research/quartic_weil_family_20261211/DESCENT.md).

The bound counts polarized classes on the chosen sign. It gives no count of distinct unpolarized varieties. It also does not select which of the two signs is realized by the descended plane curve.

## Constructing the finite certificates

### Prime ratios of multiplier one

For each auxiliary prime $\ell\ne p$ take the least nonzero simple root $r$ of $F$ modulo $\ell$ with $r^2\ne p\bmod\ell$, if present. Put $s=p/r$ modulo $\ell$. Since $R$ localized at $\ell$ is generated by $\pi$ alone ($\pi$ is a unit), the two distinct simple factors give two $\mathbf Z_\ell$ summands. This is true even if other factors are repeated. The evaluation prime $P_r=(\ell,\pi-r)$ is invertible, its conjugate is $P_s$, and $J_\ell=P_r/P_s$ has multiplier one. Label the identity by 1.

[predict.rs](predict.rs) greedily retains a label exactly when its ratio with every previous label has minimum greater than six. For the ratio of two distinct labels let $n$ be their product. At the second prime reverse the choice of root. Combine the Hensel lifts of the two numerator roots by CRT into $r\bmod n^2$ and put $w_0=r+p/r\bmod n^2$. An element $b/n$ of the desired ratio has $b\in R$ and satisfies

1. modulo $n$ it lies on the conjugate eigenline at each prime,
2. its value at the lifted numerator root is zero modulo $n^2$.

Indeed the required valuations of the numerator are two at the numerator factor, zero at its conjugate and at least one throughout the other factors. These are lower bounds. This describes the entire lattice, with no restriction at primes away from $n$ other than integrality.

Use basis $1,w,w^2,\pi,w\pi,w^2\pi$. A generator of the line modulo $n$ is
$$
 (\pi-r)\big(w^2+(w_0+a)w+w_0^2+aw_0+b_F-3p\big),
$$
where $a,b_F$ are the first two nonleading coefficients of $F$. The quadratic is the synthetic quotient of $h$ by $X-w_0$ modulo $n$. It separates the simple real factor, and $\pi-r$ kills its numerator summand. The last coordinate is one. Adjust its constant term by a multiple of $n$ to meet the lifted condition. The remaining five rows are $n^2$ and $n(e_i-e_i(r))$ for basis elements at indices one through four. Their triangular determinant together with the line row is $n^6$, as required before dividing by $n$.

### Two exact tests

[ideals.rs](ideals.rs) computes the Gram matrix from cubic Newton sums. Its optional floating-point reduction changes the basis only by integer row additions and swaps. The result is recomputed exactly. For the reduced positive matrix $G$, length at most six implies $|x_i|\le\lfloor\sqrt{6(G^{-1})_{ii}}\rfloor$. Integer principal minors give this finite box. A diagonal six already exhibits a collision.

[verify.rs](verify.rs) treats the basis as an untrusted hint. It changes to powers of Frobenius and conjugate Frobenius and multiplies the numerator by $\pi^2$ locally. It checks divisibility modulo $\ell$ by $F(T)/(T-s)$, and zero at the lifted numerator root modulo $\ell^2$. It computes the trace separately by the sextic Newton sums. The determinant must equal
$$
 \operatorname{disc}(h)^2\left(4p(b_F+p)^2-(c+2pa)^2\right)
$$
by the relative basis discriminant and the norm of $4p-w^2$. The local containments and this equality of covolumes prove equality of lattices. The verifier uses fraction-free elimination with leading minors $D_i$ and $D_{-1}=1$. Completing squares at step $i$ yields a nonnegative summand
$$
 \frac{(D_i x_i+\sum_{j>i} A_{ij}x_j)^2}{D_{i-1}D_i},
$$
where $A_{ij}$ is the current fraction-free pivot row. Bounding each summand by six gives an independent recursive enumeration from the last coordinate to the first. Test the full integral length at the leaves. All native arithmetic is overflow checked. A bad basis hint or arithmetic failure aborts replay.

### Nontrivial multipliers for the last three small groups

[extra.rs](extra.rs) searches $u=x+yw+zw^2$ in coefficient shells through 24, testing total positivity by positivity of all elementary symmetric functions of the three real values. This suffices because the three roots are real and the polynomial for their negatives has strictly positive coefficients. Retain a prime norm $\ell$ and a root $r$ of $F$ at which $u$ vanishes and $r^2\ne p$. The checks below use these explicit successes.

| Field / ID | $u$ | Norm | $r$ | Original labels |
|---|---|---:|---:|---|
|5 / 100|$w^2+2w+2$|557|167|1, 29|
|7 / 105|$w^2+2w-2$|397|63|1|
|11 / 656|$w^2-2w+2$|409|152|1, 29, 41, 97|

The quotient $B/uB$ has prime order and $R/uR$ is its split quadratic algebra by the two distinct roots. Thus $I=P_r$ satisfies $I\bar I=uR$ and is invertible, since its product with its conjugate is principal. To compare $I$ with any old label $J$, restrict the ratio $J^{-1}$ to elements vanishing at $r$ modulo $\ell$. This gives $I/J$ because the denominator primes are distinct from $\ell$. Use the pairing scaled by $1/u$. Its determinant is unchanged since the index $\ell$ contributes $\ell^2$ and the trace scaling contributes $\ell^{-2}$.

At 5 add both $I$ and $I J_{29}$. They are mutually distinct by cancellation and the original comparison. The three new comparisons needed are $I$, $I/J_{29}$ and $I J_{29}$ against the identity with the scaled pairing. At 7 and 11 add just $I$. The independent checker reconstructs $\ell/u$ by Cayley–Hamilton, checks the multiplication identity and positivity, builds the index restriction in a different basis, and repeats the local, determinant and triangular tests. [The resulting lower bounds](multipliers.txt) are respectively 4, 2 and 5 against 3, 1 and 4. No assumption that the initial labels exhausted their group is used.

## Corollary on the geometric endomorphism ring

The construction gives a little more than an orbit statement. Each counted module has multiplier ring **exactly** $R$ and hence that endomorphism ring over the base. Moreover every geometric endomorphism is defined over a finite extension. In this ordinary absolutely simple family every power of Frobenius generates $K$ by the [degree-drop argument](https://github.com/isogeny-labs/crypto/blob/072e9d10d458792637fb07092e8e2055856492d3/research/quartic_parity_20261211/SIMPLE.md). An endomorphism defined over the degree-$n$ extension commutes with $\pi^n$ and therefore with $\pi$. It descends to the ground field. Thus the geometric endomorphism ring is $R$ too. The central sign twist preserves that geometric ring and $\mathbf Z[-\pi,-\bar\pi]=R$.

Every finite-field representative necessarily contains Frobenius and Verschiebung in its endomorphism ring. Hence the plane model obtained from the counting argument has the **smallest possible** geometric ring in this sense. This statement applies to some representative of the orbit. It does not identify the endomorphism ring of any particular equation in the earlier plane tables.

If $H=0$, use the single ideal $R$ in the proposition. No pairwise comparison is needed. Thus the same conclusion holds for all remaining target orbits where the exhaustive branch classification gives no hyperelliptic representative. The five fields have $123+186+767+892+2122=4090$ orbits, with $4090-1934=2156$ such zero cases. The nonzero cases are the ones requiring the finite lower bounds.
