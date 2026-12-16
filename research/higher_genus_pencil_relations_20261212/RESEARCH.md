# Plane quartics and hyperelliptic Jacobians in genera 2–4

Status: research note and finite synthetic controls. [pcc:unverified]

The strongest findings are an exact rank formula for two plane-quartic pencils, an independently computed Hasse–Witt certificate for the archived genus-3 transfer fixture, and an explicit obstruction to extending its one-order lifting argument to genus 4. All concern stages of existing algorithms. A new DLP exponent or full-pipeline breakthrough remains open in every requested row.

The [closed-place follow-up](CLOSED-PLACE-RELATIONS.md) proves a field-independent bound on signed recurrences within one hyperelliptic pencil and gives a conic relation that raises the rank of the complete rational line baseline on a toy plane quartic.

The [pair-of-pencils follow-up](PENCIL-PAIR-BOUND.md) extends the bound to distinct fixed supports in genera 2–4, proves a corresponding quartic conic criterion, and recovers the finite-chart collisions from a bounded-degree singularity calculation.

The [large-degree follow-up](LARGE-DEGREE-PENCIL-ROWS.md) identifies when ordinary Jacobian reduction recovers the hyperelliptic collision rows directly. It also sharpens the quartic bounds to at most one cubic place and zero quartic places for two jointly birational complete conic pencils.

The [composite-pencil follow-up](COMPOSITE-PENCILS.md) classifies the common-quotient exception. It gives two conic pencils with a field-sized supply of shared places and proves that their rows contribute zero rank after Prym projection.

The [rank-saturation follow-up](RELATION-RANK-SATURATION.md) uses exact point counts to certify when a rational line or interpolation matrix spans the full subgroup relation space. It checks early stopping on quartic pencils and the effect of a higher-pole family in genera 2–4.

The [coset-density follow-up](COSET-DESCENT-DENSITY.md) bounds the proportion of classes in each subgroup coset that admit a split representative, and checks the character counts on synthetic quartic and hyperelliptic curves.

The [mixed-degree follow-up](MIXED-DEGREE-REUSE.md) extends the density estimate to all factorization patterns in scope. It gives an independent-trial budget for quadratic large-prime rows even when a fixed small factor base skews the accepted labels.

The [extension factor-curve follow-up](EXTENSION-FACTOR-CURVE.md) computes the exact generic decomposition degree by norm identities. It gives an explicit quadratic-extension quartic family and a six-cubic inversion chart with a synthetic norm witness.

The [quartic inversion replay](QUARTIC-INVERSION-REPLAY.md) exhausts the six-cubic chart on three coordinate fixtures and checks the accepted set by independent enumeration. A projective calculation proves the same generic degree for the quartic and hyperelliptic norm charts.

## Isogeny Labs leads

The exponents below are in the field size q at fixed genus and omit logarithmic factors. The Pollard rho column assumes a prime-order subgroup of size comparable to q^g. The generic index-calculus bounds have curve model and class-group hypotheses.

| Surface | Published index calculus / rho exponent | Evidence and assessment |
|---|---:|---|
| Genus-2 hyperelliptic | 1 / 1 | The Round 3 ledger reports 600 verified recoveries, including 108 A/A and replay controls. At q=4099, the zero-walk Riemann–Roch arm costs 1,239,515 field multiplication equivalents (FPM), versus 1,040,102 for the strongest reported single-target baseline. The lower count of sparse matrix passes has yet to translate into a single-target gain. [Round 3 results](https://github.com/isogeny-labs/crypto/blob/8a0ea74de8f7f44fdb3f1a1f3db4c47d78c0feaf/research/hecdlp_pure_ic_r3_g2_20261209/RESULTS.md) |
| Smooth plane quartic (genus 3) | 1 / 1.5 | The pointed-line sieve reports 2.82–3.55× fewer relation FPM and 1.60–1.71× fewer total benchmark FPM. The benchmark uses planted linear algebra. The older genus ladder and bounded Picard-coordinate solver include genuine Jacobian arithmetic and source checks, which make them appropriate references for a matched replay. [Round 3 results](https://github.com/isogeny-labs/crypto/blob/8a0ea74de8f7f44fdb3f1a1f3db4c47d78c0feaf/research/hecdlp_pure_ic_r3_g3_20261209/RESULTS.md) · [Genus ladder](https://github.com/isogeny-labs/crypto/blob/8a0ea74de8f7f44fdb3f1a1f3db4c47d78c0feaf/research/genus_ladder_20261114/RESULTS.md) · [Bounded solver](https://github.com/isogeny-labs/crypto/blob/8a0ea74de8f7f44fdb3f1a1f3db4c47d78c0feaf/src/cryptanalysis/quartic_diem_solver.rs) |
| Genus-3 hyperelliptic | 4/3 / 1.5 | Transfer to a smooth quartic can use the destination's exponent 1 if the source admits the map, it preserves the subgroup, and complete construction, evaluation and descent fit the bound. Smith's (2,2,2) example is a toy source-verified replay. The archived (3,3,3) cold run took 1780.975 ms versus 0.797 ms for its native comparator on one input. Its order-recovery phase took about 4.234 ms, so replacing that phase alone barely changes the complete result. [Smith](https://arxiv.org/abs/0806.2995) · [Lab cold-cost screen](https://github.com/isogeny-labs/crypto/blob/8a0ea74de8f7f44fdb3f1a1f3db4c47d78c0feaf/reports/Genus%20three%20cost%20barrier%20screen.md) |
| Genus-4 hyperelliptic | 1.5 / 2 | Round 3's sparse linear algebra and split-even sieve show up to about 1.45× improvement over its strongest frozen pure-IC comparator on small fields. On its selected two-rational-node quintic models, node anchoring improves the plane-model arm, while the native sieve and linear-algebra arms are 9.6–12.2× faster at q=509. An older larger-field experiment did not resolve an advantage against lean rho at unit weight for auxiliary work. [Round 3 results](https://github.com/isogeny-labs/crypto/blob/8a0ea74de8f7f44fdb3f1a1f3db4c47d78c0feaf/research/hecdlp_pure_ic_r3_g4_20261209/README.md) · [Lean-rho comparison](https://github.com/isogeny-labs/crypto/blob/8a0ea74de8f7f44fdb3f1a1f3db4c47d78c0feaf/research/genus4_cheap_ic_20261117/RESULTS.md) |

The December campaign's 60 quartic planted-system runs are excluded from its verified DLP total. These are repository-reported measurements. The experiments in this note independently check the formulas below and the archived Hasse–Witt residues. The reviewed implementations concentrate on odd prime fields and selected models. The assessment does not establish uniform coverage for characteristic 2, extension fields or all even-degree models. [Receipt manifest](https://github.com/isogeny-labs/workspace/blob/d316e69eb8ad49edca336fc196bdc6ab731d9a13/docs/notes/hecdlp-pure-ic-round3-g2-g9-20261209/README.md) · [Diem, generic fixed genus](https://arxiv.org/abs/math/0606607) · [Diem, plane curves](https://doi.org/10.5802/jtnb.815)

## Exact rank of the raw relations from two quartic pencils

Take distinct rational anchors P and Q on a smooth plane quartic. Select lines through either anchor that intersect the curve in four distinct rational points. Omit the common line PQ. Remove each line's anchor from its row and retain its residual triple. Each point now occurs in at most one row from each pencil. Join two rows by an edge when they share a point, and mark a row if it has a point private to it. This gives a bipartite graph.

Let m and n be the positive row counts of the two pencils, let c be the number of connected components with no private point, and let s_j be the number of rows on the P side of such a component. The raw incidence matrix has rank m+n−c over any field. The matrix of differences against a reference line in each pencil has rank

    m+n−2−c+δ

where δ is 1 if at least one s_j is nonzero in the coefficient field, and 0 otherwise.

To prove this, a dependency assigns a scalar to each row. A private point sets its row coefficient to zero. A point shared between two rows forces their coefficients to sum to zero. Hence each component without a private point contributes one dependency, with constant opposite coefficients on the two sides. Each such component is cubic on both sides, since all three points in every row are shared, so its sides have equal size. Taking differences within each pencil restricts row coefficients to the subspace with zero sum on each side. On the dependency space the two side-sum conditions are negatives of one another, and their rank is δ. The differences of the triples represent principal divisors because their full line sections differ by the divisor of a ratio of lines. The formula measures formal rank before factor-base projection or large-prime elimination.

The verifier reproduces both ranks by modular elimination on all 45 pairs among the first ten listed rational anchors of one smooth quartic over F₁₀₁, and on a formal closed 3×3 grid that exercises the correction in characteristic 3. For 3 or more pencils a point can give a constraint with 3 or more variables, so this graph proof stops applying. The result gives an exact control for whether a gain in two-pencil line counts gives an increase in formal rank.

## Exact yield of one quartic pencil

In characteristic greater than 3, projection from a rational smooth point P gives a separable degree-three map C→P¹. Let D be the normalization of its discriminant double cover, allowing disconnected components. Write N_C and N_D for the rational point counts. Write b₂ for the number of rational branch values with transposition inertia and b₃⁺ for the number with triple ramification for which D has two rational points. The number S of unramified degree-three fibres having three rational points satisfies

    6S = 2N_C + N_D − 2(q+1) − 3b₂ − 2b₃⁺.

At an unramified value let f be the number of fixed points of its Frobenius permutation on the three sheets, and let χ be the sign of the permutation. For the identity, transposition and 3-cycle, (2f+χ−1)/6 equals respectively 1, 0 and 0. The double cover has 1+χ rational points over the value. At rational simple-branch values the uncorrected summand is 3 because C has two rational points and D one. At rational triple-branch values C has one rational point and the uncorrected summand is the number of rational points of D there. Removing those contributions proves the identity. Subtract one from S if the tangent line at P contributes an unramified split residual fibre, since that section counts P twice.

If the geometric monodromy is S₃, D is geometrically connected. Riemann–Hurwitz gives total ramification degree 10 for the degree-three map, so D has genus at most 4 and 3b₂+2b₃⁺≤30. Hasse–Weil then gives at least (q+1−20√q−30)/6−1 distinct split lines through P. In particular the pencil has a distinct split line for q≥468. If the geometric monodromy is cyclic and the discriminant is a nonsquare constant times a square, every unramified rational fibre has one rational point and there are zero split lines in that pencil. The verifier checks six instances of X⁴+XZ³+Y³Z+aYZ³=0 at P=[0:1:0], including cyclic pencils over F₇ and F₁₁ and a geometric S₃ pencil at q=503 with 92 split lines. This calculation certifies density and exceptional anchors. It supplies no sparse solve or target descent.

## Source Weil polynomial over F₁₂₇

The archived synthetic genus-3 source has ascending coefficients (31,89,73,48,91,41,123,1). The verifier expands f⁶³ over F₁₂₇ and computes the Hasse–Witt matrix with entries [x^(127i−j)]f⁶³ for 1≤i,j≤3. The result is

    [[35, 96, 124], [83, 90, 111], [52, 11, 1]]

The determinant of I−TW is 1+T+84T²+46T³ modulo 127. Base-field point counting independently yields N₁=129, hence a₁=1. Using the archived group's certificate that the prime 1,028,893 divides #J, the exact coefficient and root bounds give only (a₁,a₂,a₃)=(1,−43,−1224), hence #J=2,057,786. The verifier checks the prime and computes the residues and lift directly. The divisibility premise comes from the archived subgroup check. [Public fixture](https://github.com/isogeny-labs/crypto/blob/8a0ea74de8f7f44fdb3f1a1f3db4c47d78c0feaf/research/hec_coldbuild13_20261115/PUBLIC.txt) · [Archive subgroup check](https://github.com/isogeny-labs/crypto/blob/8a0ea74de8f7f44fdb3f1a1f3db4c47d78c0feaf/research/hec_coldbuild13_20261115/builder.rs) · [Prior lift criterion](https://github.com/isogeny-labs/crypto/blob/8a0ea74de8f7f44fdb3f1a1f3db4c47d78c0feaf/research_notes/Genus%20three%20cost%20barrier%20screen/weil.md)

## Genus-4 one-order ambiguity and a two-order criterion

For every prime p≥7 the following two distinct integral reciprocal p-Weil polynomials of degree 8 share all residues modulo p and the same L(1)=p⁴+2. They also share the first two coefficients, so base and quadratic-extension curve point counts would coincide if both were realized by curves.

    L₀(T) = 1 + T⁴ + p⁴T⁸
    L₁(T) = L₀(T) + pT³ − p(p+1)T⁴ + p²T⁵

Their real polynomials, defined by L(T)=T⁴R(T⁻¹+pT), are

    R₀(x) = x⁴ − 4px² + 2p² + 1
    R₁(x) = x⁴ − 4px² + px + p² − p + 1.

Each has signs +,−,+,−,+ at −2√p, −√p, 0, √p and 2√p. Each consequently has four roots in the Weil interval. The polynomial pair is an example in the ambient Weil search space. The verifier checks five primes and does not establish simultaneous hyperelliptic realization. The values at −1 differ by 2p(p+1).

More generally, for every prime p>140 and g=2,3,4, the residue polynomial L mod p together with exact L(1) and L(−1) uniquely determines an integral reciprocal p-Weil polynomial of degree 2g. Write aᵢ for the first g nonconstant coefficients, and dᵢ for their differences between two putative lifts. All dᵢ are multiples of p, and |dᵢ|≤2·binom(2g,i)p^(i/2). Equality at ±1 equates odd and even contributions.

- At g=2 these equations give (1+p)d₁=0 and d₂=0.
- At g=3 they give (1+p²)d₁+d₃=0 and (1+p)d₂=0. A nonzero d₁ would force |d₃|≥p(1+p²)>40p^(3/2).
- At g=4 they give (1+p³)d₁+(1+p)d₃=0 and (1+p²)d₂+d₄=0. A nonzero d₁ would force |d₃|≥p(p²−p+1)>112p^(3/2). A nonzero d₂ would force |d₄|≥p(1+p²)>140p².

For a Jacobian L(−1) is the order of its quadratic twist by inversion. For a hyperelliptic model in odd characteristic this is supplied by the corresponding curve twist. The uniqueness criterion assumes that both orders are already certified. It does not supply their computation or a cost bound, and the literature search was bounded. The companion verifier uses exact arithmetic under Python with SymPy 1.14.

### A small twist congruence suffices at genus 4

For p≥2¹⁴, exact L(1) and L mod p determine a₁ and a₂. The width of the a₁ interval is 16√p<p. If d₂ were nonzero, equality at 1 would require

    p(1+p²) ≤ |(1+p)d₃ + d₄|
             ≤ 112p^(3/2)(1+p) + 140p²,

which is impossible in the stated range. After dividing by p² and setting s=√p, the difference between the two bounds is s(s−112)−140−112/s+1/s²>0 for s≥128. Thus d₄=−(p+1)d₃ and d₃=pk with |k|<140. The only remaining twist-order difference is −2p(p+1)k. Consequently a certified value of L(−1) modulo any M satisfying M/gcd(M,2p(p+1))≥140 suffices for uniqueness. The criterion still requires an exact source order and a certified twist congruence, and no cost improvement has been measured.
