# An independent bounded test by polarized quotients

This extends the [L14 short-return proof](https://github.com/isogeny-labs/crypto/blob/db6f1cc112da625dec8c6d21c334c66e0dc1846f/research/quartic_orbits_20261212/MIXED.md) beyond the prime two. It uses the exact [branch counts](BRANCHES.md) and no ideal enumeration. [pcc:unverified]

For an auxiliary prime $\ell\ne p$ require $F\bmod\ell=g g^*$ for coprime monic cubics. Here $g^*$ has the roots $p/x$ for the roots $x$ of $g$, with multiplicity. For $g=T^3+uT^2+vT+w$ this gives high-to-low coefficients $1,pv/w,p^2u/w,p^3/w$. [returns.rs](returns.rs) enumerates every such $g$ with $w\ne0$, checks coprimality by polynomial Euclidean division and indexes the three high nonleading product coefficients. Reciprocity fixes the rest.

The coprime factorization lifts by Hensel. Its projectors in $\mathbf Z_\ell[\pi]$ are interchanged by Rosati, which acts as $\pi\mapsto p/\pi$. This gives complementary rank-three Tate summands at every member of the isogeny class. Internal repeated factors do not affect the projectors. Each summand modulo $\ell$ is Frobenius stable and isotropic since its adjoint projector kills it. Quotient by one fixed summand gives a principally polarized variety over the ground field with pullback polarization multiplied by $\ell$ by maximal isotropic descent. The quotient on the rational Tate module identifies the new lattice with the old lattice enlarged by $1/\ell$ on the selected summand. This follows by taking the inverse image of the kernel in the rational Tate space modulo the old lattice.

Starting at a hyperelliptic Jacobian of polynomial $F$, iterate always with the same projector. If none of the first $H+1$ vertices gives a plane model up to sign, arithmetic Torelli forces them all to be hyperelliptic Jacobians of the chosen sign. Two must be isomorphic as polarized varieties over the field. Composing along the intervening $d\le H$ steps and closing by the isomorphism gives an integral endomorphism $\alpha\in K$ with $\alpha\bar\alpha=q=\ell^d$. The isomorphism preserves both projectors, so on the selected summand $\alpha$ is $\ell^d$ times an automorphism and on the other it is an automorphism. This excludes real $\alpha$ and makes $z=\alpha+\bar\alpha$ an $\ell$-adic unit everywhere above $\ell$. Indeed on both summands exactly one of $\alpha,\bar\alpha$ acts invertibly and the other vanishes modulo $\ell$.

## Detecting impossible returns

Let $S(n)$ be the positive squarefree part. From the original Frobenius field compute the pair of absolute discriminant square classes of $K$ and $k$. With reciprocal coefficients $a,b,c$ at norm $q$ the formula for a generator is
$$
 \left(S(4q(b+q)^2-(c+2qa)^2),\
 S(\operatorname{disc}(X^3+aX^2+(b-3q)X+c-2qa))\right).
$$
The real power basis changes discriminant only by a square. The CM tower contributes its square times the norm of the relative discriminant $z^2-4q$, whose absolute value follows by evaluating the cubic at the endpoints.

For a possible return, $z$ is rational integral or generates the real cubic. In the first case enumerate $0\le |z|<2\sqrt q$ prime to $\ell$. The CM field is the compositum with the imaginary quadratic field of discriminant class $z^2-4q$. A tensor product trace basis gives absolute discriminant class $S(4q-z^2)$ and imposes no check on the real component here. In the second case $\alpha$ generates $K$. Its polynomial has $\ell\nmid c$ by the unit condition, and sign change permits $a\ge0$. Use the entire strict real-root box including reducible candidates. The first norm is positive and at most $(4q)^3$, so checking its square multiples against the desired first components is exact. [intervals.rs](intervals.rs) removes the odd-only endpoint restriction of the earlier search and checks the discriminant and Sturm intervals for equality.

The test uses primes through 13 and $q\le64$. For a positive verdict all lengths through $H$ must fit, with no compatible pair at any such length. The output lists each eligible $(p,\mathrm{id},\ell)$, the maximum tested length, and the first surviving **prime power** or zero if none. A surviving square class does not prove a return. The cases outside the range remain open for this method.

| Prime | Eligible | Within bound | Certified 01 | Certified 11 |
|---:|---:|---:|---:|---:|
|2|977|237|0|210|
|3|464|77|60|14|
|5|477|57|42|12|
|7|445|64|39|22|
|11|434|31|21|8|
|13|382|30|18|10|

The union is 145 parity 01 and 210 parity 11 successes. Of 1,934 orbits, 234 have no eligible prime on this list, 1,315 have eligible primes but no complete length range, and 30 have complete ranges with surviving candidates for every such prime. The other 355 are certified. This covers 7/105, one of the original ten prime-ratio misses, and includes all 190 L14 baseline successes. See [the per-prime transcript](returns.txt).
