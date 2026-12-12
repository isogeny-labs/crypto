# Counting hyperelliptic polarized classes per sign

A discrepancy of one could change a strict inequality. Here we quotient by every residual **ground-field** projectivity, including exceptional stabilizers. [pcc:unverified]

## Population and sign

Use the signed reciprocal convention
$$
 F(T)=T^6+aT^5+bT^4+cT^3+pbT^2+p^2aT+p^3,\quad
 h(X)=X^3+aX^2+(b-3p)X+c-2pa .
$$
Canonical sign means $a>0$ or $a=0,c>0$. We import [L14's target proof and exact generation](https://github.com/isogeny-labs/crypto/blob/db6f1cc112da625dec8c6d21c334c66e0dc1846f/research/quartic_orbits_20261212/COVERAGE.md). The native replay repeats the strict cubic root checks by discriminant and Sturm variations, ordinarity, paired primality and independent third and seventh power exceptions. In particular $c$ is odd and the signs are distinct. Point counts in degrees one through three give the unique key
$$
 (p+1+a,\ p^2+1+2b-a^2,\ p^3+1+a^3-3ab+3c).
$$

In odd characteristic the hyperelliptic involution is intrinsic, and the genus-zero quotient over the finite field is a projective line. Its eight branch points are distinct. On two-torsion, even subsets modulo complements give the permutation representation with two trivial factors removed. For cycle lengths $d_i$, the multiplicity of one before removal is $\sum_i 2^{v_2(d_i)}$. It must be two since $F(1)$ is odd. A single eight-cycle contributes eight, leaving only two odd cycles. Expanding the permutation polynomial divided by $(T-1)^2$ gives $3+5$ in parity 01 and $1+7$ in parity 11, with parity read from $a,b$ in that order.

A branch set has two covers up to isomorphism over the fixed line, given by the two constant square classes. Indeed functions with the same branch divisor modulo two differ by a square times a constant since a degree-zero divisor on the line is principal. The nonsquare twist switches signs by complementing odd-degree fiber counts and preserving even ones. The signs here are distinct, so a projectivity preserving the branch set cannot exchange the curves by an isomorphism. Conversely a rational projectivity between two branch sets pulls back a cover to one of those two possibilities. Matching the sign determines which one. Thus **one rational projective branch class gives exactly one hyperelliptic curve class per sign**. By arithmetic Torelli these are exactly the corresponding principally polarized hyperelliptic Jacobian classes.

## Full residual actions

**Parity 01.** Send the conjugate cubic triple in Frobenius order to the triple of a fixed irreducible cubic. The unique projectivity is rational by Frobenius invariance. Its residual group has order three, since its permutations must commute with the three-cycle and every such rotation gives a rational projectivity. It acts freely on irreducible quintics. A stabilizer acts on the five roots by a permutation commuting with a five-cycle, hence trivially by coprimality. Fixing five points forces the identity. No projectivity mixes the two different orbit degrees. Thus the raw number of monic quintic hits over both signs divided by three is $H$.

**Parity 11.** Send the unique rational branch to infinity. The residual group is affine. For $p\ne7$ translate a monic irreducible septic to kill its sixth-degree coefficient. This fixes the translation uniquely. Scale $x$ by $t$ and divide by $t^7$ to set the nonzero constant to one. Here $\gcd(7,p-1)=1$, so this fixes the scaling uniquely. No residual stabilizer remains.

At $p=7$ skip depression and impose constant one. Given a normalized monic $f$, the transformed polynomial $f(tx+b)/t^7$ is normalized exactly for $t=f(b)$, nonzero by irreducibility. These seven maps give all normalized images. The affine stabilizer acts faithfully on the roots and commutes with a seven-cycle, so has order one or seven. Hence there are seven images or one. Equivalently the exceptional case is invariant under all translations, so the normalized polynomial is $x^7-x+1$ (subtract $x^7-x$ and use translation invariance in degree below seven). It is irreducible because Frobenius on any root is translation by minus one. The image enumeration finds exactly this one exceptional class. No benchmark target contains it. With $m$ normalized hits and $e$ exceptional classes the count is $(m-e)/7+e$.

## Two executions

[branches.rs](branches.rs) counts all normalized monic hits on either sign by additive coefficient tables. [recount.rs](recount.rs) chooses a different cubic, constructs its stabilizer directly from the normalized invertible matrices, acts on the binary quintics, and uses a least image. At seven it enumerates all normalized affine images and deduplicates them explicitly. In other characteristics it uses the unique normalized septic. It generates extension fields by proving a multiplicative generator visits every nonzero element. It evaluates all fibers by Horner evaluation with exact Frobenius weights. For a monic octic add two points at infinity, and for a septic add one. The second pass restores every raw target count using the measured orbit lengths. The two programs share the target generator.

Testing variable factors for roots in degrees one through three excludes all reducible quintics and septics. Restoring the translation and scaling factors must yield $(p^d-p)/d$ irreducibles of each prime degree $d$, by counting elements of exact degree. For septics these factors are $p(p-1)$ or $p-1$ in characteristic seven. The [recount log](recount.txt) gives the full masses. In particular 19,608 normalized septics at seven yield 2,802 classes including the exceptional class. The per-target counts files report $H$, the raw normalized multiplicity and the exceptional contribution. All equalities are checked before the polarized search.
