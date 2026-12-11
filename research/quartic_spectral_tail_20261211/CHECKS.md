# Verification and replay

The [protocol](MODEL.md) was frozen in [ba5172e7](https://github.com/isogeny-labs/crypto/commit/ba5172e7bd3783dd6cf7dd64c673d9fb954e7b68) before the new runs. The [proof](README.md) and [finite transcript](finite.txt) have different scopes. The finite calculations test identities and inequalities on nine cases, with a separate alignment control. The asymptotic claim uses the proof.

## Clean replay

Run in a fresh copy of this directory on a 64-bit platform. The recorded build used rustc 1.100.0 (0ef1bc386). No crate downloads or other inputs are required.

```sh
sha256sum -c SHA256SUMS
sha256sum -c FROZEN.sha256
rustc --edition=2021 -D warnings -C overflow-checks=yes -O check.rs -o check
./check > replay.txt
diff -u finite.txt replay.txt
```

## What the counts show

The first six cases use [L4's geometric certificates](https://github.com/isogeny-labs/crypto/blob/7ca2a70afe9f6a8fd99db936bee66697b47852b5/research/quartic_geometric_audit_20261211/GEOMETRY.md) for three synthetic smooth quartics. [check.rs](check.rs) starts at the certified coordinates. It enumerates all ordered triples containing a base entry, assigns each of the four frozen signed sums to each off-base entry, removes duplicate classes, then counts the nonzero differences. Rebuilding the unsigned three-point distribution rejects seven zero triples in each case and retains all 26, 118 and 34 accepted special draws respectively. The last three cases use independent prime cyclic groups and a unit impulse at residue 1.

| Order | Length | Integer collisions at k=4 | Modular collisions | Nonprincipal eighth moment | Large modes |
|---:|---:|---:|---:|---:|---:|
| 149 | 2 | 70 | 70 | 10,104 | 60 |
| 149 | 3 | 639 | 639 | 88,011 | 26 |
| 397 | 2 | 70 | 70 | 27,464 | 170 |
| 397 | 4 | 4,096 | 4,096 | 1,556,480 | 48 |
| 881 | 2 | 70 | 70 | 61,344 | 367 |
| 881 | 5 | 10,753 | 10,753 | 9,072,015 | 50 |
| 17 | 4 | 4,096 | 4,918 | 13,152 | 0 |
| 31 | 5 | 10,753 | 15,265 | 67,325 | 0 |
| 97 | 8 | 178,032 | 276,180 | 9,736,064 | 2 |

At order 17 and length 4, replacing the modular collision count by the integer one gives $16\cdot4096-4^8=0$. The correct value is $16\cdot4918-4^8=13152$. This case was retained as an explicit regression after the run. Conversely, merely having $L^k\ge r$ need not produce strict extra collisions, as order 881 and length 5 illustrate at k=4. The order-881 length-5 case does have strict extra collisions among the six tested moments.

## Independent moment routes

For every $1\le k\le6$ use three calculations.

1. Start with one empty product. Extend the histogram of exact integers one factor at a time and reduce it by residue. Check the two squared sums and their ceiling-factor inequality. For the matrix bound use the looser dyadic upper bound $J_L\le 1+\lfloor\log_2 L\rfloor$. Subtract the principal $L^{2k}$ after multiplying the residue energy by $q=r-1$. Verify equality with the scaled variance in (4) by integer arithmetic.
2. Independently enumerate the powers of a primitive root and the differences of the cyclic indices of the interval elements. Take the kth cyclic convolution power of this ratio histogram. Its entry at zero must equal the modular collision count since a product of k ratios is one exactly for a collision.
3. For every frequency evaluate the cosine sum on that ratio histogram, enclosing $b_\chi$. Raise the nonnegative intervals to power k with outward integer rounding, sum over nonprincipal frequencies and require containment of the exact result. Check the principal squared magnitude $L^2$ separately. The transcript records all six nonprincipal moments in order.

## Split, projection and maxima

Take $t=3L^2/5+1/7$. Membership in the large set requires the entire interval for $b_\chi$ to lie above $t$, and the checker requires the remaining intervals to lie below. It also checks conjugate pairing. The constant character is excluded. The number of large modes can be substantial in small cases. The asymptotic estimate uses an adjustable threshold or the partial sum in (2).

Let $g$ be the first primitive root, $x_j=qC(g^j)-\sum_{u\ne0} C(u)$ and $y_j=qH(g^j)-L\sum_{u\ne0}C(u)$. These are scaled centered input and output. For the impulse the output squared sum must equal $qL(q-L)$. Form the real cyclic projector kernel by summing $\cos(2\pi js/q)$ over large indices $s$ and dividing by $q$. Convolve it with $y$ to obtain the large projection. Subtract from $y$ to get the small projection. Check

$$
\max_j |y_{\rm large}(j)|^2\le q^{-1}\sum_j x_j^2\sum_{b_\chi>t,\chi\ne1} b_\chi,\qquad
\sum_j |y_{\rm small}(j)|^2\le t\sum_j x_j^2.
$$

The checks use upper endpoints on the left and lower endpoints on the right. The transcript reports the upper absolute maximum scaled by $10^5$ and upper squared sum scaled by $10^{10}$. An abstract alignment example modulo 17 puts the quadratic character in the large set for length two. Its output doubles exactly. An all-ones input also doubles, illustrating why the constant must be accounted for separately.

For each input enumerate every distinct pair, with the same weights on each original generator for both multipliers. All twelve geometric pair numerators agree with the [L4 transcript](https://github.com/isogeny-labs/crypto/blob/7ca2a70afe9f6a8fd99db936bee66697b47852b5/research/quartic_geometric_audit_20261211/finite.txt). Also verify the full menu gives a common value at every generator. Under uniform weights, write $\Delta=\sum M-L\sum C$ over the nonzero inputs. The squared ratio in (2) is $q\Delta^2/\sum x_j^2$. Compare it with the sum of the largest $m-1$ lower endpoints for the maximizing pair and the full menu. Round the ratio up to a multiple of $1/64$ and check (3) after raising the squared inequality to each integer power k. The point law is tested by direct enumeration. The proof handles its exceptional mass separately.

## Error bounds and proof status

The fixed-point unit is $10^{-14}$. Reflect each angle into $[0,\pi]$. Truncating $2\pi$ to 6.28318530717958 and the angle to this grid gives error below $2\cdot10^{-14}$. Cosine is 1-Lipschitz and the Taylor remainder through degree 26 is at most $\pi^{28}/28!<10^{-14}$. The recurrence at step j multiplies prior error by at most $10/(2j(2j-1))$ and adds at most $6\cdot10^{-14}$ by truncation. Starting with exact one gives total error below $10^{-9}$ per cosine. Thus the spectral radius of uncertainty per squared magnitude is $L^2\cdot10^{-9}$. For the projector the number of modes is at most q, so each output coordinate has error at most $10^{-9}\sum|y_j|$, plus one final rounding unit at scale $10^5$.

[exponents.rs](exponents.rs) uses a common denominator of 21,600. It checks the two requested margins, the boundary powers, and all k through 4096 at the corners of the affine ranges. The increasing and decreasing formulas in the proof handle all larger integers. The model reduction, selector argument, integer matrix lemma and asymptotic envelope are written mathematics with no Lean declarations or kernel checks. These computations give no timing or target recovery results. [pcc:unverified]
