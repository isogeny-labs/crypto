# G2-14 · What remains after pairing conjugate pencils?

**Ramification counts leave most of the trace variation unexplained.** On each of the twelve curves, between 87.7% and 99.6% of the variance of the discriminant trace remains within groups with the same geometric triple count and rational branch counts. This comparison gives equal weight to hyperelliptic orbits and excludes the one cyclic pencil. It measures a finite population. It does not establish a limiting distribution.

[Exact results and rounded variances](traces.txt) · [Audit program](traces.cpp) · [Original census](CAMPAIGN.md)

## An exact first moment

Use the census notation. Let $J$ be the number of rational Jacobian points, $n$ the number of rational curve points and $w$ the number of rational Weierstrass points. On each of the $J-n$ base-point-free pencils let $k,d,h$ count reduced split, simple branch and triple branch fibers over the ground field. Write $B$ for the trace defined by the normalized discriminant cover, including the disconnected case. For characteristic greater than three, summing over rational free pencils gives

$$
\sum B=(J-n)(2n-p-1)-n(n-1)(n-2)-(1+\chi_p(-3))(n-w).
$$

To see this, a rational triple fiber $3P$ is free exactly when $P$ is not Weierstrass. A double fiber $2P+Q$ with distinct points is free exactly when $P$ is not Weierstrass and $Q$ is not its hyperelliptic conjugate. The multiplicities force both points to be rational. Thus the sums of $h$ and $d$ are $n-w$ and $(n-w)(n-2)$ respectively. The free split count is $\binom n3-(n-w)(n-2)/2$. Substitution into the fiber identity

$$
B=2n-p-1-6k-3d-(1+\chi_p(-3))h
$$

cancels the terms involving rational double fibers. The code checks both branch totals and the first moment against the stored profiles. A change in the raw trace mean at fixed field size can therefore come entirely from changes in these three input counts.

## Removing the involution

Hyperelliptic conjugation sends a degree-three class $D$ to $3K-D$. It preserves the fiber profile. A fixed class has $2D=3K$, so $D-K$ is a theta characteristic. The six odd characteristics give pencils with a base point. The ten even ones correspond to unordered partitions of the six geometric branch points into two triples. Indeed each triple of Weierstrass points gives a free half of $3K$ and its complement is equivalent. Distinct noncomplementary triples cannot be equivalent since they share a point and a free pencil has disjoint fibers.

The audit constructs Frobenius-stable partitions by two routes.

1. For a partition whose halves are individually rational, write the monic sextic as $UV$ with two monic cubics. The pencil parameter $s=y/U$ gives the binary cubic $s^2U-V$. For exchanged halves write $f=U^2-eV^2$ with $e$ nonsquare, $U$ monic cubic and $V$ of degree at most two. The norm-one parameter $y/(U+\sqrt e V)=(s+\sqrt e)/(s-\sqrt e)$ gives $2sU+(s^2+e)V$. Use the homogeneous fiber at infinity in both cases. Double critical points of $U/V$ lift twice, since its branch-change values correspond to the original squarefree sextic's roots. The binary Wronskian counts these points, including infinity.
2. Independently recover the cycle lengths of Frobenius from gcds of $f$ with $X^{p^i}-X$ for $1\le i\le6$. A preserved half is a union of cycles of total length three. Exchanged halves alternate within every cycle, which requires all lengths even. Divide the sum of both counts by two to forget the order of the halves.

Both methods gave the same fixed count on every curve. Subtracting the reconstructed invariant profiles leaves even multiplicity in every profile bin. The 5,686 free pencils yield 14 invariant pencils and 2,836 pairs, hence 2,850 orbits. The cyclic pencil is invariant. The variance comparison uses the remaining 2,849 orbits.

## How to read the comparison

On each curve separately, group S3 orbits by $(t,d,h)$, where $t$ counts triple branch values over the algebraic closure. A bin of multiplicity $m$ with $u$ invariant pencils contributes $(m+u)/2$ orbits. The last column reports

$$
\frac{\sum_g \sum_{i\in g}(B_i-\bar B_g)^2}{\sum_i(B_i-\bar B)^2}.
$$

Here $i$ indexes orbits. This also measures the residual variation in the split count relative to its group mean in units of trace squared, since within a group $B_i-\bar B_g=-6(k_i-\bar k_g)$. The total variances of split counts and traces need not be proportional across groups.

The two variance columns are population variances of the trace divided by p, first per S3 pencil and then per S3 orbit. The largest absolute change was 0.052 on the even curve over 11. The pairing adjustment is small here. The group labels omit nonrational simple branch cycle lengths and branch positions. Those remain possible sources of variation. Neither the variance ratios nor the first moment imply an improvement in computational complexity.

## Reproduce

Run from this directory with assertions enabled. The program reads [profiles.txt](profiles.txt) and [census.txt](census.txt) and checks the invariant counts independently from the defining sextics. It reuses the recorded free-pencil profiles for the moments [pcc:unverified].

```sh
set -eu
out=$(mktemp -d)
g++ -std=c++17 -Wall -Wextra -Werror -O2 -fsanitize=undefined -fno-sanitize-recover=all traces.cpp -o "$out/traces"
"$out/traces" > "$out/traces.txt"
diff -u traces.txt "$out/traces.txt"
```

The first six columns are prime, perturbation coefficient, free pencil count, invariant free pencil count, orbit count and sum of traces. These include the cyclic pencil. The final three columns use S3 alone.
