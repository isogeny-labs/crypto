# Removing the reducible relative characters

Throughout, $p$ is a large prime and $\pi$ is an ordinary absolutely simple genus-three Weil number. Write $K=\mathbf Q(\pi)$, $k=\mathbf Q(\pi+p/\pi)$ and $M$ for the normal closure of $K$. We use the actual fields, even when the specified order has large conductor. [pcc:unverified]

## 1. Multiplicities

The six embeddings occur in three conjugate pairs. The Galois action is faithful on them and preserves the pairs, so $G=\mathrm{Gal}(M/\mathbf Q)$ embeds in the group of signed permutations of three letters of order 48. Complex conjugation negates all three axes. The permutation representation on the six embeddings splits into the even part on the three pairs and the odd part $\rho_K$ on the three differences. If $J=\mathrm{Gal}(M/k)$, then
$$
 \rho_K=\mathrm{Ind}_J^G\chi_{K/k},\qquad
 L(s,\rho_K)=\zeta_K(s)/\zeta_k(s),
$$
where $\chi_{K/k}$ is the nontrivial character of the quadratic extension. The identity includes ramified factors by Artin formalism. The odd representation is faithful, since the signed coordinate action records both the permutation and the flips.

For a fixed field $K$ there are $O(1)$ possibilities for $\pi$ at $p$. The principal ideal divides $(p)$ in the maximal order, with at most a bounded number of choices in degree six. Two generators of one such ideal which are Weil numbers have ratio a unit of absolute value one at every embedding, hence a root of unity by Kronecker. Their number is bounded in fixed degree. A fixed isomorphism class of Galois representations of the absolute Galois group determines $M$ by its kernel. It therefore accounts for $O(1)$ fields and $O(1)$ polynomials, since a group of order at most 48 has boundedly many subgroups. This is a multiplicity statement at fixed $p$. Abstractly isomorphic image groups need not give equivalent representations.

## 2. Reducibility detects a quadratic subfield

Over $\mathbf C$ a reducible three-dimensional representation has a one-dimensional constituent $\lambda$. By Frobenius reciprocity $\lambda|_J=\chi_{K/k}$. Hence $\lambda^2$ is trivial on $J$ and has order dividing three because $[G:J]=3$. Then $\lambda^3$ is quadratic, still restricts to $\chi_{K/k}$, and is trivial on $\mathrm{Gal}(M/K)$. Its field $E$ lies in $K$ and is imaginary since complex conjugation acts by minus one. Conversely any quadratic subfield must be imaginary, since the totally real cubic $k$ has no quadratic subfield and contains all real elements of $K$ in the chosen embedding. Thus $K=kE$ and its character gives a constituent by restriction. No group classification is required.

## 3. Discarding all such fields at once

**Lemma.** At fixed $p$ the number of polynomials whose field contains any quadratic field is $O(p^{3/2})$, effectively.

Put $B=N_{K/E}\pi$. It is integral and $B\bar B=p^3$. The inert case is impossible by the norm of the prime above $p$. In the ramified case $(B)$ is the cube of the unique prime of $E$ above $p$, so $B/p$ is integral of norm $p$. In the split case write $(B)=\mathfrak p^i\bar{\mathfrak p}^{3-i}$. For $i=1,2$ again $B/p$ is integral of norm $p$.

For $i=3$ the valuation of $\pi$ at every prime of $K$ over $\bar{\mathfrak p}$ is zero by the norm formula. Since $\pi\bar\pi=p$, its valuations over $\mathfrak p$ are precisely those of $p$. Thus $(\pi)=\mathfrak p\mathcal O_K$ and $\pi^3/B$ is a unit. It has modulus one at every embedding, so some positive power of $\pi$ belongs to $E$. This contradicts $\mathbf Q(\pi^n)=K$ for every $n>0$ by absolute simplicity and ordinary Honda–Tate. The case $i=0$ is conjugate.

Consequently $E$ contains an algebraic integer of norm $p$. It is nonreal since $p$ is not a square. Its integral trace $t$ satisfies $|t|<2\sqrt p$, giving $E=\mathbf Q(\sqrt{t^2-4p})$. This leaves $O(\sqrt p)$ fields. In each, the ideal $(B)$ of absolute norm $p^3$ has at most four possible factorizations above $p$, and there are at most six unit choices per principal ideal.

The monic cubic of $\pi$ over $E$ has the form
$$
 X^3-A X^2+(B\bar A/p)X-B,\qquad A=\mathrm{Tr}_{K/E}\pi .
$$
The second coefficient follows by summing reciprocal roots. Its product with the conjugate cubic is the required sextic. Since $A\in\mathcal O_E$ and $|A|\le3\sqrt p$, at most $O(p)$ choices occur by packing points of mutual distance at least one. This proves the lemma without any discriminant-dependent constant. ∎

## 4. Independent check for one square class

Suppose $E=\mathbf Q(\sqrt{-D})\subset K$, with positive squarefree $D$. For $w=\pi+p/\pi$ the extension $K/k$ is obtained by adjoining $\sqrt{w^2-4p}$. Therefore $4p-w^2=Dv^2$ with $v\in k$. Taking the norm from the cubic gives
$$
 4p(b+p)^2-(c+2pa)^2
 =N_{k/\mathbf Q}(4p-w^2)=D^3(Nv)^2=Dm^2
$$
in the notation of [the theorem](README.md). The norm identity follows by evaluating the real cubic at the two endpoints. Here $m$ is integral since $D$ is squarefree and $D m^2$ is integral for a rational $m$. This calculation is in fields and involves no discriminant identity for a maximal order. It gives a necessary condition only.

For fixed $b$ the right side of $x^2+D m^2=4p(b+p)^2$ is positive for strict roots, with $x=c+2pa$. Each solution yields an element of $\mathcal O_E$, even when $\mathbf Z[\sqrt{-D}]$ is smaller. The number of elements of positive norm $n$ is at most $6d(n)$ by unique ideal factorization and the unit bound. At a split prime of exponent $j$ there are $j+1$ choices, at a ramified or inert prime at most one. This includes nonprimitive solutions. Using $d(4pz^2)\le6d(z^2)$ and $d(z^2)\le d_3(z)$ for $z>0$, summing over $O(p)$ possible $b$ and $O(\sqrt p)$ possible $a$ gives $O(p^{3/2}(\log p)^2)$ for any one $D$ by the elementary triple-divisor sum.

Thus even a single quadratic exception from an exceptional-zero argument could be counted directly. Section 3 is stronger for the purpose here. We need no Landau–Page selection or identification of an exceptional character.
