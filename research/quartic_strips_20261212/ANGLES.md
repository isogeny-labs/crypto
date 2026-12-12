# A smaller character cost for intermediate shells

For $0<\tau\le1$ we propose a nonnegative central-even class polynomial on $\mathrm{USp}(6)$ dominating the indicator of $W\le\tau$ with
$$
 \mu(P)\ll\tau^2,\qquad \sum_\lambda |c_\lambda|\dim V_\lambda\ll\tau^{-4}.
$$
Here $\mu$ is Haar probability and $c_\lambda$ are character coefficients. We modify [the two-polynomial argument of #7950](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/ANGLES.md). The relaxed mean avoids a negative moment. [pcc:unverified]

## Smoothing

Write $x$ for the torus coordinates modulo one, $e(z)=\exp(2\pi i z)$ and $d_\alpha(x)=\|\alpha\cdot x\|$ for circle distance. The nine positive roots are $2e_i$ and $e_i\pm e_j$ for $i<j$, using coordinate vectors. The mass from the three normalized roots $2\cos(2\pi x_i)$ is $W=\prod_{\alpha>0}|1-e(\alpha\cdot x)|$ by the cosine difference formula. The invariant probability density is $W^2/48$ on the flat torus.

At width $v$ use the even circle probability kernel
$$
 K_n(z)=\frac{|\sum_{j=0}^{n-1}e(jz)|^4}{(2n^3+n)/3},
 \quad n=\lceil10/v\rceil.
$$
The denominator sums the squares of the coefficients of the squared geometric series. Their first differences have squared sum $2n$, giving the second chordal moment $2n/((2n^3+n)/3)$. A chord dominates four times circle distance. For a draw $Z$ in one or three independent coordinates the maximum distance $r$ therefore satisfies $\Pr(r>v)\le9/1600$ and $\Pr(r\ge h)\ll v^2/h^2$.

Put $a=\tau^{2/3}$ and $s=\tau^{4/9}$. At width $a$ sum $2\Pr(\|\alpha\cdot x-Z\|\le2a)^2$ over positive roots. Convolution with the finite kernel and squaring give bandwidth $O(1/a)$ per line. Evenness gives Weyl invariance. When any $d_\alpha\le a$ the corresponding term exceeds one. Beyond $4a$ the term is $O((a/d_\alpha)^4)$. Each root pushes flat measure to uniform circle measure, including long roots. Using $W^2\ll d_\alpha^2$ gives mean $O(a^3)=O(\tau^2)$ from the strip and its tail together.

Use $S=\{W\le\tau,\ \min d_\alpha\ge a\}$ and its closed max-distance neighborhoods $S_h$. The core polynomial at width $s$ is
$$
 P_2(x)=2\Pr(x-Z\in S_s)^3 .
$$
It is invariant under permutations and coordinate inversions and has bandwidth $O(1/s)$ per coordinate. It dominates on $S$ since $2(1591/1600)^3>1$.

For $x\in S_h$ take a witness in $S$. Each distance changes by at most $2h$. Classify roots according to whether their distance at the witness is at most $4h$. All other chords grow by a bounded ratio.

* With no such root, $W(x)\ll\tau$ so the density alone suffices.
* With exactly one, $W(x)\ll\tau h/a$ since the original chord was at least $4a$.
* With at least two, $W(x)\ll h^2$ by those two chords.

In the last two cases $x$ belongs to a union of root strips of total flat measure $O(h)$. Thus
$$
 \mu(S_h)\ll\tau^2+\tau^2 h^3/a^2+h^5 .
$$
Use boundedness on $S_{2s}$. At distance between $h$ and $2h$ for $h=2^js$, $j\ge1$, the event forces $r\ge h/2$. Cubing gives a factor $O((s/h)^6)$. All three powers sum geometrically, giving mean $O(\tau^2+\tau^2 s^3/a^2+s^5)=O(\tau^2)$. A square with this tail estimate would allow $s^4=\tau^{16/9}$.

## Character support

Each polynomial is bounded by a constant, so character orthogonality gives coefficient Euclidean norm $O(\tau)$. Multiply by the Weyl denominator. A nonzero coefficient requires the regular dominant shifted index in the resulting Fourier support by the alternant formula. On strips the possibilities lie on $w(3,2,1)+k\alpha$ with $|k|\ll1/a$. A long root is perpendicular to four positive roots and a short one to two. Thus at most seven dimension factors grow, giving squared dimension sum $O(a^{-15})$ with the one-dimensional support. On the core there are $O(s^{-3})$ indices with nine growing factors, giving $O(s^{-21})$. Cauchy gives costs
$$
 O(\tau a^{-15/2})=O(\tau^{-4}),\qquad
 O(\tau s^{-21/2})=O(\tau^{-11/3}).
$$
Add and average over the central sign. The mass is sign invariant, so domination and mean persist while odd coefficients disappear. ∎
