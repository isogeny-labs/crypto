# Finite prime-block audit

[Protocol](MODEL.md) frozen in [d9dfbdf4](https://github.com/isogeny-labs/crypto/commit/d9dfbdf4c557ff2912c83583dbabd2dfc087bd7d) before the new runs. The [proof](README.md) controls prime orders. The [transfer analysis](TRANSFER.md) explains what is still needed to draw conclusions about a population of curves.

## Reproduce

Use a fresh copy of this directory with a native 64-bit Rust compiler. The recorded run used rustc 1.100.0 (0ef1bc386). No external crates, data or network access are needed.

```sh
sha256sum -c SHA256SUMS
sha256sum -c FROZEN.sha256
rustc --edition=2021 -D warnings -C overflow-checks=yes -O check.rs -o check
./check > replay.txt
diff -u finite.txt replay.txt
```

The [checker](check.rs) uses integer arithmetic with overflow checks. It compares products of powers using base-billion digits for the common horizon floors and the analytic exception threshold. The [transcript](finite.txt) gives the complete block totals, energy bounds, highest individual moments and counts.

## Prime aggregates

Each row includes all primes in $[R,2R)$. The columns give the lengths and sums of the **nonprincipal** moments. Subscripts denote k in the $2k$th moment. The two lengths are $\lfloor R^{5/18}\rfloor$ and $\lfloor R^{101/400}\rfloor$.

| R | Primes | $L_7$ | $\sum A_7$ | $L_8$ | $\sum A_8$ |
|---:|---:|---:|---:|---:|---:|
| 64 | 13 | 3 | 274029113 | 2 | 14673284 |
| 128 | 23 | 3 | 1078998771 | 3 | 8449996663 |
| 256 | 43 | 4 | 148453877676 | 4 | 2067075482928 |
| 512 | 75 | 5 | 3788824245043 | 4 | 7538200626176 |
| 1024 | 137 | 6 | 167808508420796 | 5 | 293437172309897 |
| 2048 | 255 | 8 | 11005412616777400 | 6 | 18989681929680856 |

For all 1,092 prime and parameter combinations use two independent integer routes.

1. Extend an ordinary histogram by each factor in $[1,L]$. Fold the completed products into residues modulo the prime $r$. Write $B$ for the sum of squared residue counts. Then $A_k=(r-1)B-X^2$ by character orthogonality, with $X=L^k$. The program also checks the exact centered variance against that value.
2. Build a single-factor histogram of ratios $b/a$ modulo $r$ by enumerating inverses and all $1\le a,b\le L$. Iterate its multiplicative convolution k times starting at residue one. Its final entry at one counts precisely the product collisions. Require exact equality with $B$.

The additive energy is $rB-X^2$ by summing additive phases over all nonzero numerators. Check (3) of the proof and sum over the block. Each transcript line satisfies `total <= additive <= budget`, where the budget uses the exact integer energy $E$ and $(4R^2+13X)E$. This comparison tests the aggregate inequality. The analytic spacing and Gauss sum arguments are given in the proof.

## Exceptions and weighting

The analytic test is $A_k^{12}R^{11}>\mathrm{budget}^{12}$. The diagnostic test is $n A_k>2\sum A_k$ for the n primes in a block. No prime crossed either threshold for these lag coefficients. At these sizes $R^{11/12}$ exceeds the number of primes in the block. Zero observed exceptions cannot validate the asymptotic saving.

The transcript reports a maximum-moment prime for each row. Uniform weighting gives its singleton mass $1/n$. Giving that prime n copies and every other prime one copy raises its share to $n/(2n-1)$. A point mass supported there gives it probability one. These are controls for how an exceptional set **could** be weighted, without designating any observed maximum analytically exceptional.

After seeing the zero diagnostic counts we added a positive control with coefficients one at $1+67j$ for $0\le j<128$, zero elsewhere. In $[64,128)$ the twice-mean test selects exactly 67. Since these coefficients can have multiples of the modulus, the checker subtracts only the squared sum of the coefficients on units for the multiplicative moment. For (3) it replaces $X^2$ by $(r n_0-128)^2$, where $n_0$ counts zero residues. The nonprincipal total is 1,082,551 and the additive energy is 1,099,368. This progression is separate from the frozen lag experiments.

## Geometric panel and coefficient boxes

The spectrum here depends only on the order and interval. Use the orders from the [L4 geometric certificates](https://github.com/isogeny-labs/crypto/blob/7ca2a70afe9f6a8fd99db936bee66697b47852b5/research/quartic_geometric_audit_20261211/GEOMETRY.md). Both original eighth moments at each order agreed with the [L6 record](https://github.com/isogeny-labs/crypto/blob/5e4524c87d986f33f5c11f4f508559073b25984a/research/quartic_spectral_tail_20261211/finite.txt).

| Order | Earlier $A_4$ values | Block $A_7$ | Block $A_8$ |
|---:|---|---:|---:|
| 149 | 10104, 88011 | 35596611 | 276301611 |
| 397 | 27464, 1556480 | 3579689792 | 49736818688 |
| 881 | 61344, 9072015 | 58145929415 | 115775668224 |

The independent coefficient control scans the entire integer boxes with radii $\lfloor6\sqrt p\rfloor$, $15p$, $\lfloor20p^{3/2}\rfloor$. Retain prime values in $[p^3,2p^3)$. Recompute each multiplicity by looping over the first two coefficients and calculating the permitted third coefficient. With the second and third radii b and c, the elementary upper bound is

$$
(1+\lfloor2((p+1)b+c)/(p^2+1)\rfloor)(1+\lfloor2c/(p+1)\rfloor).
$$

| Field | Prime values | Maximum multiplicity | Bound |
|---:|---:|---:|---:|
| 5 | 23 | 1921 | 3900 |
| 7 | 56 | 2641 | 4557 |
| 11 | 168 | 3884 | 5490 |

These are unconstrained integer boxes. The program makes no claim that a candidate polynomial arises from a curve. The transfer criterion is conditional on a population or sampling law.

## Proof status

The checker compares the two candidates with all integers through 4096 using scaled rational powers at the affine corners. It checks the residuals, the full-exponent threshold $29/72$ and strict-gap threshold $43/84$ at saving $1/12$. The analytic monotonicity proof covers all remaining integers. The first-link reduction, sieve and transfer arguments are written mathematics. No Lean declarations or kernel certificates are supplied. [pcc:unverified]
