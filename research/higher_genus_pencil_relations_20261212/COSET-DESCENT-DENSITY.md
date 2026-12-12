# Split representatives in a target subgroup coset

Status: research note and finite synthetic controls. [pcc:unverified]

For an odd-model hyperelliptic curve of genus g=2,3,4, or a smooth plane quartic in characteristic greater than three, let A=J(F_q) and let H≤A have index h. The proportion of any coset of H that has a split degree-g representative of the type specified below is

    1/g! + O_g(q^(-1/2) + h q^(-g/2)).

The error is uniform over cosets. In particular a uniform trial confined to the target subgroup has asymptotically constant probability of admitting full rational factor-base descent if h=o(q^(g/2)). The argument concerns the final decomposition into all rational places, with the corresponding factor-base labels already available.

## The class-character bound

Fix O∈C(F_q). For a nontrivial complex character χ of A the bound is

    |Σ_{P∈C(F_q)} χ([P−O])| ≤ (2g−2)√q.

One proof uses the finite étale cover obtained by pulling back the Jacobian Lang isogeny along the Abel–Jacobi map. Its deck action is by A. At a closed point P of degree d the Frobenius translation is [P−dO], up to the convention of replacing all characters by their inverses. The Euler product of the zeta function of the cover factors into the unramified class-character L-functions. This follows pointwise by diagonalizing translation in the regular representation of A.

For nontrivial χ the coefficient of T^n in L(χ,T) is the sum over all effective divisors D of degree n of χ([D−nO]). For n≥2g−1, Riemann–Roch gives the same number of effective representatives in every degree-n class, so the coefficient vanishes. The factor is a polynomial of degree at most 2g−2. Its roots have absolute value q^(−1/2) by Weil's theorem applied to the smooth projective cover. To see that no spurious cancellation at T=1 or T=1/q is used, these points are poles of the cover's zeta function, while the trivial character factor, the zeta function of C, has a simple pole at each. Away from those poles the nontrivial factors can only contribute zeros of the cover's zeta function. For a disconnected cover the same root statement follows componentwise after allowing the Frobenius permutation of geometric components. The coefficient of T then gives the bound.

As a separate consequence, if #C(F_q)>(2g−2)√q, the Abel images of the rational points generate A. Otherwise a nontrivial character of the quotient by their span has value one on every rational point, violating the bound. The Hasse–Weil lower bound suffices whenever q+1>(4g−2)√q, for example q>(4g−2)². This gives a nonvanishing criterion for the earlier modular rank test even when its point-count-versus-cofactor comparison is weak. [Rank certificate](RELATION-RANK-SATURATION.md)

## Hyperelliptic split reduced representatives

Use the odd squarefree model with Weierstrass base point O at infinity. Let M be the number of nonbranch split rational abscissae. From each of g distinct such abscissae choose one rational point. These effective divisors are reduced, so after subtracting gO they give distinct classes. Their number is 2^g binom(M,g). At fixed genus, M=q/2+O_g(√q), including the correction for branch values, so that number divided by |A| is 1/g!+O_g(q^(−1/2)).

For each abscissa a, write w_a=χ([P_a−O])+χ([ι(P_a)−O]). As the two Abel classes are opposites, the sum of χ over these split classes is the elementary symmetric polynomial e_g(w). The first power sum of the w_a is the rational-point character sum with the bounded set of branch points removed, so it is O_g(√q) for nontrivial χ. The power sum of order j≥2 is O_g(q), also O_g(q^(j/2)), since |w_a|≤2. Newton's identities then give e_g(w)=O_g(q^(g/2)). This avoids paying a global collision-error term for repeated abscissae in every subgroup coset.

## Quartic split nonspecial triples

Take distinct noncollinear triples of rational points on a smooth plane quartic. A degree-three divisor has at least two sections precisely when K−D has an effective degree-one representative. Since K is cut out by a line, this is precisely collinearity for such triples. Every selected noncollinear triple thus gives a distinct class after subtracting 3O.

The total is binom(#C(k),3)−O(q²). For a direct bound, every rational pair is on one line with at most two further rational points, so there are at most 2 binom(#C(k),2)/3 collinear triples. For nontrivial χ, the weighted sum over all distinct triples is e₃ of the individual rational-point weights, hence O(q^(3/2)) by the same Newton identities.

To subtract collinear triples with the same error, group them by the rational point R complementary in the line section. Then χ([D−3O])=χ([K−4O])χ([R−O])⁻¹. Write m_R for the count of lines giving three distinct points after subtracting R. Projection from R gives a separable degree-three map because the characteristic exceeds three. If its geometric monodromy is S₃, the earlier discriminant-cover calculation gives m_R=(q+1)/6+O(√q), with an absolute constant. Here a tangent at R is counted whenever its residual fibre still has three distinct points. The sum over all such anchors contributes O(q^(3/2)) by the character bound and the uniform error.

There are at most four exceptional cyclic anchors. Indeed, an inner projection with geometric monodromy C₃ has five geometric totally ramified fibres by tame Riemann–Hurwitz. Each comes from a flex tangent whose complementary point is the anchor, and each flex tangent determines at most one anchor. The quartic has at most 24 flex points by Bézout with its degree-six Hessian. The Gauss map is separable since its degree times the degree of the dual curve is 12 and the characteristic exceeds three, so the Hessian does not contain the curve. The exceptional anchors contribute only O(q) to the weighted error. This proves the O(q^(3/2)) bound after discarding collinear triples. [Discriminant-cover calculation](RESEARCH.md#exact-yield-of-one-quartic-pencil)

## Passing to a coset and consequences for descent

Apply character orthogonality on A/H to the selected split-class set S. The trivial character contributes |S|/h. Each of the remaining h−1 characters has the bound just proved, and the Fourier sum is divided by h. Thus each coset contains |S|/h+O_g(q^(g/2)) such classes. Dividing by |A|/h proves the density estimate.

If P generates the target subgroup H, then Q+[a]P with a uniform in the subgroup order is uniform in the corresponding coset. The bound gives g!+o(1) expected decomposition attempts in the stated asymptotic regime, provided the group representation exposes the reduced or nonspecial representative. It does not price construction of the full rational factor base or its linear algebra. The class count alone cannot give that same descent rate over a chosen small factor base: a set of M rational places contains at most binom(M,g) distinct-point representatives, or 2^g binom(M,g) when M counts both-sign hyperelliptic labels. This bounds the success probability of a uniform subgroup trial by the corresponding count divided by |H|.

## Exact finite checks and scope

The verifier uses a quadratic class character on each synthetic curve. For y²=x^(2g+1)+x it uses the function x, with divisor twice the rational branch-point difference. For Y⁴=X(X−Z)(X−2Z)(X−3Z) it uses X/(X−Z), whose divisor is four times the branch-point difference. Quadratic evaluation with the local unit at zeros and poles gives the characters on rational points. They are nontrivial by Tate duality: the underlying rational two-torsion class is nonzero, since its vanishing would give a degree-one function on the hyperelliptic curve or a degree-two function on the plane quartic. Character values are normalized at the chosen rational point at infinity.

The verifier enumerates selected split representatives on 21 hyperelliptic model rows and eight quartic model rows, assigns each to its character coset, and checks the same counts by Newton identities. In the quartic case it independently groups every collinear triple by its complementary point and checks the character identity on each line. Over F₆₁, for example, the two quartic cosets contain 6,480 and 6,592 nonspecial split triples, with 172 collinear triples excluded. The finite error can be large at tiny q: on the genus-three hyperelliptic F₃₇ example the respective counts are 1,760 and zero.

The standard ingredients are class-character L-functions, Fourier orthogonality and divisor reduction. Literature priority for the stated uniform coset estimate remains open. The lab's genus-four offset-coset screen concerns a subgroup of index on the order of q³, outside the range that forces positive density here. The generalized-Jacobian section study concerns a different sampling law. [Offset-coset screen](https://github.com/isogeny-labs/crypto/blob/8140da2ea7eca31e6b101031a41234f9e4ae10ea/research/chained_jacobian_transfers_20261110/toy_dlp_ct204/CT216_GENUS4_COSET_SCREEN.md) · [Section density study](https://github.com/isogeny-labs/cryptanalysis/blob/e5fda5d096d5c36504af1799ef3f43df3035bec7/research/gj_section_smoothness_20261209/DENSITY.md) · [Primary Tate evaluation reference](https://doi.org/10.5802/jtnb.764)

Run python -B verify_coset_density.py in this directory for the exact finite checks.
