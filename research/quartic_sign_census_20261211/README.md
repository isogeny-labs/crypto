# Plane and hyperelliptic Jacobians with the same Frobenius polynomial

[Complete signed list](signs.csv) · [Coverage and absence proof](COVERAGE.md) · [Verification and replay](CHECKS.md) · [Example equations](examples.txt) · [Frozen protocol](MODEL.md)

**Both hyperelliptic examples in [#7854](https://github.com/isogeny-labs/crypto/blob/072e9d10d458792637fb07092e8e2055856492d3/research/quartic_parity_20261211/GEOMETRY.md) also occur as smooth plane-quartic Jacobians with the identical Frobenius polynomial over the original field.** The opposite signs occur as plane quartics too. More generally every target sign orbit at 5 and 7 contains a plane-quartic realization. The individual signs can behave differently. [pcc:unverified]

## Two equations resolving the earlier examples

For a smooth genus-three curve over $\mathbf F_p$ write
$$
 F(T)=T^6+aT^5+bT^4+cT^3+pbT^2+p^2aT+p^3,\qquad
 N_j=\#C(\mathbf F_{p^j}).
$$
The following equations use homogeneous coordinates $[x:y:z]$ over $\mathbf F_5$.

**Orbit 19, sign −.** The earlier curve $y^2=x^7+4x^3+x^2+2x+3$ and the plane quartic
$$
 2x^4+x^3z+x^2y^2+3x^2z^2+y^3z+3yz^3+3z^4=0
$$
both have $(N_1,N_2,N_3)=(5,19,137)$, $(a,b,c)=(-1,-3,7)$ and $F(1)=89$. The order at the other sign is 127.

**Orbit 14, sign +.** The earlier curve $y^2=x^8+x^4+x^3+4x+1$ and the plane quartic
$$
 2x^4+x^2y^2+x^2z^2+xz^3+y^3z+3yz^3+3z^4=0
$$
both have $(N_1,N_2,N_3)=(6,36,147)$, $(a,b,c)=(0,5,7)$ and $F(1)=163$. The order at the other sign is 149.

The [examples file](examples.txt) gives both signs of both orbits and a further pair over $\mathbf F_7$ with orders 359 and 313. The plane witnesses pass the geometric smoothness test. Direct point counts determine the sextic. By the finite-field isogeny theorem equality of the Frobenius polynomials gives isogeny over the stated field. The curves are geometrically nonisomorphic by hyperellipticity. Torelli therefore excludes isomorphism of their canonically polarized Jacobians even over the algebraic closure. This computation leaves open isomorphism after forgetting the polarizations.

## Finite census

Use every ordinary absolutely simple genus-three Weil polynomial for which **both** $F(1)$ and $F(-1)$ are prime. Pair $F(T)$ with $F(-T)$. Choose $a>0$ or $a=0,c>0$ for the plus label. The minus label changes $(a,b,c)$ to $(-a,b,-c)$. This is only a naming convention. In particular the sign is independent of the relative sizes of the orders.

| Field | Orbits | Certified by parity alone | With a plane model | With both plane signs | With a hyperelliptic model | With both curve types |
|---:|---:|---:|---:|---:|---:|---:|
|5|123|62|123|80|44|44|
|7|186|99|186|156|65|65|

Parity alone excludes hyperelliptic descent for $b$ even by the [eight-branch proof](https://github.com/isogeny-labs/crypto/blob/072e9d10d458792637fb07092e8e2055856492d3/research/quartic_parity_20261211/GEOMETRY.md). The explicit equations add **61 orbits at 5 and 87 at 7** beyond that lower bound. Each field reaches the full orbit count. The distinction between one sign and two is essential. Hyperelliptic models give both signs by quadratic twisting.

| Field | Label | Plane only | Hyperelliptic only | Both, same polynomial | Neither |
|---:|:---:|---:|---:|---:|---:|
|5|+|67|5|39|12|
|5|−|63|10|34|12|
|7|+|109|4|61|12|
|7|−|109|2|63|12|

At 5 the 246 signed targets give 203 plane and 88 hyperelliptic realizations with 73 overlaps. At 7 the 372 signed targets give 342 plane and 130 hyperelliptic realizations with 124 overlaps. These count **polynomials admitting a model**, once per sign and type. The absence of either type on a specified sign is a statement about the whole isogeny class over the base field. It does not rule out descent on the opposite sign. No counts of isomorphism classes, polarizations or equations are inferred.

The [coverage proof](COVERAGE.md) includes pointless quartics, flexes, all hyperelliptic twists and the precise negative tests. The results are finite and computer-assisted. They give no asymptotic proportion, algorithmic speedup or recovery theorem.

## Reading the signed census

The [CSV](signs.csv) has one row for each of the 618 signed targets. Use the tuple of field, orbit number and sign as key. The two order columns are $F(1)$ and $F(-1)$ for that row. The point-count columns are the values required by the polynomial, even when negative. An equation column containing a single dash denotes proven absence by the finite search. Import both equation columns **as text** to retain leading zeros.

* The 15 digits of a plane entry are coefficients of $x^i y^{d-i}z^{4-d}$, with $d=0,\ldots,4$ and within each $d$ with $i=0,\ldots,d$.
* Hyperelliptic digits are the coefficients in increasing degree of $f$ in $y^2=f(x)$. The smooth projective completion is understood.

The [decoder](show.rs) prints either sign directly from the list. For example, run the following from this directory.

```sh
rustc --edition=2021 show.rs -o show
./show 5 19 -
./show 5 14 +
./show 7 3 +
```
