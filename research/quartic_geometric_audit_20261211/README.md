# A finite audit of the signed stride bound on plane quartics

The [frozen protocol](MODEL.md) selects three smooth synthetic quartics over fields of size 5, 7 and 11. The [geometric certificates](GEOMETRY.md) give full prime Jacobian orders 149, 397 and 881 and determine the point-class labels. This study checks equations (2)–(5) of [L3, PR #7835](https://github.com/isogeny-labs/crypto/blob/483720f7290333fc07c3fea55816d933c098a1d8/research/quartic_stride_maximum_20261211/NOTE.md) on those actual point sets. [pcc:unverified]

**Findings.** The largest avoidable energy factor here is 1,296 from counting equivalent placements of the four sign patterns. A centered second-moment inequality puts an upper bound within 7.3% of the exact mean for each maximizing pair and within 17.2% for each tested six-element menu. A shortcut that fixes one multiplier to one misses the maximizing pair under the point law in four of six cases. All results concern a lag-incidence estimate. They give no new asymptotic exponent, lower bound for unrestricted algorithms or measured success rate.

## Exact menu results

Let $P$ denote the embedded points, $F$ the frozen base of size $B$, $N=|P|$, and $S_z$ the set of classes represented by a signed triple containing $z\in P\setminus F$ and a base point. In the following sums $g$ runs over **nonzero** classes. Write

$$
C(h)=\sum_{z\in P\setminus F}|S_z\cap(S_z-h)|,\qquad
H(x)=\sum_{1\le d<W} C(dx),\qquad M_U(g)=\max_{u\in U}H(ug).
$$

For a fixed menu $U$ the mean is $\sum_g w_g M_U(g)/D$ with $D=\sum_g w_g$. Uniform weights are one. Point weights count ordered unsigned triples of rational points summing to $g$. The same input is used across all choices. We maximize the **mean for a fixed pair**, allowing the subsequent choice within that pair to depend on the generator. Neither the menu nor the stride can depend on a fresh starting position.

| $p$ | $W$ | Uniform best pair | Uniform mean | Point best pair | Point mean | Point mean with 1 required |
|---:|---:|---|---:|---|---:|---:|
| 5 | 3 | 1,55 | 11246/148 | 71,74 | 17272/209 | 17122/209 |
| 5 | 4 | 1,17 | 16212/148 | 16,74 | 25005/209 | 24482/209 |
| 7 | 3 | 1,173 | 75450/396 | 14,198 | 202559/993 | 202358/993 |
| 7 | 5 | 1,173 | 143304/396 | 14,198 | 379079/993 | 376491/993 |
| 11 | 3 | 1,20 | 67774/880 | 1,55 | 51541/505 | 51541/505 |
| 11 | 6 | 1,200 | 155138/880 | 1,176 | 104521/505 | 104521/505 |

The checker visits 10,878, 78,210 and 386,760 unordered distinct pairs respectively, each at both horizons under both laws, for 1,903,392 cases. For each of the twelve settings it also constructs a greedy six-element public menu. The full lists and exact means are in [finite.txt](finite.txt). At $p=11,W=6$ the point-law menu $(176,1,218,54,434,208)$ gives $131036/505$. Greedy construction gives a witness only.

**Independent uniform check and negative controls.** Changing $g$ to $ug$ in the uniform sum reduces a pair to $(1,v/u)$. Using $2\max(a,b)=a+b+|a-b|$, twice the optimal numerator is

$$
2\sum_g H(g)+\max_{t\ne0,1}\sum_g|H(g)-H(tg)|.
$$

The transcript checks this against exhaustive enumeration. Since $C$ is even, opposite strides agree on every generator, whereas some ratios give a strictly positive absolute difference. Thus distinct choices can be completely dependent. Under the point law the single-stride numerators vary, for instance from 12,572 to 15,535 at $p=5,W=3$. The change of variable also permutes the weights. The last column quantifies the error of ignoring that permutation. We added the strict inequality in the first row as a regression check after observing the exhaustive outcomes.

## Finite sharpening for any input law

For a menu of size $m$ define $X_i=H(u_i g)$, $T=\sum_i X_i$, $Q=\sum_i X_i^2$. All expectations use the same arbitrary probability distribution on $g$. Then

$$
\mathbb E M_U\ \le\
\frac{\mathbb E T+\sqrt{(m-1)\mathbb E(mQ-T^2)}}{m}
\ \le\ \sqrt{\mathbb E Q}.
$$

For the first inequality subtract $T/m$ from every entry. The centered entries sum to zero. The square of the largest centered entry is at most $m-1$ times the sum of the squares of the others by Cauchy–Schwarz. Rearranging gives $(m M_U-T)^2\le(m-1)(mQ-T^2)$ pointwise. Average and apply Cauchy–Schwarz once more. The case $m=1$ is equality. For the second inequality take the scalar product of $(1,\sqrt{m-1})$ and $(\mathbb E T,\sqrt{\mathbb E(mQ-T^2)})$ and use $(\mathbb E T)^2\le\mathbb E T^2$. The correction is a sum of pairwise squared differences, so common fluctuations do not inflate it. For opposite strides the centered bound is exact.

In the transcript, `sum` and `scatter` are the weighted totals of $T$ and $mQ-T^2$. Divide by $D$ to obtain expectations. For the twelve extremal pairs the centered bound divided by the exact mean ranges from 1.02881 to 1.07231 (rounded). Using $\sqrt{\mathbb E Q}$ gives 1.17715 to 1.29548. The corresponding centered range on the twelve greedy menus is 1.07987 to 1.17179. This sharpening uses joint data. Its evaluation on a few curves gives no uniform bound on the growth of that correction.

## Where the other factors enter

**Character bound (2).** For each $k\ne0$ the program encloses $\sum_{x,y\in P}\cos(2\pi k(x-y)/r)=|\widehat{1_P}(k)|^2$. The maximum squared magnitudes are approximately 19.20762, 37.07969 and 39.14122 against $16p=80,112,176$. The transcript gives the integer centers and radii in units of $10^{-14}$. All upper endpoints are below their caps.

For the error bound use $3.14159265358979<\pi<3.14159265358980$, obtainable for example by the alternating series in Machin's formula $16\arctan(1/5)-4\arctan(1/239)$ through powers 23 and 7 with the first omitted terms. Reflection into $[0,\pi]$ and truncation give angle error below $2\cdot10^{-14}$. Cosine is 1-Lipschitz. Through degree 26 its Taylor remainder is at most $\pi^{28}/28!<10^{-14}$. For term $k$ the fixed-point recurrence propagates the previous error by at most $10/(2k(2k-1))$ and introduces at most $6\cdot10^{-14}$ by truncation. The first term starts from exact one and the factor is below one from $k=2$ on. Summing the resulting term errors is below $10^{-9}$ per cosine. The radius is $N^2$ times that tolerance.

**Convolution (3).** Let $R=1_F*1_P$ with multiplicities and $K_f(h)=\sum_x f(x)f(x+h)$. Write $E=\sum_h K_R(h)^2$. All base differences away from zero are unique. Parseval separates the constant character, giving the intermediate bound

$$
E\le (BN)^4/r + A^2(2B^2-B-B^4/r)\le E_0,
\quad E_0=(BN)^4/r+256p^2(2B^2-B)
$$

where $A$ is the certified upper bound on the largest squared character magnitude. The table rounds the intermediate column. The exact comparison with $E_0$ uses integer arithmetic.

| $p$ | $B$ | $E$ | Intermediate | $rE_0$ | $E_0/E$ |
|---:|---:|---:|---:|---:|---:|
| 5 | 2 | 586 | 2313.15 | 5742336 | 65.77 |
| 7 | 2 | 1530 | 8597.03 | 30039808 | 49.46 |
| 11 | 3 | 3238 | 23216.26 | 409679616 | 143.61 |

**Multiplicity and signs (4).** For each distinguished off-base label $z$, enumerate all four signed sums of $(z,a,x)$ for $a\in F,x\in P$ with multiplicity, giving $R_z$. Permuting the three slots merely permutes the four allowed patterns. Hence the number of translated or reflected convolutions needed is four, even in the presence of repetitions. The generic $6s=24$ construction covers identical possibilities repeatedly. Reducing 24 to four saves a factor $6^4=1296$ in this energy envelope, or 36 after taking the square root. This exact simplification requires the frozen permutation symmetry.

The checker independently enumerates ordered triples and compares their represented sets with the positive supports of $R_z$. It counts each lag both by ordered differences and by intersecting the shifted indicators. For $q=N-B$, the columns after the nonzero energy implement the chain

$$
\sum_h C(h)^2
\le \sum_h\left(\sum_z K_{R_z}(h)\right)^2
\le q\sum_z\sum_h K_{R_z}(h)^2
\le q^2 4^4 E.
$$

The first step is monotonicity for nonnegative functions, the second is Cauchy–Schwarz, and the last uses the triangle inequality on four Fourier terms of equal magnitude and Parseval.

| $p$ | Nonzero energy | All shifts | Multiplicity | Cauchy | Four patterns |
|---:|---:|---:|---:|---:|---:|
| 5 | 181124 | 200724 | 871822 | 1005576 | 2400256 |
| 7 | 3001574 | 3262695 | 9440918 | 10347824 | 25067520 |
| 11 | 1204242 | 1336011 | 5379636 | 6241440 | 20723200 |

**Lags and maximum (5).** For every reported menu the checker compares the square of the exact mean to the following successive upper bounds. Multiply the four terms by $D$ to recover the transcript columns `peak2`, `sum2`, `density` and `lag`.

$$
\mathbb E M_U^2\ \le\ \mathbb E Q
\ \le\ \frac{m\max_g w_g}{D}\sum_{x\ne0} H(x)^2
\ \le\ \frac{m\max_g w_g}{D}(W-1)^2\sum_{h\ne0}C(h)^2 .
$$

The first two inequalities use pointwise comparison and the permutation $g\mapsto ug$. The last uses Cauchy–Schwarz over lags and the permutation $x\mapsto dx$. Uniform weights give the L3 estimate before substituting (4). For point weights this finite density bound keeps special draws in full. Replacing weights by the maximum can be expensive. At $p=11,W=6$ the six-stride point menu has weighted $Q$ total 92,726,563 against a density cap of 1,542,380,976. Including lag Cauchy gives a bound on the mean 7.98 times the exact value before any geometric majorization. This finite comparison does not assume that the maximum atom stays of order $1/r$ along a family.

## Replay and proof status

Use a fresh copy of the directory and a 64-bit Rust compiler. The recorded build used rustc 1.100.0 (0ef1bc386). No external crates or input files are needed.

```sh
sha256sum -c SHA256SUMS
sha256sum -c FROZEN.sha256
rustc --edition=2021 -D warnings -C overflow-checks=yes -O audit.rs -o audit
./audit > replay.txt
diff -u finite.txt replay.txt
```

The [freeze commit](https://github.com/isogeny-labs/crypto/commit/a5c9c79c3a7344c7a953f32a3deb2c8a09537eae) precedes the numerical run. Geometry and the order and incidence arguments map to [curve.rs](curve.rs). Spectral enclosures, energies, exact menu tests and the centered inequality map to [audit.rs](audit.rs). Floating-point calculations only format diagnostics. The logical tests use integers. These are written arguments and finite replays without Lean declarations or kernel certification. No line collection, elimination, target descent or timing results are inferred from this audit. [pcc:unverified]
