# How often does a rational 2-isogeny change rational two-torsion?

**Exactly one quarter** of the nonsingular ordered models below change from two to four rational points killed by 2, counting infinity. This fraction holds for every prime p > 3. In 53 small fields the census found 262,300 such pairs among 1,049,200 models. Of these pairs 245,218 were ordinary. [pcc:unverified]

The study holds the field and full group order fixed within each pair. It counts equations with a marked kernel, with multiplicity under changes of variables. It gives no prevalence estimate for isomorphism classes or deployed curves.

| Scope | Evidence | Ordinary pairs |
|---|---|---|
| Every prime from 5 through 257 | Direct point counts on both curves, [one row per field](census.csv) | 245,218 across the census |
| Field of Curve25519 | Exact count for p ≡ 1 mod 4 | (p−1)²/4 |
| Field of P-256 | Explicit subfamily with rational order-three point | At least (p−3−2√p)/4 |
| Curve25519 itself | RFC 7748 base point and its image | One pair with the same 253-bit prime subgroup order |
| P-256 itself | Prime group order | Outside this family, since there is no rational point of order two |

## Count and correspondence

Over Fₚ take E with y² = x³ + ax² + bx. Write D = a² − 4b and require bD ≠ 0. The target F has coefficients (−2a,D) in the same convention. The map

    (x,y) ↦ (x + a + b/x, y(1 − b/x²))

satisfies the target equation by substitution. Its x coordinate has poles only at infinity and (0,0). It extends to a morphism with these two points over infinity, hence a group homomorphism with kernel of size two. Applying the construction again and dividing the coordinates by 4 and 8 gives the dual. Substitution gives the doubling formula. Isogenous curves over a finite field have the same order. For example their Frobenius maps commute with the isogeny, so multiplicativity of degree gives equal degrees for 1 − Frobenius, which are the rational point counts. [pcc:unverified]

The quadratic factors on E and F have discriminants D and 16b. Thus the directed change requires exactly b a nonzero square and D a nonsquare. For b fixed and nonzero, the number of solutions to u² = a² − 4b is p−1 by factoring (a−u)(a+u). For square b two a values have D = 0, leaving (p−1)/2 values with nonsquare D. There are (p−1)/2 choices for square b. The full denominator is p(p−1) − (p−1) = (p−1)² after excluding b = 0 and then D = 0. This proves the fraction. [pcc:unverified]

The target contains four rational points killed by two, so its order is divisible by four. If p ≡ 1 mod 4 the trace cannot vanish. For p > 3 a supersingular trace over the prime field would be divisible by p and hence zero by Hasse. Both curves are therefore ordinary in this case. Counting the trace-zero pairs separately in the CSV is essential for p ≡ 3 mod 4.

## A lower bound for the P-256 field

Here p ≡ 3 mod 4 and p ≡ 1 mod 3. Set b = t² and a = (b² − 6b − 3)/4. Then (1,(b−1)/2) lies on E, and the square of the tangent slope is 3+a. Consequently doubling has x coordinate 1 and opposite ordinate for a nonsingular member, giving order three. Thus the group order is divisible by three while p+1 is not. The example t = 4 has b = 16 and a = 157/4. The checker verifies the nonsquare discriminant and tangent equation over the NIST field. [pcc:unverified]

Now 16D = (b−1)³(b−9). Write χ for the quadratic character extended by χ(0)=0. The sum S of χ((t²−1)(t²−9)) over the field counts a smooth genus-one quartic with two rational points at infinity, so |S+1| ≤ 2√p by Hasse. Four terms vanish, and t = 0 contributes +1. There are (p−4−S)/2 negative terms. Each pair t and −t gives the same model and there are no further identifications of b. This proves the stated lower bound, exceeding 2²⁵³ models over this field. This is a bound on equations and imposes no lower bound on their largest prime factor. [pcc:unverified]

## Full-size prime subgroup control

Curve25519 has a = 486662 and b = 1. The checker takes p, the prime q and the base point G from RFC 7748 §4.1. It tests χ(D) = −1, the three target roots 0 and a±2, membership, the kernel, and qG = qφ(G) = O with both points finite. On i = 1 through 4096 it compares φ(iG) with repeated addition of φ(G), and checks the dual composition at each point. [pcc:unverified]

For every odd prime subgroup the restriction has trivial kernel. The inverse on its image is the dual followed by multiplication by the inverse of two modulo the subgroup order. This costs O(log q) additions. The correspondence preserves the subgroup problem with that additive overhead in either direction. It gives no timing claim and cannot settle coordinate-specific complexity on unrelated curves.

## Replay

With G++ 14.2 and GMP 6.3 development headers, in this directory run

    g++ -std=c++20 -O2 -Wall -Wextra -Werror check.cpp -lgmpxx -lgmp -o /tmp/check-pairs
    /tmp/check-pairs > /tmp/pairs.csv && cmp census.csv /tmp/pairs.csv

The deterministic checks have no random streams or tuning. Each CSV row counts all nonsingular source models, the directed matches, the ordinary subset and the matches satisfying the parameter equation for a. The last column can include trace-zero models outside p ≡ 1 mod 3. Small-field orders come from direct square-root multiplicities at each x. The checker also counts the actual roots of each cubic independently of the discriminant test. Full-size prime parameters are taken from the standards. Primality is assumed for the standard parameters. The large fields are handled algebraically.

### Sources

- [RFC 7748 §4.1](https://www.rfc-editor.org/rfc/rfc7748#section-4.1) and [NIST SP 800-186 §3.2.1.3](https://doi.org/10.6028/NIST.SP.800-186) give the parameters.
- [MIT 18.783 lectures 4–7](https://math.mit.edu/classes/18.783/2025/lectures.html) cover morphisms, kernels, torsion and Hasse's bound. The model census and subfamily count above are direct derivations.
