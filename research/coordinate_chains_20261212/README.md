# What survives expansion of repeated point doubling?

**All presentations give the same reduced rational functions on a fixed curve.** Keeping a slope variable at each step has the lowest maximum equation degree among the tested presentations. Reducing the whole map to the two endpoint equations minimizes variable count. These objectives disagree even on the same P-256 input chart. [pcc:unverified]

## Eight doublings over P-256

All rows describe the same finite inputs and finite outputs. The curve membership of the input is assumed. Variables include both input and output. Degree is ordinary total degree, with weight one on each variable. Count nonzero monomials per equation after collecting terms, then sum over equations. The table omits redundant inverse guards as justified below.

| Representation | Variables | Equations | Max degree | Total terms |
|---|---:|---:|---:|---:|
| Retain each affine slope | 26 | 24 | 2 | 80 |
| Reduce after each doubling | 18 | 16 | 7 | 152 |
| Reduce blocks of 2 | 10 | 8 | 25 | 316 |
| Reduce blocks of 4 | 6 | 4 | 385 | 2,558 |
| Reduce all 8 together | 4 | 2 | 98,305 | 327,679 |

With explicit guards the two extremes are 34 variables and 96 terms versus 5 variables and 393,215 terms. If the input equation is included, add one cubic with four terms on P-256. This makes the maximum degree in the slope row three. [All block counts](blocks.csv) and [the one-step graph study](https://github.com/isogeny-labs/crypto/pull/7917). [pcc:unverified]

The normalized map's degree depends on the endpoint convention. At depth eight the x rational function has degree 65,536 and the rational multiplier on y has degree 98,304. The cleared equation vH−yC has degree 98,305. These three numbers answer different questions.

## Why the normalized result is representation-independent

Write f = x³+ax+b. In the function field y² = f, reduce the even output to A/B and the odd output to yC/H, with all four polynomials in x. This convention is unique up to a constant in each coprime pair. It need not minimize total degree over all equation generators. Homogeneous and Jacobian outputs describe the same rational functions after conversion. For example, a Jacobian triple (X,Y,Z) converts to (XZ,Y,Z³) in homogeneous coordinates. Both give X/Z² and Y/Z³ on Z ≠ 0. [pcc:unverified]

Starting with (A,B) = (x,1), the induced map on the x-line is

    A' = (A²−aB²)² − 8bAB³
    B' = 4B(A³+aAB²+bB³).

Here primes denote the next step. There is no common root. At B = 0 the numerator becomes A⁴. At a finite root t = A/B of f the numerator divided by B⁴ becomes (3t²+a)², nonzero by smoothness. Thus the numerator and denominator stay coprime, with degrees d = 4ᵏ and d−1 at depth k. This is a statement about formal rational maps, before any interpolation on a finite point set. [pcc:unverified]

Independently the checker uses Jacobian doubling. After the first step the triple is (A,C,yD), with B = fD² and H = fBD. For the first step take Y² = f and D' = 2. Thereafter take Y² = C² and D' = 2CD. At every step use

    M = 3A²+aB²,   T = 4AY²
    A' = M²−2T,    C' = M(T−A')−8Y⁴.

The checker compares both x-line polynomials with the first recurrence and checks C² = A³+aAB²+bB³. Thus C has no common zero with B, hence none with H. Degrees of C and H are 3d/2 since the leading term of C² comes from A³ and deg D = d/2−2. The pullback of the invariant differential gives the additional check

    (dA/dx)B − A(dB/dx) = 2ᵏ CD.

All identities are checked coefficient by coefficient over each prime field. At each depth the two evaluated coordinates at the standard generator are also compared with OpenSSL. These tests are deterministic. The checks cover five curves at eight depths each. [pcc:unverified]

## Counting blocks and excluding poles

For a block use uB−A and vH−yC. The explicit guard adds wB−1. Without it B = 0 is impossible on the graph since A and B are coprime. B and H have the same roots. The denominator recurrence retains earlier poles. For a slope step use

    2ym−3x²−a,    u+2x−m²,    v+y−m(x−u).

On a smooth input with y = 0 the first equation is impossible. Thus the explicit guard 2yw−1 can also be dropped here. This reasoning only covers doubling on valid inputs. It does not justify dropping guards for arbitrary secant addition. Each block introduces two output variables that the next block reuses. The local slope adds a third variable. The implementation sums the exact supports for repeated blocks. It never constructs an elimination basis. [pcc:unverified]

## Support and limits

At depth eight the four NIST curves each have 327,679 nonzero coefficients in A,B,C,H combined. The secp256k1 control has 109,230 at the same degrees. Its a = 0 makes f a polynomial in x³ and preserves congruence classes of exponents modulo three in the recurrences. The support difference is a property of these curve equations. It does not distinguish two correct coordinate implementations of the same map. No claim is made about timing, degree of regularity, solving degree or discrete logarithm complexity. [pcc:unverified]

## Reproduce the coefficient checks

From this directory with G++ 14.2, FLINT 3.1.3, GMP 6.3 and OpenSSL 3.5.7 development files installed, run

    g++ -std=c++20 -O2 -Wall -Wextra -Werror check.cpp -lflint -lgmp -lcrypto -o /tmp/chain-check
    /tmp/chain-check > /tmp/chains.csv 2> /tmp/blocks.csv
    cmp chains.csv /tmp/chains.csv && cmp blocks.csv /tmp/blocks.csv

Only accept both files after a successful exit. The [coefficient index](chains.csv) includes degrees and support sizes. Each SHA-256 covers the concatenated A, B, C and H polynomials in recurrence scaling. Emit each coefficient as its least nonnegative residue in lowercase hexadecimal with LF, constant first, including internal zeros, through the leading term. Add one blank line after each polynomial. The [protocol](PROTOCOL.md) distinguishes the initial checks from the derived block comparison.

Sources include [NIST SP 800-186](https://doi.org/10.6028/NIST.SP.800-186), [SEC 2 §2.4.1](https://www.secg.org/sec2-v2.pdf), the [EFD Jacobian formulas](https://www.hyperelliptic.org/EFD/g1p/auto-shortw-jacobian.html) and Silverman, *The Arithmetic of Elliptic Curves*, III.5 for invariant differentials.
