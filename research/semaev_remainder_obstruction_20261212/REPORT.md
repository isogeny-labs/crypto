# A degree obstruction for direct Semaev remainder equations

**Standing** Written proof and exact producer replay. Independent review and Lean formalization remain pending. [pcc:unverified]

Fix \(E/\mathbb F_p\), \(p>3\), a nonsingular short Weierstrass model, \(m\ge3\), and a finite target \(R\notin E[2]\). In the target-conditioned section model, divide a monic degree-\(b\) base polynomial by the monic norm of degree \(m\), where \(b\ge m\). Eliminating every complementary-form coefficient and entering only the \(m\) resulting remainder equations gives input degree exactly \(2(b-m+1)\) in the usual affine section chart. Every nonzero constant linear combination of the remainder coordinates has this same degree. At fixed \(m\) this grows linearly with the base size, whereas the retained-complement Segre–Veronese system has the degree-\(m\) upper bound in [PR #7872](https://github.com/isogeny-labs/crypto/pull/7872). [pcc:unverified]

## 1. The boundary of the monic norm chart

Let \(u\) be the homogeneous section coefficients after imposing \(h(-R)=0\) in \(L((m+1)O)\). Denote the coefficient of pole order \(m+1\) by \(\xi\). The norm after removing the target factor is \(Q_u(X)=\sum_{i=0}^m Q_i(u)X^i\), with homogeneous quadrics \(Q_i\).

In \(A(X)^2-(X^3+\alpha X+\beta)B(X)^2\), exactly one summand supplies the coefficient of degree \(m+1\). It is \(+\xi^2\) if \(m+1\) is even and \(-\xi^2\) if \(m+1\) is odd. Dividing by \(X-x(R)\) leaves that coefficient as \(Q_m=\pm\xi^2\). On \(\xi=0\), the remaining sections are precisely the target-conditioned sections in \(L(mO)\). Their norm has degree at most \(m-1\), and the restricted quadrics \(\overline Q_0,\ldots,\overline Q_{m-1}\) give the coefficient map for \(m-1\) summands. These quadrics are linearly independent over the algebraic closure since their image is the integral coefficient hypersurface of degree \(2^{m-2}>1\) in \(\mathbb P^{m-1}\), by [PR #7869](https://github.com/isogeny-labs/crypto/pull/7869). In particular \(\overline Q_{m-1}\ne0\).

## 2. Exact remainder pole order

Set \(a=b-m\) and reverse the coefficient order. Write the monic base polynomial in reversed coordinates as \(M^\vee(T)=1+M_1T+\cdots+M_bT^b\) and the reversed normalized norm as
\[
q^\vee(T)=1+\sum_{i=1}^m (Q_{m-i}/Q_m)T^i.
\]
Let \(w_j\) be the coefficients of the formal quotient \(M^\vee/q^\vee\), with \(w_0=1\). For \(j\ge1\),
\[
w_j=M_j-\sum_{i=1}^{\min(m,j)} (Q_{m-i}/Q_m)w_{j-i}.
\]
Write \(U_j=Q_m^j w_j\). These are homogeneous polynomials of degree \(2j\), and their recurrence gives
\[
U_j\bmod \xi=(-\overline Q_{m-1})^j.
\]
Only the \(i=1\) term survives reduction modulo \(\xi\). The direction of the formula uses \(M_0=1\), and all higher coefficients of \(M\) may be arbitrary.

The actual polynomial quotient uses \(w_0,\ldots,w_a\). For \(1\le s\le m\), the remainder coefficient at reversed index \(a+s\) is
\[
r_s=M_{a+s}-\sum_{i=s}^{\min(m,a+s)}(Q_{m-i}/Q_m)w_{a+s-i}.
\]
It vanishes for all \(s\) exactly when the base polynomial is divisible by the normalized norm. Put \(N_s=Q_m^{a+1}r_s\), homogeneous of degree \(2(a+1)\). Modulo \(\xi\),
\[
\overline N_s=-\overline Q_{m-s}(-\overline Q_{m-1})^a,
\]
because only the \(i=s\) term can have the full denominator. The common factor is nonzero in the polynomial ring on the hyperplane. The independence in Section 1 proves that the \(m\) leading forms \(\overline N_s\) are linearly independent. Thus every nonzero constant linear combination has pole order exactly \(2(a+1)\) along \(\xi=0\). Any homogeneous numerator/denominator pair representing that same rational function has common degree at least \(2(a+1)\), since its denominator must carry the pole. In the chart \(\xi=1\), the degree-\(2(a+1)\) part is exactly the restriction just computed, so there is no lower-degree polynomial expression for the same affine remainder function.

## 3. Consequence and scope

For the direct affine system consisting of these \(m\) remainder coordinates, a static Macaulay row space below degree \(2(a+1)\) has no nonzero input multiples, even after changing the remainder basis by an invertible constant matrix. This applies on both hits and misses, and it does not require a large dense matrix argument. The \(\xi=1\) chart covers every solution with all \(m\) abscissae finite. On those solutions, squarefreeness follows from divisibility into a squarefree base. For \(m=2\), the boundary is a single projective section. Individual rows can still attain the stated degree, but the independence claim is deliberately restricted to \(m\ge3\).

Polynomial row operations, adding low-degree auxiliary coordinates, exploiting a particular base, or evaluating the remainder with a division circuit can change the certificate problem. The bound concerns the exact tail coordinate functions as input equations, including every constant linear recombination. The lab already checks supplied elliptic norms by quotient remainders. The addition is the exact pole order and leading-rank obstruction when all complementary coefficients are eliminated. Publication priority remains unverified. [Isogeny Labs quotient-norm protocol](https://github.com/isogeny-labs/crypto/blob/8140da2ea7eca31e6b101031a41234f9e4ae10ea/research/primefield_ic_elliptic_normal_secant_20261130/PROTOCOL.md) · [Compact membership](https://github.com/isogeny-labs/crypto/pull/7872).

## Exact replay

The Rust replay constructs the full polynomial remainder rows by the reverse-series recurrence and computes their leading coefficient matrix over each field. It also compares each row on a signed section against independent numeric long division. Complete signed subset enumeration using the elliptic group law supplies the synthetic hit and miss ground truth. At \(m=3\), the three bases of sizes 4, 8 and 12 give degree 4, 12 and 20 with leading rank three in both cases. The two-summand controls have leading rank one. The 14 rows reproduce byte for byte. [pcc:unverified] [Fixtures](fixtures.csv) · [Replay](replay.csv).

    rustc --edition 2021 -C opt-level=3 -C overflow-checks=yes replay.rs -o /tmp/semaev-remainder
    /tmp/semaev-remainder > /tmp/semaev-remainder.csv
    diff -u replay.csv /tmp/semaev-remainder.csv

![Three-summand degree behavior. Hits and misses coincide in raw remainder degree. The retained-complement upper bound is shown for comparison.](regularity.svg)
