# Arithmetic checks and reproducibility

[Protocol fixed in 16492206](https://github.com/isogeny-labs/crypto/commit/16492206c7dae0877179cc44152d605176a0ab69) · [Census](strip.rs) · [Raw output](finite.txt) · [Proof](README.md)

## Frozen comparisons

The first four previously tested fields reproduce [L9's transcript](https://github.com/isogeny-labs/crypto/blob/db87ce7f48e95cb4d5586da5991858e5ac89cf70/research/quartic_two_prime_20261211/finite.txt). The new fields are 2039 and 8191. Counts below exclude $p\mid c$ except the column giving the number rejected. The predictions use the full asymptotic widths, including at small primes. [pcc:unverified]

| $p$ | Rejected | Full $T_p$ | Same $S_p$ | Cross | Edge | Tail | $T_p/M_p$ | $2S_p/M_p$ | Ratio omitting $L_p$ |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|257|0|2|0|0|0|2|0.001361|0.000000|0.004180|
|521|8|4,359|2,127|2,170|40|22|0.447223|0.436450|1.389584|
|1153|32|42,374|21,094|21,027|124|129|0.790085|0.786617|1.582914|
|2039|266|488,569|244,022|242,928|984|635|0.967611|0.966572|3.855326|
|4099|559|2,213,413|1,105,072|1,101,529|3,153|3,659|0.999786|0.998310|2.561952|
|8191|1,558|11,745,927|5,870,321|5,858,895|12,233|4,478|0.999597|0.999147|1.999194|

The four region columns sum to the full count. Tail takes precedence whenever $x$ is in the final partial bin for its rounded coefficient. Otherwise classify $y$ in the same complete bin, a different complete bin (cross), or outside their union (edge). The transcript's outside diagnostic counts $y$ outside the whole $X_a$, including cases with $x$ in a tail. It overlaps these categories.

At 257 only 62 of 66,178 integer positions retain a positive admissible $a$. Both pairs are in the tail and neither second coordinate is in $X_a$. At 521 the retained width is 173,428 of 387,235. At 4099 and 8191 every position survives. Approximating the width by the full window at very small fields can dominate the error. The six fields were selected examples and give no empirical estimate of the prime-field average or exceptional fraction.

## Enclosures before ordinarity

For complete $x$ bins the following are **raw** counts before $p\mid c$ is checked. The transcript also gives the exact area and the area gained or lost by each rectangle construction.

| $p$ | Exact | $m=1$ | $m=4$ | $m=16$ |
|---:|---:|---:|---:|---:|
|257|0|[0, 0]|[0, 0]|[0, 0]|
|521|4,345|[2132, 6474]|[3791, 4863]|[4224, 4484]|
|1153|42,277|[21115, 63446]|[36861, 47566]|[40938, 43576]|
|2039|488,198|[244118, 732942]|[427345, 549315]|[472950, 503421]|
|4099|2,210,310|[1105341, 3316892]|[1933998, 2486945]|[2130910, 2289385]|
|8191|11,743,006|[5871094, 17613697]|[10275924, 13210683]|[11375985, 12109682]|

The coefficient traversal generates even $b$ at each first prime. A reverse traversal starts at each second prime and steps through the matching congruence. The ordered pair sets are compared exactly per $a$, including rejected pairs. They share segmented prime tables. Trial division independently checks both orders on a deterministic sample (every 200,003rd pair starting at the first, and the last, per coefficient). The checker also rescans the entire order window with explicit nearest-even rounding and checks the window endpoints by squaring.

The third computation maintains two sliding histograms of $-y\bmod Q$ over second primes. It reads one entry per first prime, which sums the same dot product as a histogram of both lists. No pair lists enter. The checker tests the area identities, nesting, enclosure, the one-piece identity and an exhaustive toy grid with negative endpoints and singleton pieces. Other controls cover invalid residues, distances, ties, coefficient cutoff and nonordinary pairs. Totients by direct coprimality checks agree with the exact divisor expansion after clearing denominators. All decisions and counts are integral. Only expected values and displayed ratios use floating point.

## Supplementary constant enclosure

After the frozen census, [constant.rs](constant.rs) checked the coefficient in (2) separately using integer arithmetic at scale $10^{12}$. See [output](constant.txt). The finite product through $N=10^6$ is rounded outwards after every factor. The omitted log product is at most $\sum_{j\ge N}j^{-2}\le1/(N-1)$, so multiplying the upper endpoint by $(N-1)/(N-2)$ suffices by $\exp(t)\le1/(1-t)$ for $0\le t<1$. Cubing brackets both endpoints of integration and the integral equals $(7\beta-5\alpha)/16$. Thus the coefficient of $R^{4/3}/\log^3R$ lies in
$$
 [0.012625365366,\ 0.012625378343].
$$
This interval bounds the constant in the formula. It gives no numerical bound for its asymptotic remainder.

## Verification status

| Mathematical statement | Evidence | Formal status |
|---|---|---|
| Moving-modulus estimate under endpoint packing | [Derivation and versioned input](AUDIT.md) | Written proof, no Lean declaration |
| Field and block estimates (1) and (2) | [Argument](README.md), finite enclosures and constant check | Written proof, no Lean declaration |
| Geometric realization and exception transfer | [Hypotheses and dependency links](README.md#what-reaches-plane-quartics) | Uses L8 and L9, no Lean declaration |

The Rust tests check arithmetic on the stated inputs. The external analytic number theory and geometry have no machine-checked proof in this package. No Lean toolchain was present on the execution path.

## Clean replay

Use a 64-bit host and native rustc (tested with 1.100.0, 0ef1bc386). No crates or network access are needed. From this directory run

```sh
set -eu
sha256sum -c FROZEN.sha256
sha256sum -c SHA256SUMS
for name in strip constant
do
  rustc --edition=2021 -O -D warnings -C overflow-checks=yes "$name.rs" -o "$name"
done
./strip > replay.txt
./constant > bound.txt
diff -u finite.txt replay.txt
diff -u constant.txt bound.txt
```
