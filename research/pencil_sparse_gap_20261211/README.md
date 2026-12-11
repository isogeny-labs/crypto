# Sparse pivot updates can give a quartic presentation gap

Analytic draft for [#7834](https://github.com/isogeny-labs/crypto/pull/7834).
This follows [#7831](https://github.com/isogeny-labs/crypto/pull/7831)
and [#7801](https://github.com/isogeny-labs/crypto/pull/7801).
There are no new measurements. This argument is awaiting review.

## The algorithm and statement

For each d ≥ 3, take the supremum over primes p > d and ordered degree-d
plane pencil generators with reduced complete-intersection base and smooth
geometric generic member. On a common pair of coefficient arrays compare
the given, centered and rebased policies of the
[dense specification](https://github.com/isogeny-labs/crypto/blob/a949b57eded9debb4668924deea1bb20a8775acb/research/pencil_rank_gap_20261211/PROTOCOL.md).
Keep its transformations, including selector, failure branch and inverse
checks, and replace only the rank kernel as follows.

In degree n=d+k for k=0,…,d−2, insert all monomial multiples of the first
form, then all multiples of the second, in descending lex order X>Y>Z.
Store each row as an ordered map from monomials to nonzero residues.
If its leading key has a pivot, subtract the leading coefficient times
that normalized pivot, visiting each entry in its support, including the
leading one. Perform one multiplication and one subtraction per visited
entry, treating missing keys as zero. Delete any resulting zero. Otherwise
invert the leading coefficient and multiply every stored entry by the
inverse before storing the pivot. No shortcuts for units. Check leading
keys, pivot units and dimensions. Below d return the ambient dimensions.

**Claim.** The largest ratio of costs for two policies on one input grows
as Θ(d⁴) in unit-weight field operations, including setup. The field can
grow with d. Comparisons, key operations and memory require separate
accounting. This says nothing about elapsed time or the complexity of the
underlying Hilbert problem.

**Upper bound.** For each k there are R=2 binom(k+2,2) independent rows
by coprimality, and W=binom(n+2,2) columns. Each row pays for at least
one inversion, at most W normalization multiplications and at most R−1
pivot hits of at most 2W operations each. The full degree range therefore
costs Ω(d³) and O(d⁷), including O(d³) setup. Late fill-in cannot increase
the resulting O(d⁴) ratio.

## An explicit change to the grid

Write U=X+Y+Z and use the two forms

    A = X^d − X Z^(d−1) − Z^d
    G = U^d − U Z^(d−1) − 2 Z^d.

Supply **F = A − G/2 and G** to every policy. The generator mixture is
essential to this argument. It makes the first pivots dense in the given
frame and leaves them sparse after centering.

In coordinates X,U,Z the base in Z=1 is the product of the root sets of
h_c(T)=T^d−T−c for c=1,2. There are no points at infinity. Over the rationals
a common root of h_c and its derivative would have to be −dc/(d−1),
whose absolute value exceeds one, contradicting d T^(d−1)=1. Exclude
primes dividing either nonzero discriminant. The base then has d² simple
geometric points. In the affine chart a singular member of A+tG with t
transcendental would require both derivatives to vanish. The two coordinates
would be algebraic over the constant field, so A+tG=0 would force A=G=0,
contradicting simplicity. At infinity the X and U partials cannot vanish
simultaneously. Invertible mixing preserves these promises.

A projective diagonal symmetry in X,U,Z scales the two affine root sets
separately. If a scale r preserves a set, h_c(rT)=r^d h_c(T) by separability.
Comparison of constant and linear coefficients gives r^d=1 and r=r^d.
Hence both scales are one. This rules out nonidentity diagonal symmetries
in this frame. It does not classify the entire projective stabilizer.

## The cheap policy

The selector on G reads 1,d,d at Y^d, XY^(d−1), ZY^(d−1) respectively.
Substitution Y ↦ Y−X−Z replaces U by Y. The Z^d terms of F cancel.
Centered F has four terms, G has three. Their leading terms are X^d and
Y^d. All leading multiples are distinct below degree 2d, so no reduction
is needed. Each multiplier costs two inversions and seven multiplications.
With the eight triangular shifts and selector from #7831 the exact total is

    16 binom(d+2,3) + 6 + 9 binom(d+1,3) = Θ(d³).

## Why the expensive policy hits dense pivots

Dehomogenize at X=1 using y=Y/X and z=Z/X. Write f,g for the resulting
F,G. The first binom(k+2,2) columns are the terms of total y,z degree at
most k. They are precisely the multiples of X^d. The first block of rows
has distinct leading keys in this block and leading coefficient 1/2.
It is stored without reductions. Every such pivot has at least binom(d,2)
nonzero entries. Indeed its terms of y,z degree at most d−2 are all present,
since p>d and f agrees there with 1−(1+y+z)^d/2.

For a second-block row with multiplier X^a Y^b Z^c, a+b+c=k, clearing
these first columns subtracts Q f from y^b z^c g in the truncated ring
K[y,z]/(y,z)^(k+1). Here Q records the multiples of the unnormalized f
that were subtracted. Each key is visited at most once because all tail
terms are later. Previously stored second-block pivots lie beyond this
block. Since f has nonzero constant term, the unique answer is

    Q = y^b z^c (g/f) mod (y,z)^(k+1).

A nonzero coefficient of Q is exactly one pivot hit. Normalization
rescales each multiplier by a nonzero constant and preserves support.
To see why the quotient stays dense, set B=(1+y+z)^d−1. Through total
degree d−2 the lower-order perturbations of A,G do not enter, and

    g/f = 2(1+B)/(1−B) = 2 + 4(B + B² + ⋯ + B^(d−2)) mod (y,z)^(d−1).

Over the integers every coefficient in this triangle is positive. For
each d exclude primes dividing any of these finitely many coefficients,
as well as the two discriminants above. Infinitely many primes p>d remain.
No bound uniform over every small prime is asserted.

Thus the row hits exactly binom(a+2,2) dense pivots in the first block.
Summing over the k−a+1 choices of b,c gives binom(k+4,4) hits by convolution.
Summing over k gives binom(d+3,5) hits. Their field cost alone is at least

    2 binom(d,2) binom(d+3,5) = Ω(d⁷).

The upper bound matches regardless of what happens in the second block.
Dividing by the centered cost gives the claimed worst-case order. An
implementation that needs only this Hilbert function under the complete
intersection promise can use the dimension formula directly.

## Verification status and scope

The [five-page paper](../../papers/sparse-pencil-gap/gap.pdf) gives the
leading bounds 1/500 and 71/140 for the ratio divided by d⁴. It also
shows that some prime between d and d³ suffices for all sufficiently
large d. To see why, use u=y+z. Through degree d−2 each positive-degree
coefficient of the geometric sum is at most 2(2d)^m in degree m.
Splitting u^m introduces no new exceptional primes above d. The product
of these univariate coefficients and the two multiple-root exclusions
has log absolute value O(d² log d), so at most O(d²) primes above d
can be bad. The prime number theorem supplies more candidates than that.
The fixed-mixture construction makes no assumption about where a particular small prime falls.

The [Lean proof map](proof/README.md) covers the discrete sums and a
conditional lower bound. The sparse [producer](producer.rs) and dense
[checker](checker.rs) and [negative control](control.rs) compiled with warnings
denied. Eleven small arithmetic
and record-validation tests passed. See [instructions](REPRODUCE.md) for
the ledger and both negative controls.

**No cohort data yet.** The required checkpoint upload failed. The draft
awaits S3 access, an exhaustive finite audit, visual reports and external
review. The preceding studies' checkpoint exceptions do not apply.

## Stronger field-by-field bound

[Section 9](../../papers/sparse-pencil-gap/uniform.tex) gives a second,
purely analytic construction. Fix any prime p > d. Choose the same
nonzero constant c for the two centered univariate factors, avoiding
their critical values. Vary the mixture F = A + λG over λ ≠ 0,−1. Each
potential first-block hit corresponds to a weak composition of d−2
into six parts. The sum m of its first two coordinates bounds the
number of mixtures in which the hit disappears. Over all compositions
the average m is (d−2)/3. Thus at least one mixture retains at least
two thirds of the hits, sufficient for a uniform quartic lower bound.

The new family permits swapping the two affine factors but has no
nonidentity diagonal symmetry in the centered frame. The common input
may depend on the field. The policies and their charges do not change.
Neither this family nor a search for λ is added to the frozen protocol.
The earlier fixed-mixture witness still gives the better lower constant
when taking the supremum over fields.

## Work versus storage

[Section 10](../../papers/sparse-pencil-gap/storage.tex) derives a quartic
worst-case ratio for sparse entries written plus deletions and a quadratic
one for peak live entries. Each merge must account for every pivot visit
by a write or a cancellation. The peak counts include the current and
output rows simultaneously. They measure logical support, so they cannot
be read as resident bytes.

The replay tool checks these identities against the unchanged ledger format.
These are additional deductions from the frozen rules, recorded before
data collection. The producer, policies and cohorts are unchanged.
