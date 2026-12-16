# How much does the pencil matter?

**The ordering reversed.** In the [first comparison](EXPERIMENTS.md) the absolutely simple member had at least as many reduced split fibers as the even member for six selected maps. Across all base-point-free pencils, the absolutely simple member had the higher mean in only **one of six** pairs. Even this reversal is a consequence of the point counts and the class counts. The spread within each curve carries more information than that mean.

The census contains 5,974 rational degree-three classes on twelve curves, including 288 fixed-point pencils and 5,686 base-point-free pencils. The latter include one geometrically cyclic pencil whose two geometric components of ordered triples are exchanged by Frobenius. It had **zero** completely split fibers over the base field and **144** over the quadratic extension.

These are finite enumerations [pcc:unverified]. They do not imply a generic complexity bound.

## Queue and decisions

The queue is in execution order. Predictions below describe the tests, including retrospective checks. No random sampling or preregistration is implied.

| Lead | Prediction and control | Result and follow-up |
|---|---|---|
| G2-06 | The six original comparisons should persist if the chosen pencil is representative. Compare every class, then remove fixed points. | Failed in five pairs on the free mean. Check the eight zero bins by ramification and extension. |
| G2-07 | Every free map has geometric monodromy S3 unless all ramification is triple. Check degree eight and discriminant parity. | One geometric C3. Follow its constant-field twist separately. |
| G2-11 | The sign double cover accounts for the trace left after subtracting two copies of the source. Test degrees one and two. | Trace identities passed. The exceptional C3 splits into two components after extension. |
| G2-10 | A consistent advantage for the same splitting type should persist under changes of quadratic coefficient. Hold the prime and map formula fixed. | Both directions occurred at three of four larger primes. No uniform ordering. |
| G2-08 | Independent sign choices over distinct rational coordinates give distinct Kummer targets modulo simultaneous inversion and fixed signs. | Explicit sign orbits match the branch-stratified formula. Coincident coordinates require a separate stratum. |
| G2-13 | Rational ramification alone explains empty fibers. Compare the source and sign traces after correcting ramification. | Rejected. At 19 the same zero rational branch count admits zero through five split fibers. The exact trace correction accounts for all counts. |
| G2-09 | A nonzero theta translate has at most two rational intersection points. Compare point-pair classes and the degree-two class count. | Singletons occur exactly at nonbranch diagonals. The zero translate is exceptional. |
| G2-12 | Empty reduced supports might persist from degree three to four. Group every four-point set by residual class. | None persisted. The unique largest bin was always twice the canonical class. |

## Replay and coverage

Run in this directory with GCC and assertions enabled. The executable writes its own tables, so run in a fresh directory to preserve references.

```sh
set -eu
src=$PWD
out=$(mktemp -d)
g++ -std=c++17 -O3 -Wall -Wextra -Werror -fsanitize=undefined -fno-sanitize-recover=all campaign.cpp -o "$out/run"
cd "$out"
./run > census.txt
./run ladder > ladder.txt
for table in census profiles exceptional strata ladder; do
    diff -u "$src/$table.txt" "$table.txt"
done
```

[Enumerator](campaign.cpp) uses the field counts, squarefreeness and absolute simplicity checks from [the original source](fibers.cpp). The original main is renamed and never called. The small-field run visits **all** rational pencils on the six matched pairs from the first comparison. The larger run samples the map given by y minus x cubed on each of 16 curves. Only the small-field run enumerates extension fibers and all degree-four classes. Coefficients are in ascending monomial order in the code.

### Complete degree-three distribution

Let $C:y^2=x^6+bx^2+ax+1$, with $b=1$ here. Write $n=\#C(\mathbb F_p)$, $n_2=\#C(\mathbb F_{p^2})$, $w$ for the number of rational branch points of the hyperelliptic map and $m=(n-w)/2$. Write $K$ for the canonical class, $O$ for positive infinity, and a bar for hyperelliptic conjugation. Let $J$ denote the number of rational Jacobian points.

| p | nonzero a | all classes, even / partner | mean split fibers per free pencil, even / partner | zero bins, even / partner |
|---|---|---|---|---|
| 11 | 3 | 196 / 168 | 2.489 / 2.464 | 2 / 0 |
| 13 | 2 | 288 / 192 | 3.582 / 2.625 | 0 / 3 |
| 17 | 4 | 432 / 397 | 4.314 / 4.118 | 0 / 0 |
| 19 | 1 | 399 / 547 | 2.533 / 5.000 | 3 / 0 |
| 23 | 1 | 840 / 702 | 6.789 / 5.458 | 0 / 0 |
| 29 | 1 | 936 / 877 | 4.956 / 4.799 | 0 / 0 |

Every rational degree-three class is $O+E$ with $E$ effective of degree two. Riemann–Roch gives a unique $E$ except for $K$. Exactly $n$ classes are $K+P$ with fixed point $P$. Their split counts are $m$ for branch points and $m-1$ otherwise. For the other classes $E$ avoids $\bar O$ and contains no hyperelliptic pair. Its finite part has monic polynomial $u$ of degree at most two and $y=v$ with $v^2=f\bmod u$. The remaining multiplicity lies at $O$. This enumerates rational classes including nonsplit pairs and doubles.

The special fiber is $O+E$. For the other fibers interpolate a cubic $h$ through $\bar O+\bar E$, with the jets at negative infinity imposed by $y/x^3=-1+O(x^{-4})$. The remaining parameter adds $t u$ to $h$. The residual divisor cut by $y=h$ has binary cubic proportional to $(f-h^2)/u$, retaining roots at infinity. These divisors are equivalent to $3K-(\bar O+\bar E)=O+E$. The cubic varies quadratically in the parameter including its fiber at infinity. The map to the product of the degree-two and degree-three lines is birational by coprime degrees. Its image has arithmetic genus two, hence is smooth. This justifies detecting ramification with the binary cubic.

Two independent totals follow from the symmetric square and counting distinct triples. The code checks both.

$$
J=(n^2+n_2)/2-p,\qquad
\sum_D k_D=\binom n3,\qquad
\overline k_{\rm free}=\frac{\binom n3-m(n-2)}{J-n}.
$$

Here $k_D$ counts reduced completely split fibers. The total is 30,074. The [histograms](census.txt) give p, a, n, J, w, triple total, sign orbits, theta support including zero, four-point total, split count for twice K, then fixed and free bins as count:frequency.

### Ramification and the sign curve

For each free pencil the discriminant is a binary octic. Interpolate at nine parameters and check every other value including infinity. The degree of the gcd with its derivative, plus the double-root correction at infinity, counts **geometric** triple values $t$. Tameness gives $8-2t$ geometric simple values. For $t<4$ the transitive group contains a transposition and is S3. The normalized sign curve $B$ has genus $3-t$ and the ordered closure $R$ has genus $7-t$. For $t=4$ use C3 and track the field of definition of the components.

| t | pencils | total k | mean k | population variance of k |
|---|---:|---:|---:|---:|
| 0 | 5412 | 25619 | 4.734 | 2.403 |
| 1 | 248 | 1056 | 4.258 | 2.579 |
| 2 | 23 | 102 | 4.435 | 3.376 |
| 3 | 2 | 10 | 5 | 0 |
| 4 | 1 | 0 | 0 | 0 |

Rows pool different primes and point counts. The last two strata cannot support a population comparison. [Profiles](profiles.txt) give p, a, t, k, rational simple values d, rational triple values h, sign trace and multiplicity.

For $q=p,p^2$ write $A_q=q+1-\#C(\mathbb F_q)$ and $B_q=q+1-\#B(\mathbb F_q)$. The normalized double cover uses the quadratic character of the discriminant, with the square factor removed at a triple value. There the local character is $\chi_q(-3)$, checked by the leading term over the base field. Over the quadratic extension it is one. A rational simple branch value contributes three points upstairs on the ordered normalization. A rational triple value contributes zero or two. Thus

$$
6k+3d+(1+\chi_q(-3))h=\#R(\mathbb F_q)=q+1-2A_q-B_q.
$$

The extension check evaluates the cubic coefficients by quadratic interpolation, enumerates roots over the quadratic field and doubles the counts for nonrational conjugate parameters. Source point totals are checked independently against direct curve counts. The sign character and root counts are related by permutation parity, so these are consistency tests. For S3 the regular representation contains the trivial and sign characters once each and the standard representation twice. Taking invariants under a transposition recovers the source curve, and under the alternating group the sign curve. This explains the predicted Jacobian factors $J(C)^2$ and $J(B)$. Two trace checks alone do not certify an isogeny or decide simplicity of $J(B)$.

#### Following the eight empty bins

Seven are S3 pencils. They acquire 24, 31 or 89 split fibers after extension. The eighth, at $(p,a)=(19,0)$ with $u=x^2+7$ and $v=18x$, has $t=4$, no rational ramification and $B_{19}=20$. Its discriminant is a nonsquare constant times a square. Frobenius exchanges the ordered components. Over the quadratic extension $B_{361}=-362$ and the ordered point count is $872=2\cdot436$. Four triple values and 144 split values account for $8+864=872$. This resolves the exception without assigning the connected S3 genus formula to it.

[Exceptional rows](exceptional.txt) include all empty pencils and both additional genus-four ordered examples with t equal to three. Fields are p, a, degree of u, packed lower coefficients of u, packed v, t, k, d, h, sign trace, then extension k, sign trace and ordered point count. Packing means constant plus p times linear coefficient.

The trace equation also explains why ramification alone fails. At 19 on the even curve with no rational branch values, the S3 pencils have one through five split fibers and the cyclic pencil has none. Even holding geometric type fixed, at 17 on the perturbed curve two groups with $(t,d,h)=(0,5,0)$ have sign traces 7 and 1, giving one and two split fibers respectively. The full profiles distinguish the sign contribution from the source trace. Hasse–Weil checks apply to connected covers. No equidistribution theorem is inferred.

### Sign orbits and theta intersections

At fixed distinct rational x-coordinates, take signed lifts to the curve and identify simultaneous hyperelliptic inversion. With $j$ rational branch coordinates among three there are $2^{\max(0,2-j)}$ orbits. The code constructs these orbits directly and checks the sum over $\binom wj\binom m{3-j}$ choices. For a theta embedding based at a geometric Weierstrass point, equality of two signed sums up to inversion forces twice a changed partial sum to vanish. Up to simultaneous inversion, two sign patterns of length three differ in at most one place. A singleton of order dividing two is precisely a branch point. Thus at fixed distinct coordinates the orbits also count different Kummer targets. This is not a claim of injectivity across different coordinate triples. The other reduced triples contain one conjugate pair and number $m(n-2)$, checked against the global count.

For the rational theta difference map, conjugate the second point to convert differences to sums relative to $K$. All canonical pairs give zero and all other degree-two effective divisors are unique in their class. This gives the ordered-pair multiplicities $n$ at zero, one on $n-w$ nonbranch diagonals and two on the remaining represented nonzero classes. The program groups pairs by that equivalence and checks the support against the missing closed degree-two points. These are counts of rational preimages. Geometric intersection multiplicity at a tangent is two. The identity translate is the entire curve.

### Four-point follow-up

For each rational four-element set $D$, label its class by $3K-D$. With four distinct coordinates, interpolate a cubic through the points and take the residual degree-two divisor, storing its finite monic polynomial, ordinate modulo it and any infinity sign. If a conjugate pair occurs, remove it and conjugate the other two points. Two conjugate pairs give the canonical residual class.

All **192,932** sets were grouped. The sums match $\binom n4$ separately on all twelve curves, with no empty class. The largest bin in each case was uniquely $2K$, of size $\binom m2$, independently counted by pairs of split unbranched coordinates. Indeed the complete system of twice K is the pullback of quadratics on the hyperelliptic line. For example, at 19 on the even curve the largest bin has 45 members and the next has 17. The extra dimension of the complete linear system changes the comparison. None of these observations proves that every class has a reduced split representative in an arbitrary family.

[Strata rows](strata.txt) give p, a, theta singleton classes, theta double classes, sign orbits, split fibers in twice K, then the full degree-four histogram as count:frequency.

### Matched larger fields

The [larger-field rows](ladder.txt) use $t=y-x^3$. For each p and b, pair the even member with the first positive smooth perturbation passing the [Frobenius certificate](EXPERIMENTS.md). The nonzero linear term breaks the even involution. The certificate independently excludes all elliptic factors. Each row gives p, a, b, n, quadratic point count, the two Weil coefficients A and B, geometric triple count, split count, rational simple and triple values, and sign trace. This sample tests arithmetic variation, not a proof that a correspondence extends over a moduli space.

| p | b = 1, even / partner | b = 2, even / partner |
|---|---|---|
| 43 | 0 / 11 | 11 / 5 |
| 127 | 18 / 22 | 24 / 9 |
| 251 | 60 / 55 | 33 / 50 |
| 509 | 87 / 76 | 112 / 86 |

All 16 maps have one geometric triple value. The simple partner wins three comparisons and loses five. Changing b reverses the direction at 43, 127 and 251. This rejects a uniform ordering even within a common ramification type. A balanced random sample would be needed for a population estimate.

### What remains open

The census explains the means by divisor counting, the most extreme empty bin by a constant-field twist and the residual variation by source and sign traces. The finite samples leave the distribution of sign traces across families and the geometry of singular signed images unresolved. Repeating the same deterministic maps would not settle those questions. The G2-05 exponent question remains open. These tests measure geometric counts only.
