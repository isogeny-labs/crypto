# A positive angular majorant

Let $G=\mathrm{USp}(6)$, write $e(v)=\exp(2\pi i v)$, and use torus coordinates $x\in(\mathbf R/\mathbf Z)^3$ with eigenvalues $e(\pm x_i)$. Let $\Phi^+$ consist of the nine vectors $2e_i,e_i\pm e_j$ for $i<j$, using $e_i$ for the three basis vectors and taking every $2e_i$. Put
$$
 W(x)=\prod_{\alpha\in\Phi^+}|1-e(\alpha\cdot x)|.
$$
This equals the weight in [the theorem](README.md). Indeed $|1-e(2x_i)|=\sqrt{4-(2\cos(2\pi x_i))^2}$, and the two factors for each pair give the absolute difference of those cosines multiplied by two. The Weyl group consists of signed permutations. By the Weyl integration formula the Haar probability integral of a class function $P$ is
$$
 \mu(P)=\frac1{48}\int_{\mathbf T^3}P(x)W(x)^2\,dx.
$$
Here and below $dx$ is probability measure on the torus.

**Lemma.** For $0<\tau\le1$ there is a class trigonometric polynomial $P_\tau$ satisfying
$$
 {\bf1}_{W\le\tau}\le P_\tau\le2,\qquad
 \mu(P_\tau)\ll \tau^2,\qquad
 \sum_{\lambda}|c_\lambda|\dim V_\lambda\ll\tau^{-6},
 \quad P_\tau=\sum_\lambda c_\lambda\chi_\lambda .
$$
The $\chi_\lambda$ are irreducible characters of $G$. No sign condition on the $c_\lambda$ is needed. [pcc:unverified]

## Kernel

Set $\sigma=\tau^{2/3}$ and $n=\lceil 10/\sigma\rceil$. On the circle use the probability density
$$
 K_n(t)=\frac{\left|\sum_{j=0}^{n-1} e(jt)\right|^4}{(2n^3+n)/3}.
$$
The denominator comes from summing the squares of the triangle coefficients $b_j=(n-|j|)_+$. With $\|t\|$ distance to the nearest integer,
$$
 16\int \|t\|^2 K_n(t)\,dt
 \le\int |1-e(t)|^2 K_n(t)\,dt
 =\frac{\sum_j(b_j-b_{j-1})^2}{(2n^3+n)/3}
 =\frac{2n}{(2n^3+n)/3}\le\frac{3}{n^2}.
$$
Use the product kernel on three circles and denote a sample by $Z$. For $r=\max_i\|Z_i\|$ we have $\mathbf E r^2\le9/(16n^2)$, so $\Pr(r\le\sigma)\ge1-9/1600>1/\sqrt2$. The ordinary Fejér kernel has a second chordal moment of order $1/n$, too large for the argument below.

Let $S=\{W\le\tau\}$, let $S_\sigma$ be its closed max-distance $\sigma$ neighborhood, and set
$$
 B(x)=\Pr(x-Z\in S_\sigma),\qquad P_\tau(x)=2B(x)^2 .
$$
The convolution $B$ is invariant under signed permutations and has coordinate bandwidth at most $2(n-1)$. Hence $P_\tau$ is invariant too, has bandwidth at most $4(n-1)$, lies between zero and two and is at least one on $S$.

## Haar cost, including the tails

Write $d_\alpha(x)=\|\alpha\cdot x\|$ and $m(x)=\min_\alpha d_\alpha(x)$. If $x-Z\in S_\sigma$, then $x$ is within distance $\sigma+r$ of some $y\in S$. Each root distance changes by at most $2(\sigma+r)$. If $m(x)>4(\sigma+r)$, then $d_\alpha(x)\le2d_\alpha(y)$ for every root. Thus $W(x)\le\pi^9 \tau$ by $4d\le|1-e(d)|\le2\pi d$ on $[0,1/2]$.

On $W(x)\le\pi^9\tau$ the integral of $P_\tau W^2$ against uniform torus measure is $O(\tau^2)$ by boundedness. Everywhere else, reaching $S_\sigma$ requires $m(x)\le4(\sigma+r)$. Hence when $m(x)>8\sigma$ it requires $r\ge m(x)/8$. The second moment of $r$ gives
$$
 P_\tau(x)\ll\min(1,\sigma^4/m(x)^4)
$$
on this remaining set, interpreting the bound as constant at zero. Since $W(x)^2\ll m(x)^2$, partition by a minimizing root. Each nonzero integral linear form, including $2e_i$, sends uniform torus measure to uniform circle measure. Integrating each nonnegative bound over the entire torus gives a combined contribution
$$
 \ll\int_0^{1/2} d^2\min(1,\sigma^4/d^4)\,dd
 \ll \sigma^3=\tau^2 .
$$
This proves the Haar estimate. Squaring $B$ matters here. For an unsquared probability, even using the pointwise fourth-power kernel decay gives the integral of $d^2(\sigma/d)^3$ outside the tube, with a logarithmic loss. The bandwidth doubling avoids relying on cancellation in this tail.

## Character cost

For $\rho=(3,2,1)$ let $\Delta_\rho$ be the signed permutation alternant. The Weyl denominator identity gives $|\Delta_\rho|^2=W^2$. Multiplying the invariant polynomial by $\Delta_\rho$ gives an alternating Laurent polynomial of bandwidth $\le4(n-1)+3$. Singular weights have coefficient zero by reflection. Every regular orbit has a unique representative $\lambda+\rho$ with strictly decreasing positive integral coordinates, where $\lambda_1\ge\lambda_2\ge\lambda_3\ge0$. Collecting alternants and applying the Weyl character formula gives the stated finite character expansion, extending by continuity across the walls. All occurring $\lambda_1$ are $O(n)$.

There are $O(n^3)$ such weights, and the Weyl dimension formula has nine positive-root factors, giving $\dim V_\lambda\ll n^9$. Character orthogonality and $0\le P_\tau\le2$ give
$$
 \sum |c_\lambda|^2=\mu(P_\tau^2)\le2\mu(P_\tau)\ll\tau^2 .
$$
Cauchy therefore bounds the dimension-weighted sum by $O(\tau n^{21/2})=O(\tau^{-6})$. Using only boundedness gives the weaker $O(\tau^{-7})$, already sufficient in [the shell calculation](README.md). The constant coefficient in this character basis is exactly the Haar mean. ∎

The representation-theoretic inputs are the Weyl integration, denominator, character and dimension formulas for type $C_3$ and Schur orthogonality. For example see Fulton and Harris, *Representation Theory*, on the symplectic groups and the Weyl formulas. [CHECKS.md](CHECKS.md) distinguishes the finite kernel checks from the analytic majorant.
