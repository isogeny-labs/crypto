# Independent finite checks

[Protocol frozen in b7e3639](https://github.com/isogeny-labs/crypto/commit/b7e3639b8eed8b4e022ded43f4b5d504f430ea8a) before the new verification run. See the [theorem](README.md), [short-sum proof](SHORT_SUMS.md) and [complete transcript](finite.txt).

## Clean replay

Use a fresh copy of this directory on a 64-bit platform. The recorded run used rustc 1.100.0 (0ef1bc386) without external dependencies or network inputs.

```sh
sha256sum -c SHA256SUMS
sha256sum -c FROZEN.sha256
rustc --edition=2021 -D warnings -C overflow-checks=yes -O check.rs -o check
./check > replay.txt
diff -u finite.txt replay.txt
```

## Input provenance

The three fixed arrays in [check.rs](check.rs) come from the [L4 geometry certificates](https://github.com/isogeny-labs/crypto/blob/7ca2a70afe9f6a8fd99db936bee66697b47852b5/research/quartic_geometric_audit_20261211/GEOMETRY.md). L4 checked the smooth curves, prime orders and incidence coordinates independently of this spectral exercise. This replay starts at those coordinates. It reconstructs each distinguished-label support by taking that label, a base entry and an arbitrary point with signs $(i,j,ij)$ for $i,j=\pm1$. Direct indicator intersections for every nonzero additive difference reproduce the L4 energies 181124, 3001574 and 1204242.

Recounting all unsigned ordered triples rejects seven zero sums in each case. The three-point weights include 26, 118 and 34 accepted special triples respectively, recognized by sums equal to negatives of point labels. Both input laws use the same lag function. For each curve we use $W=3$ and $W=1+\lfloor r^{1/4}\rfloor$.

## Lag operator

Let $q=r-1$, $t$ the first primitive root and $a_d$ the index of $d$ among the powers of $t$, for $1\le d\le L=W-1$. The direct computation uses multiplication of residues. In cyclic order form the scaled integer arrays

$$
x_j=q C(t^j)-\sum_{g\ne0} C(g),\qquad
y_j=q H(t^j)-L\sum_{g\ne0} C(g).
$$

All cyclic indices below are modulo $q$. Check $y_j=\sum_d x_{j+a_d}$, then at every lag $s$ check the autocorrelation identity

$$
\sum_j y_j y_{j+s}=\sum_{d,e}\sum_j x_j x_{j+s+a_e-a_d}.
$$

The transcript reports the unnormalized sums of squares as `C2` and `H2`. Dividing by $q^3$ gives the squared norms in (3). The checker also enumerates an independent splitting prime $p'=1+nq$ with $n\ge2$, finds a root $z$ of exact order $q$ by enumeration and checks at every frequency $k$

$$
\sum_j y_j z^{jk}=\left(\sum_d z^{-k a_d}\right)\sum_j x_j z^{jk}\pmod {p'}.
$$

This field identity exercises the direction of every shift. The complex norm estimate is checked separately. The constant coefficients are exactly zero and the odd coefficients of the input vanish modulo the splitting prime by evenness.

| $r$ | $W$ | Splitting prime | Largest nonprincipal squared magnitude | Even nonprincipal maximum squared | Aligned even index |
|---:|---:|---:|---:|---:|---:|
| 149 | 3 | 593 | 3.99820 | 3.99279 | none |
| 149 | 4 | 593 | 8.60301 | 8.60301 | none |
| 397 | 3 | 2377 | 4 | 4 | 44 |
| 397 | 5 | 2377 | 15.83681 | 15.35551 | none |
| 881 | 3 | 5281 | 4 | 4 | 110 |
| 881 | 6 | 5281 | 24.08762 | 24.08762 | none |

For every complex frequency the squared magnitude is the sum of $L^2$ cosines at phases $2\pi k(a_d-a_e)/q$. The transcript gives the maximum centers and error radii in units of $10^{-14}$. The fixed-point enclosure uses the same [elementary error argument as L4](https://github.com/isogeny-labs/crypto/blob/7ca2a70afe9f6a8fd99db936bee66697b47852b5/research/quartic_geometric_audit_20261211/README.md). Reflect to $[0,\pi]$ using a truncated $2\pi$ with angle error below $2\cdot10^{-14}$. The Taylor polynomial through degree 26 has error at most $\pi^{28}/28!<10^{-14}$. Recurrence step $k$ propagates error by at most $10/(2k(2k-1))$ and adds at most $6\cdot10^{-14}$ in truncations. Starting from exact one and summing gives an error below $10^{-9}$ per cosine. The checker verifies the trace $qL$ across all frequencies and the upper inequality in (3) with the even maximum plus its radius. Exact alignment requires every $k a_d$ to vanish modulo $q$ because $a_1=0$.

## Maxima and controls

* Recomputed the largest two-stride mean by iterating all distinct unordered pairs with the weights attached to the original generator. All twelve numerators agree with the [L4 transcript](https://github.com/isogeny-labs/crypto/blob/7ca2a70afe9f6a8fd99db936bee66697b47852b5/research/quartic_geometric_audit_20261211/finite.txt). Uniform maxima satisfy the first inequality of (4) by an integer comparison after subtracting the mean and squaring. For the point-law winner a separate comparison uses the maximum actual weight as a finite density bound on the entire sum. The asymptotic proof separates the exceptional mass instead.
* With the full menu every nonzero generator attains the same maximum over all residues. The six values in panel order are 140, 193, 373, 534, 175 and 483. Check (4) for this menu and exact equality of opposite-stride values for every input.
* An all-ones input has output $L$ everywhere. For a concentrated centered input $q\mathbf1_{j=0}-1$ the output has squared sum $q L(q-L)$ because the shifts are distinct. An abstract quadratic character modulo 17 is even and aligned with both 1 and 2. These tests isolate constant leakage, shift collisions and the failure of universal strict cancellation. The two aligned even modes in the table attain operator norm $L$ on the even centered space. This does not say the geometric incidence vector lies in those modes.

## Exponents and scope

[powers.rs](powers.rs) works directly with the exponent of the last term of (5) after inserting the short-sum bound. It checks the target residual, both logarithmic corrections and adjacent-parameter ties through 4096 using reduced fractions. Additional boundary examples give the following work scales $r^w/(\log(2r))^b$.

| Menu power | Integer $k$ | $w$ | $b$ |
|---:|---:|---:|---:|
| 1/4 | 24 | 1223/4512 | 1/94 |
| 3/10 | 60 | 7379/28560 | 1/238 |
| 8/25 | 150 | 45449/179400 | 1/598 |
| 33/100 | 600 | 721799/2877600 | 1/2398 |

The analytic nearest-reciprocal argument covers the infinite tail. The finite search alone would leave it open. No asymptotic rate is inferred from the small curves.

The inherited geometric energy and probabilistic first-link arguments, the short-sum proof using Weil, and the uniform work theorem have written proofs only. The native checks cover the finite operator, dependence, arithmetic and controls. There are no Lean declarations or kernel certificates for these results. [pcc:unverified]
