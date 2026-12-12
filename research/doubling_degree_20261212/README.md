# Static solving degree for a symbolic doubling graph

**Retaining the slope gives the lowest static solving degree among these five presentations.** For P-256 it also takes the fewest sparse coefficient updates when eliminating auxiliary variables first. With outputs first the inline form takes fewer updates even though its solving degree is higher. The result concerns the specified lex orders and static matrices. [pcc:unverified]

## Results

The variables x,y remain symbolic. Include the input curve equation. The first order eliminates the auxiliary variables before the output. Values below use P-256 and forward generator order. Updates count pivot terms visited during forward elimination through the first successful degree. [pcc:unverified]

| Form | Input degree | Auxiliary first, sd | Rows × columns | Rank | Updates | Output first, sd | Updates |
|---|---:|---:|---:|---:|---:|---:|---:|
| Homogeneous | 6 | 10 | 2457 × 3003 | 2084 | 20886 | 9 | 7924 |
| Jacobian | 6 | 9 | 1562 × 2002 | 1347 | 10216 | 9 | 10855 |
| Triangular | 4 | 7 | 560 × 792 | 501 | 3548 | 6 | 769 |
| Inline | 6 | 9 | 1562 × 2002 | 1349 | 10158 | 6 | 182 |
| Slope | 3 | 5 | 364 × 462 | 317 | 2029 | 5 | 1284 |

The solving degrees repeated on P-224, P-384, P-521 and secp256k1. Coefficient counts differ on secp256k1. The reduced basis on P-256 has maximum total degree five throughout, so inspecting only the input or final basis misses the intermediate work. Reversing the generator list preserves the degrees but can change fill. For example the P-256 inline auxiliary-first count moves from 10,158 to 14,378. See [all 100 records](degrees.csv) and [the matched sections](https://github.com/isogeny-labs/crypto/pull/7919). [pcc:unverified]

## Fixed ideals

For the short Weierstrass curve over its prime field write N = 3x²+a and D = 2y. Start with x³+ax+b−y² and wD−1. For output (u,v) define U = (u+2x)D²−N², T = (v+y)D−N(x−u), V = D²T−NU. Append the following polynomials in order.

| Form | Remaining generators |
|---|---|
| Homogeneous | DU, V |
| Jacobian | U, V |
| Triangular | U, T |
| Inline | u+2x−w²N², v+y−wN(x−u) |
| Slope | mD−N, u+2x−m², v+y−m(x−u) |

D is a unit by the common guard. This explains the equality of the first four ideals and identifies the fifth after eliminating m. The program compares their reduced bases, including the projection of the auxiliary-first slope basis. These are the generators of [#7917](https://github.com/isogeny-labs/crypto/pull/7917) with the same finite chart. No output or scalar is supplied. OpenSSL provides the named group parameters.

## Certificate argument

Fix the lex order in [PROTOCOL.md](PROTOCOL.md). The static Macaulay space at d is the span of all monomial multiples of original generators whose product degree is at most d. We report the first d for which that span contains **some** Gröbner basis. This differs from requiring the reduced basis itself to lie in the span, degree of regularity, or the largest degree reached by a dynamic F4 implementation.

1. Generate exact-degree layers incrementally. Each row is eliminated by the current monic pivots. Reverse the recorded subtractions to reconstruct the original multiple and check pivot normalization. Inductively the resulting echelon rows span exactly the source space. At each layer check the combinatorial source-row count.
2. Take the pivots minimal under leading-monomial divisibility. Divide all original generators and all pairwise S-polynomials by this list. Zero remainders give original inclusion and Buchberger completion. Source membership supplies the opposite inclusion. Interreduce and repeat the completion test. The largest birth degree of these minimal pivots supplies the upper bound.
3. Pick a minimal leading monomial born at that bound. Assign a functional value of one there, zero on smaller and other free columns, then solve the preceding pivots in ascending monomial order. Evaluate the functional against every preceding source multiple, requiring zero. A polynomial led by the chosen monomial would have nonzero functional value. Every Gröbner basis of this ideal needs that minimal leading monomial. This excludes every smaller degree.
4. Demand equality across reversed generator order. Negative controls in check.cpp require rejection of a bound one too high and of a changed basis constant. No capped cases occurred. [pcc:unverified]

The checker reconstructs the certificates in memory. The CSV is a replay index, not a standalone proof. In witness_hex each byte is a monomial exponent, most significant active byte first in the stated lex order, with leading zero bytes omitted. Rows are original multiples and columns count all monomials through d including unused ones. Rank counts pivots. Updates sum pivot support per subtraction, including the cancelled term. Multipliers traverse ascending exponents from highest-priority variable down inside each source and degree. This excludes pivot normalization, proof checks and memory costs. No runtime, optimality, attack or general asymptotic claim follows.

## Replay

With G++ 14.2, GMP 6.3 and OpenSSL 3.5.7 development headers, run here

    g++ -std=c++20 -O3 -Wall -Wextra -Werror check.cpp -lgmpxx -lgmp -lcrypto -o /tmp/doubling-degree
    /tmp/doubling-degree > /tmp/degrees.csv && cmp degrees.csv /tmp/degrees.csv

This native GMP adaptation extends the [source provenance checker](../macaulay_provenance_20261115/README.md) beyond its machine-sized prime and degree-six certificate format. It uses the static source space of [the repository protocol](../solving_degree_20261115/PROTOCOL.md) with the explicit proper-ideal criterion above. The evidence has not received an independent registry or PCC sign-off. [pcc:unverified]
