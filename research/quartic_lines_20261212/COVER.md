# Boundary cost from spacing and endpoint products

We use the [translated box lemma of #7920](https://github.com/isogeny-labs/crypto/blob/bc966e44f991ceff5504cb4a8fadc78ff56439d7/research/quartic_sieve_20261212/SIEVE.md), reviewed [here](AUDIT.md). For fixed $\eta>0$ allow the auxiliary primes through $p^\eta$ with any bounded number deleted. Count only separable sextics in the Weil box with **no hit**. A hit is a nonzero simple root modulo an eligible prime $\ell\equiv1\bmod4$ with square different from $p$.

**Lemma.** For $p^{-1/4}\le u\le1$, the number of these triples with $W\le u^2$ is
$$
 O_\eta\big(p^2 u\log p\,(1+\log(1/u))\big).
$$
The bound holds with unrestricted trace and coefficient parity. [pcc:unverified]

Write $H(X)=p^{-3/2}h(\sqrt p X)$ with ordered roots $x<y<z$ in $(-2,2)$. Set
$$
 b=z-x,\quad g=\min(y-x,z-y),\quad J=g(b-g)b,\quad
 P_\pm=|H(\pm2)|,\qquad W=J\sqrt{P_+P_-}.
$$
Reflection in zero preserves $W$ and the hit property, since it sends the sextic to $F(-T)$. We may take $y-x=g$, allowing a factor of two.

## Cost of a translated box

At $v=j/\sqrt p$ for an integer $j$, the three coefficients below the leading one in $h(X+j)$ are
$$
 \sqrt p\,(3v-x-y-z),\quad pH'(v),\quad p^{3/2}H(v).
$$
Use normalized widths $(A,B,C)$, up to absolute constant factors, with $AC=B^2$. Each such box costs $O_\eta(p^2B^2\log p)$ by the lemma with $Q=pB$. In the choices below $A\le1$, $u/2\le B\le1$, so $\sqrt p A\le Q\le p^{3/2} C$ for large $p$ and $\sqrt p A\ge1$. Widths include translated intervals, so a derivative range of length $O(D)$ takes $O(1+D/B)$ boxes.

For a mesh of size $r$ use multiples of $\lfloor\sqrt p\,r\rfloor$ for $j$. All meshes here have $r\ge u$, so any interval of length $R$ needs $O(1+R/r)$ centers, expanding by one step on either side. Endpoints use $j=\pm\lfloor2\sqrt p\rfloor$. The resulting error in the value and derivative is $O(p^{-1/2})$ by bounded coefficients, absorbed even in a constant width comparable to $u^2$.

**Plain endpoint.** Whenever the relevant $P_\pm\le u^2$, center there. Use $(1,u,u^2)$ and split the bounded derivative range into $O(1/u)$ pieces. This costs $O(p^2u\log p)$.

## Short span, $b<1$

At least one endpoint is at distance at least one from every root, so $\max P_\pm\ge1$. Outside the plain endpoint case, $J\le u$. Take the smallest dyadic $S$ in $1,1/2,\ldots$ with $S\ge b$ and $S^3\ge u$, and set $r=u/S^2\le S$. Then $g\le8r$. Indeed either $b>S/2$ and $gb^2/2\le J\le u$, or $S^3<8u$.

Use a mesh of size $r$ on the whole interval. Near $x$ the distances from a mesh point to the three roots are $O(r),O(r),O(S)$. Take $(A,B,C)=(S,Sr,Sr^2)$. The trace width follows by adding distances, the derivative by adding pair products. The cost per scale divided by $p^2\log p$ is
$$
 O((Sr)^2/r)=O(u).
$$
The lower stop on $S$ covers arbitrarily small spans without introducing further scales.

## Long span, $b\ge1$

Use the plain endpoint if $P_+\le u^2$. Otherwise define $\delta=x+2$. Since $z+2\ge1$ and $J\ge g/2$,
$$
 g\sqrt{P_-}\le2u,\qquad
 \delta(\delta+g)\le P_-\le4\delta(\delta+g).
$$
This ties the position of the pair to its gap. Let $G$ be the smallest dyadic power of two at least $\max(g,u)$, so $u\le G\le2$.

**Pair away from the left endpoint, $\delta\ge g$.** Then $g\delta\le2u$. For $g\ge u$ this gives $\delta\le4u/G$ and $G^2\le8u$. For $g<u$ the same bounds follow with an absolute enlargement from $\delta\le4$ and $G<2u$. Use a mesh of size $r=\min(G,1)$ on the restricted interval starting at $-2$ of length $O(u/G)$. Distances to the pair are $O(r)$ and to the remaining root $O(1)$. The widths $(1,r,r^2)$ give a cost per scale, in the same units, of
$$
 O((1+u/(Gr))r^2)=O(u).
$$

**Pair near the left endpoint, $\delta<g$.** Here $|H'(-2)|\ll G$ and $P_-\ll G^2$. Also $P_-\ll(u/G)^2$ by the bound on $g\sqrt{P_-}$ if $g\ge u$, and by boundedness if $g<u$. Put $r=\min(G,u/G)$. Take $(1,r,r^2)$ at the left endpoint and subdivide the derivative range. The cost is
$$
 O((1+G/r)r^2)=O(u),
$$
as $r^2\le u$ and $Gr\le u$. Using $u/G$ alone for the mesh here could overspend when $G$ is small.

There are $O(1+\log(1/u))$ scales in total. Summing proves the lemma. ∎

At $W\le p^{-\alpha}$ this gives a saving of $\alpha/2$ up to logarithms. Separating the six factors one at a time in the earlier argument gave $\alpha/6$. The mixed case in which a pair and an endpoint constraint occur together is essential to the improvement.
