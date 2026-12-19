# The genus-two theta square

[GroupSquare.lean](GroupSquare.lean) proves `ThetaSquare.Quintic.group_square`
for the theta line on the abelian surface constructed here. For every
pair of K-points x,y of this group scheme it gives an isomorphism

    tₓ*L ⊗ tᵧ*L ≅ tₓ₊ᵧ*L ⊗ L.

[AllLines.lean](AllLines.lean) proves
`ThetaSquare.Quintic.square_for_every_line` for **every invertible
module on this Jacobian**, using the same group translations and any two
tensor objects with the required universal properties. This stronger
version needs neither a choice of divisor representative nor a symmetry
hypothesis on L. The proof uses the theta square to identify a subgroup
of the Picard group.

[JacobianSquare.lean](JacobianSquare.lean) proves
`ThetaSquare.Quintic.jacobian_square` for **every pointed Jacobian of
this curve**. [JacobianProperty.lean](JacobianProperty.lean) proves
the universal mapping property for the constructed abelian variety.
The square on another presentation takes this property as the
definition of a pointed Jacobian and identifies the line explicitly
with the class of a translate of the reduced Abel divisor.

The input is a field K with `Field`, `IsAlgClosed` and `CharZero`
instances and a `Model K` with polynomial f of degree five whose
derivative is nonzero at every root. The curve is the smooth projective
completion of Y²=f(X) with marked point W at infinity.
`surfaceSmoothProjective` and `smoothProjective` prove the geometric
properties of the two schemes from these inputs. `rationalPoint` identifies
the surface K-points with the degree-zero classes on the curve.
[AbelianSurface.lean](AbelianSurface.lean) constructs the commutative
group object `jacGroup` over K. Its `pointGroup` is an additive equivalence
from the degree-zero classes to the K-points. `byPoint_eq` compares
translation via the group law with the explicit automorphisms.
`square_on_group` takes an arbitrary rank-one module L and its class
identification with any translate of theta. `group_symmetric` proves
inversion symmetry for the chosen theta line. `group_two_fixed` gives
invariance of its tensor square for x+x = 0.

**The proposed corollary for the original line is false.**
[ThetaStabilizer.lean](ThetaStabilizer.lean) proves `line_stabilizer`
for the actual group scheme. A translate of the theta line is fixed
by x precisely when x is zero. The theorem `two_moves_theta` constructs
a nonzero two-torsion counterexample using a root of f and proves both
failure for the original line and invariance for the tensor square.

Here L is `thetaLine c 0`, constructed from the reduced Abel divisor
using W. `theta_inversion` proves its symmetry separately. The square
does not use symmetry. [SchemeSquare.lean](SchemeSquare.lean) gives
the corresponding formulas in divisor-class coordinates. `schemeSquare` constructs the isomorphism for
explicit tensor objects. `scheme_square` works for any tensor objects
with the universal property. `square_for_divisor` takes an arbitrary module
L, a Cartier datum D, an isomorphism class identification L ≅ O(D)
and an equality of the class of D with any specified translate of theta.
`thetaDouble_fixed` proves the corrected two-torsion statement for L⊗L.
The representation of the full Picard functor and the passage from an
arbitrary smooth genus-two curve to the model remain open.

`ThetaSquare.Quintic.cartier_square` in [CartierSquare.lean](CartierSquare.lean)
proves the square for all pairs of points in the **Cartier class group
of the classical point atlas**. Its inputs are an algebraically closed
field K of characteristic zero, a polynomial of degree five and the
nonvanishing of its derivative at every root, packaged in `Model K`.
The surface points are degree-zero classes of the completed curve.
Theta is the reduced Abel image with W as base point. Its symmetry
is proved by `theta_symmetric` in [TranslatedTheta.lean](TranslatedTheta.lean).
The proof of the square does not require symmetry.

`square_in_class` takes an additional class L and the equality identifying
it with a specified translate of this divisor. It gives
tₓ*L + tᵧ*L = tₓ₊ᵧ*L + L. Thus `tensor_two_fixed` gives tₓ*(L+L) = L+L
for x+x = 0. These theorems and the scheme result use no
`Geometry` parameter.

`ThetaSquare.square` in [ThetaSquare.lean](ThetaSquare.lean) proves the
square from the surface data in `Geometry`. [GeometricData.lean](GeometricData.lean)
constructs `ThetaSquare.Quintic.geometricData` and applies the interface
in `realized_square`. The subgroup used there consists of the degree-zero
members of the span of theta translates. [PicardComponent](PicardComponent.lean)
identifies this subgroup with the identity component in the family
topology defined below, and with all translation-invariant lines.
`stabilizer` gives invariance exactly at zero. A finite branch point
refutes invariance of the original bundle under every two-torsion point
(`failsOnBase`). The tensor square is invariant (`twoTorsion`).
The square itself needs no symmetry.

On the completed curve, `ThetaSquare.Quintic.tensorSquare` in
[LineLaw.lean](LineLaw.lean) proves the square for the degree-two
incidence line bundles with no surface assumptions. The proof works
for any choices of tensor objects in the category of modules on the
scheme. [RestrictionLaw.lean](RestrictionLaw.lean) proves
`restrict_line`, an isomorphism between these lines and the actual
pullbacks from J at every parameter. In class coordinates the
restriction of the translated theta line is (−x,2).

## Curve results independent of the surface

Fix an algebraically closed field K of characteristic zero and a quintic
f over K with nonzero derivative at every root. The curve point model
is y² = f(x) with one additional point W. The group used throughout is
the additive ideal class group of R = K[X,Y]/(Y² − f). The Abel map
sends W to zero and a finite point to the negative of its ideal class.

| Lean file | Verified result |
| --- | --- |
| [Vertical](Vertical.lean) | `Quintic.verticalIdeal` proves the product with the conjugate ideal is (X−x), including at a branch. `finite_ne` proves no finite point has zero class. |
| [Pairs](Pairs.lean) | `Quintic.uniquePair` proves uniqueness off the canonical class. The generator of a principal product of four point ideals has norm degree at most four. Odd quintic degree forces its Y coefficient to vanish. Cancellation then forces a conjugate partner. |
| [Representatives](Representatives.lean) | `Quintic.covers` gives a pair for every invertible fractional ideal class. The proof removes polynomial content, derives the form (a,Y+v), and lowers the degree using the complementary factor of v²−f. Smoothness handles factors sharing a root. |
| [Sections](Sections.lean) | `Quintic.mem_sections` identifies the coefficient space with the filtered ideal. `Quintic.riemannRoch` proves the complementary dimension identity for every integer degree and reduced pair. |
| [Tangents](Tangents.lean) | `Quintic.part_iff` computes the principal-parts test in both directions. Two distinct points support a nonconstant function in the specified simple-pole space exactly when conjugate. |

All names in this table are under `ThetaSquare`. In particular,
`ThetaSquare.classRiemannRoch`, `embedding`, `properCut` and `tangent`
take no `Geometry` argument. Class coverage and uniqueness use no
Riemann–Roch assumption.

For a reduced pair with finite part E of degree m, the section space
models (d+m)W−E. It consists of A+BY in the product ideal subject to
2 deg A ≤ d+m and 5+2 deg B ≤ d+m, with zero always allowed.
The ideal basis gives dimension b(d−m)+b(d+m−5), where
b(t) = max(0, ⌊t/2⌋+1). Subtracting the dimension for the conjugate
pair in degree 2−d gives d−1. The K-linear comparison below transports the
dimension statements to all line bundles on the scheme.

## Completed curve and incidence lines

The following declarations are in `ThetaSquare.Quintic`. The ambient
assumptions above suffice for all of them. Some calculations, including
the quadrics and the construction of local frames, work over any field
with the stated quintic model.

| File | Result |
| --- | --- |
| [ProjectiveCurve](ProjectiveCurve.lean) | `projectivePoints` classifies nonzero solutions of four homogeneous quadrics up to scale as [1,x,x²,x³,y] or [0,0,0,1,0]. |
| [Infinity](Infinity.lean) | `extendsAtW` identifies the polynomial bounds with a valuation-subring condition in the function field. The parameter X²/Y has order one. |
| [Sheaf](Sheaf.lean) | `divisorSheaf` glues locally admissible rational functions on the affine spectrum with W added. `chartComparison` identifies its global sections with the filtered polynomial space. |
| [Degree](Degree.lean) | `class_iff` and `completePic` identify the quotient of invertible fractional ideals with integral twists at W by rational changes with Cl(R) × ℤ. The second coordinate is the allowed pole minus the finite ideal degree. |
| [Frames](Frames.lean) and [Comparison](Comparison.lean) | `trivialize` constructs local generators on an open cover. `transport` gives section equivalences on those opens. `sheafIso` constructs a natural isomorphism on underlying presheaves from a rational change. |
| [Rigidity](Rigidity.lean) | `line_iff` proves that scalar-compatible equivalences commuting with restriction exist exactly when both class coordinates agree. The proof recovers the multiplier by evaluating at the generic point. |
| [Incidence](Incidence.lean) and [Support](Support.lean) | `incidence` proves the support and repeated-pair test. `regularOne` and `translated_support` compute the zeros of the constant section on the constructed line at curve points. |

For x nonzero take a pair p,q with Abel sum −x. The line uses the
inverse product of the two point ideals with the missing degree at W.
Its class is (−x,2). At x = 0 choose the line of 2W. For x nonzero,
the section 1 vanishes at r precisely when Abel(r)+x lies on the Abel
image. The inverse section fails the dual local membership test exactly
at p and q. A repeated pair forces the incident partner to be the
conjugate, giving the principal part on the curve.

Addition of line data multiplies fractional ideals and adds twists.
`axis_isomorphism` gives an equivalence for the two sums at z+x,z+y
and z+x+y,z for all z,x,y. `axis_stabilizer` gives trivial stabilizer.
[LineLaw](LineLaw.lean)
lifts the underlying calculation to tensor products over the scheme.
[CurveFamily](CurveFamily.lean) constructs a line on the product with J.
Its fibers realize every degree-zero class on the curve exactly once.

## Comparison on every open of the completed curve

[Coordinates.comparison](Coordinates.lean) takes a sheaf of types on
the completed point space, a trivialization on a neighborhood of each
point, and compatibility with restriction and scalar multiplication.
It constructs a natural isomorphism of the underlying presheaf with a
divisor sheaf. No divisor, transition functions or existing embedding
of the given sheaf into rational functions is required as input.

1. [Coordinates](Coordinates.lean) changes coordinates on the unit
   section to obtain the transition functions. Scalar compatibility
   implies the cocycle identity on triple overlaps.
2. [Glue](Glue.lean) evaluates transitions at the generic point shared
   by all nonempty opens. This gives rational generators of the local
   lattices. `Atlas.comparison` identifies matching tuples with sections
   in both directions, including on the empty open.
3. [Descent](Descent.lean) clears a denominator on a basic open.
   Quasi-compactness of the affine spectrum gives a uniform exponent.
   `local_recovery` recovers every finite lattice from one fractional
   ideal and `invertible` proves its inverse is the ideal of dual sections.
4. [LocalLines](LocalLines.lean) recovers the twist at W from the
   valuation of a generator. `allLines` gives a bijection between
   completed ideal data and locally principal rational lattices.
   This uniqueness concerns embedded lattices. Passing to isomorphism
   classes also identifies rational changes.
5. [Presentation](Presentation.lean) applies Mathlib's unique gluing
   theorem to the original sheaf. `Presentation.iso` commutes with
   restriction to every smaller open.

## Scheme construction

[CurveScheme.lean](CurveScheme.lean) defines `ThetaSquare.Quintic.scheme`
as a Mathlib `AlgebraicGeometry.Scheme`. Its carrier is the affine
spectrum with W added. The structure sheaf on an open consists of the
rational functions regular everywhere on that open, using the zero
ring on the empty open. `scheme_structure` identifies its underlying
presheaf of types with the zero divisor sheaf above.

- [AffineFunctions](AffineFunctions.lean) proves a natural **ring**
  equivalence on every affine open by embedding all localizations
  into one field. [Ringed](Ringed.lean) compares ringed spaces using
  these local rings and obtains the locality of stalks from the cover.
  [CurveSpace](CurveSpace.lean) identifies the first chart with Spec R.
- [Reciprocal](Reciprocal.lean) takes the second ring to be the
  intersection of R[1/X] and the valuation ring at W. In
  [Generators](Generators.lean) each element has the form a(U)+b(U)V,
  with U=1/X, V=Y/X³ and V²=U⁶f(1/U).
- [Boundary](Boundary.lean) proves that the fiber U=0 has one prime.
  Its local ring equals the valuation ring. For a nonzero denominator
  b, the function b²Uⁿ is a unit there when n is the degree of its norm.
- [Centers](Centers.lean) identifies primes from local subrings.
  [Overlap](Overlap.lean) compares both localizations on the overlap.
  `Quintic.cover` proves the two spectra cover the curve by open
  embeddings. The construction uses a field and the quintic model.
  It needs no chosen branch point or surface data.

## Smooth projective model over K

[OverBase.lean](OverBase.lean) proves `Quintic.smoothProjective`. For an
algebraically closed field K of characteristic zero and a quintic with
only simple roots, `baseMap c` is smooth and proper. There is a closed
immersion of this same scheme into Proj K[Z₀,…,Z₄] over Spec K.

1. [PlaneSmooth](PlaneSmooth.lean) lifts solutions of y² = f(x) through
   every square-zero ideal using a Bézout identity for f and f′.
   [Reflected](Reflected.lean) proves the reciprocal polynomial has
   simple roots, including zero. [SecondPlane](SecondPlane.lean) gives
   the ring isomorphism at infinity. [CurveSmooth](CurveSmooth.lean)
   checks the base maps and glues the smoothness proofs.
2. [ProjectiveMap](ProjectiveMap.lean) glues [1,X,X²,X³,Y] and
   [U³,U²,U,1,V]. [DegreeZero](DegreeZero.lean) and
   [ProjMap](ProjMap.lean) compare homogeneous fractions under common
   scaling. The comparison is an equality of morphisms on the overlap.
3. [ImageCharts](ImageCharts.lean) proves closed immersion over Z₀ ≠ 0
   and Z₃ ≠ 0 by surjectivity of the two ring maps and identification
   of the inverse images. [ConeCover](ConeCover.lean) covers the locus
   Z₀ = Z₃ = 0 by opens where a quadric vanishing on the curve is
   nonzero. [ClosedModel](ClosedModel.lean) concludes by locality on
   the target. [ProjectiveBase](ProjectiveBase.lean) identifies the
   degree-zero ring with K and supplies properness.

## Line bundles on the scheme

Let K and the quintic model be as above. The category is Mathlib’s
`(scheme c).Modules`. A module has [rank one](ModuleFrame.lean) when
each point has an open neighborhood on which its restriction along the
open immersion is isomorphic to the structure module.

- [LineModules](LineModules.lean) builds the sheaf of modules for a
  fractional ideal with an integer twist at W. [LineRank](LineRank.lean)
  trivializes it by a generator on every sufficiently small open.
  [RecoverFrames](RecoverFrames.lean) derives compatible linear
  coordinates from any such restriction isomorphism by adjunction.
- [FrameComparison](FrameComparison.lean) proves `all_modules` by
  applying the coordinate gluing theorem and checking additivity and
  linearity. [ModuleClass](ModuleClass.lean) proves `module_iff` in
  both directions. Two divisor modules are isomorphic exactly when a
  single rational change works on the affine chart and at W.
  These results work over any field with the stated quintic model.
- In characteristic zero over an algebraically closed field,
  [ModulePic](ModulePic.lean) gives a bijection `lineClasses` from the
  isomorphism classes of **all** rank-one modules to Pic(R) × ℤ.
  The two components are the affine ideal class and the degree.
- [TensorUniversal](TensorUniversal.lean) defines a tensor object by
  unique factorization of natural bilinear maps into every module sheaf.
  [TensorGluing](TensorGluing.lean) glues the local factors.
  [LineTensor](LineTensor.lean) proves the universal property for
  multiplication of divisor sections. [TensorIso](TensorIso.lean)
  transports between choices. [LineLaw](LineLaw.lean) proves
  `class_tensor` and `tensorSquare` on the completed curve.
- [Ground](Ground.lean) restricts scalars on global sections to K.
  [Filtered](Filtered.lean) proves `filteredEquiv` is K-linear.
  [RiemannRoch](RiemannRoch.lean) proves `finiteSections` and
  `globalRiemannRoch`. If M and N are line bundles whose two invariants
  sum to (0,2), then h⁰(M) − h⁰(N) = deg(M) − 1.

## Relative differentials and the canonical class

For the smooth quintic model over the algebraically closed field K of
characteristic zero, [CanonicalRiemannRoch](CanonicalRiemannRoch.lean)
proves `relative_forms` over the scalar map of the structure morphism.
The representing module is O(2W). The proof uses Kähler differentials
defined by the universal property on the actual scheme.

- [RelativeForms](RelativeForms.lean) defines a relative derivation on
  all opens and the unique factorization property for maps into every
  sheaf of modules. [GlueOn](GlueOn.lean) glues the local linear maps.
  [UniqueForms](UniqueForms.lean) gives uniqueness up to a unique
  isomorphism preserving the derivation.
- [PlaneForms](PlaneForms.lean) uses the identity
  2Y dY = f′(X) dX and a Bézout relation for 2Y and f′(X).
  [FieldDifferential](FieldDifferential.lean) extends the coefficient
  derivation to the field of fractions using dual numbers.
  [BackDifferential](BackDifferential.lean) proves the transition
  on the reciprocal plane. With U=1/X and V=Y/X³, the generator
  dU/(2V) is −X times dX/(2Y). [BackForms](BackForms.lean) checks
  the order at W and the finite overlap.
- [RegularForms](RegularForms.lean) constructs the global derivation.
  [ChartSections](ChartSections.lean) and
  [FractionGenerators](FractionGenerators.lean) compare arbitrary
  sections via unit denominators. [UniversalForms](UniversalForms.lean)
  proves `canonical_universal`.
- [CanonicalClass](CanonicalClass.lean) proves `canonical_class` = (0,2),
  `canonical_genus` = 2 for every representative, and
  `canonical_restriction` identifying the pullback of the origin theta
  line by the Abel embedding with the canonical sheaf.
  `complementary_line` gives a complement N for each rank-one M,
  unique up to isomorphism. `sheaf_riemann_roch` proves the dimension
  difference for every such pair using M ⊗ N ≅ Ω¹ over K.

## Quadratic atlas on the point group

For the same algebraically closed field of characteristic zero and
smooth quintic model, let Θ₀ be the image of the Abel map. The following
results are independent of the `Geometry` structure. They describe the
classical algebraic charts on the point group Pic(R). They give the
affine opens of the surface scheme constructed below.

- [ChartClasses](ChartClasses.lean) proves `quadraticChart`, a bijection
  between the complement of Θ₀ and pairs (a,v) with a monic of degree
  two, deg v ≤ 1 and a dividing f−v². We use the sign convention (a,Y+v).
  [AffineDatum](AffineDatum.lean) proves `affine_equations`. Adjoining
  w = (f−v²)/a gives seven affine coordinates cut out by the coefficient
  equations of aw+v²=f. The leading coefficient of w is that of f.
- [TranslatePoint](TranslatePoint.lean) proves `translate_point` in
  both directions. For P = (t,y), write ℓ=v+ka. The slope k is
  (−y−v(t))/a(t) or w(t)/(v(t)−y). [Slope](Slope.lean) checks that
  these domains together cover exactly the points staying in the chart.
  The translated quadratic is determined by f−ℓ² = lc(f) a(X−t)a′.
  [InverseMove](InverseMove.lean) reverses this operation.
  [Crossing](Crossing.lean) gives the two-step test for shifts by P,Q
  with distinct abscissas. When both one-step shifts stay outside Θ₀,
  the sum lands on Θ₀ exactly when the two slopes agree.
- [LocalQuotient](LocalQuotient.lean) uses the subalgebra generated by
  the affine coordinates. A function is regular at a point if multiplication
  by some polynomial nonzero there gives a polynomial. [StepRegular](StepRegular.lean)
  checks the change of coordinates with both inputs varying.
  [Transitions](Transitions.lean) proves `InChart.shift` on every overlap
  by inserting a curve point and its conjugate to avoid exceptional sums.
- [DoubleCover](DoubleCover.lean) descends regularity at distinct roots
  by comparing both coefficients on the two lifts. [Joint](Joint.lean)
  proves `RegularJ.add` and `RegularJ.neg` for families parametrized by
  any affine coordinate algebra. Translating the second family to a
  distinct-root chart at the chosen point permits this proof everywhere.
- [JacobianPoints](JacobianPoints.lean) defines `jacTopology`, proves
  all charts are open embeddings and proves Θ₀ is closed.
  [GroupTopology](GroupTopology.lean) proves `closed_points` and
  `jac_irreducible`. [SurfaceDimension](SurfaceDimension.lean) proves
  `surface_dimension`, the Krull dimension equality with two. For the
  upper bound choose a chart with nonzero discriminant at a point of the
  smallest irreducible closed set in a chain. [ProjectionIntegral](ProjectionIntegral.lean)
  shows that clearing a power of the discriminant makes each polynomial
  coordinate integral over the two coefficients of a. [ProjectedChains](ProjectedChains.lean)
  keeps the inclusions strict in that two-generator ring. The closure of
  the finite Abel image gives the intermediate term of a chain of length two.

- [ReciprocalSlope](ReciprocalSlope.lean) and [AtInfinity](AtInfinity.lean)
  replace a slope k by tk and k² − lc(f)X where t = 1/X. The resulting
  expressions extend to W. [AbelMap](AbelMap.lean) proves `abel_regular`
  and `pair_regular` using both affine charts, including W.
  [ThetaClosure](ThetaClosure.lean) proves that Θ₀ is the closure of
  the finite Abel image and every translate is irreducible.

## Reduced theta ideal on the point atlas

The base is the same algebraically closed field of characteristic zero.
For each b the support is Θᵦ = {z | z + b ∈ Θ₀}. These equations give
the reduced divisor via the ideal of regular functions vanishing there.

- [LocalParameters](LocalParameters.lean) and [ChartIdeal](ChartIdeal.lean)
  obtain a pair of local parameters from evaluations at two points with
  distinct abscissas. At a branch the derivative condition supplies a
  nonzero coefficient. [PlaneIdeal](PlaneIdeal.lean) uses Nakayama and
  the prime ideal of the curve to prove generation on a principal open.
- At the chart point P+Q with Q ordinary, `single_cut` uses a(x_Q)
  for the translate through P. At zero, take P and Q ordinary with
  distinct abscissas and shift the chart by P+Q. The equation there is
  (y_Q−v(x_Q))a(x_P) − (y_P−v(x_P))a(x_Q).
  [OriginTheta](OriginTheta.lean) proves `double_cut` and
  `theta_principal` including the origin.
- [LocalEquation](LocalEquation.lean) proves division of every locally
  vanishing regular function after clearing its denominators.
  [ThetaOverlap](ThetaOverlap.lean) gives `equation_exists` on a
  neighborhood of every point of every translate. `Equation.overlap`
  proves that the ratios of any two such generators are regular units.
  Inversion preserves this reduced ideal by `reflect_theta` and
  `LocalEq.pull`.

## Square by a rational function on the surface

1. [SurfaceField](SurfaceField.lean) constructs the field of rational
   functions as germs having a regular representative on a nonempty open.
   [SurfaceStalk](SurfaceStalk.lean) gives their local rings and residue
   maps. [CommonField](CommonField.lean) identifies this same field with
   the field of fractions of every translated affine algebra.
2. [DatumPoints](DatumPoints.lean) identifies every geometric point of
   the chart algebra and applies the Nullstellensatz.
   [Denominators](Denominators.lean) clears a power of a local equation.
   [CancelPole](CancelPole.lean) cancels it using irreducibility and
   the reduced ideal, provided the function is regular at a general point
   of the curve. [Extension](Extension.lean) proves `unit_extend` by
   applying the argument to the function and its inverse through a finite
   union of theta translates.
3. For finite P and Q with distinct abscissas and nonzero ordinates,
   set g = k_Q − k_P for the two slopes in the base chart.
   [SlopeProduct](SlopeProduct.lean) proves that g times the pullback of
   the difference for −P,Q by translation by P equals lc(f)(x_Q−x_P).
   [PoleCoefficient](PoleCoefficient.lean) multiplies g by the local
   equation a(x_P) at a pair T,−P and obtains 2y_P.
   [FourOrders](FourOrders.lean) proves simple poles along Θ_P and Θ_Q
   and simple zeros along Θ₀ and Θ_(P+Q). Here P denotes the class P−W.
   [CartierIdentity](CartierIdentity.lean) proves `four_frame` at every
   point. For local equations A,B,U,V in this order, gAB/(UV) is a unit.
4. [SurfacePic](SurfacePic.lean) defines `PicJ` by coherent local
   equations modulo local units and one global rational factor.
   [PullClasses](PullClasses.lean) constructs the induced pullbacks on
   this whole group. [TranslatedTheta](TranslatedTheta.lean) proves
   independence of local equations, symmetry and the ordinary-point
   identity.
5. [OrdinaryGeneration](OrdinaryGeneration.lean) writes any class as
   a sum of four ordinary classes while avoiding finitely many specified
   abscissas. [CartierSquare](CartierSquare.lean) applies generation
   first with one abscissa excluded, then with no exclusions.
   This proves the identity for all x and y including zero, branch
   points, coincident points and opposite points.

## Integral surface scheme over K

[SurfaceScheme](SurfaceScheme.lean) constructs `jacScheme`, a Mathlib
scheme over the given algebraically closed field of characteristic
zero. [BranchWindows](BranchWindows.lean) proves `finite_type_surface`.
It is integral, has Krull dimension two, and its structure morphism
`jacBase` is quasi-compact and locally of finite type.

- [GenericPoints](GenericPoints.lean) and [GenericMaps](GenericMaps.lean)
  adjoin a point for every irreducible closed subset of the classical
  atlas. The open corresponding to V consists of the subsets meeting V.
  [PrimeLoci](PrimeLoci.lean) and [PrimeCharts](PrimeCharts.lean)
  identify this space on each affine chart with the prime spectrum.
- [SurfaceSpace](SurfaceSpace.lean) assigns to such a subset the
  subring of rational functions regular near some point of it.
  `surface_chart_ring` identifies this with the localization inside
  the common field at every prime. The structure sheaf is the sheaf
  of regular rational functions from [Ringed](Ringed.lean).
- [SurfaceBase](SurfaceBase.lean) constructs the morphisms from these
  spectra to the surface and proves that they are open immersions over K.
  [SurfaceCompact](SurfaceCompact.lean) gives a three-chart cover.
  [SchemeDimension](SchemeDimension.lean) proves that the dimension is
  unchanged on adjoining the generic points.
- [BranchPair](BranchPair.lean) derives two distinct roots from the
  degree and derivative hypotheses. Let P,Q be the classes of the
  corresponding branch points. `four_windows` gives the cover by the
  shifts 0,P,Q,P+Q, each killed by two.

## Projectivity of the surface

[SurfaceProjective](SurfaceProjective.lean) proves `surfaceProjective`
for the same quintic over an algebraically closed field of characteristic
zero. It proves properness over K and constructs a closed immersion
over K into projective 31-space. Representation of the degree-zero
Picard functor remains open.

1. Write x,y for the two distinct branch abscissas, λ for the leading
   coefficient of f and aw+v²=f for the affine chart. Put A=a(x), B=a(y)
   and D=(A w(y)+B w(x)+2v(x)v(y))/(λ(y−x)).
   [BranchProducts](BranchProducts.lean) and
   [BranchCoordinates](BranchCoordinates.lean) prove A·tₚ* A=f′(x)/λ,
   A·tₚ* B=D and B·tᵩ* A=−D in the function field. Differentiating
   the factorization at x gives the first identity.
2. [BranchZeros](BranchZeros.lean) determines all four nonvanishing loci.
   When A and B both vanish, the class is P+Q and D vanishes too.
   [BranchAction](BranchAction.lean) and [BranchRatios](BranchRatios.lean)
   show how translation permutes the four coordinates up to nonzero
   constants. Each row of ratios is polynomial on its entire chart.
3. [BranchSquares](BranchSquares.lean) recovers the square of the slope
   of v by subtracting λ(y−x)D from (A−B)(w(y)−w(x)) and dividing
   by (x−y)². The coefficient equations recover the remaining cubic
   coefficients and v(0)². [BranchFinite](BranchFinite.lean) proves
   finiteness of the chart algebra over the ring of ratios.
4. [SurfaceRows](SurfaceRows.lean) glues the projective maps over K.
   [SurfaceDomains](SurfaceDomains.lean) identifies the inverse images
   of the distinguished opens at all prime ideals.
   [SurfaceProper](SurfaceProper.lean) proves finiteness of the map to
   projective three-space given by (1,A,B,D), hence properness of the
   surface over K.
5. Write Fᵢ for the four coordinates. [SeparateCharts](SeparateCharts.lean)
   proves one positive exponent N clears the poles of all seven affine
   generators on all overlaps. For each i use Fᵢᴺ and its products
   with the seven generators of chart i. [SeparatingSystem](SeparatingSystem.lean)
   recovers those generators as ratios, proving surjectivity on the
   four affine chart rings. Properness makes the image closed. Its open
   complement finishes the proof of closed immersion.

## Translations and sheaves on the surface

- [MoveField](MoveField.lean) and [FieldIsom](FieldIsom.lean) compare
  local subrings and sections on all opens. [MoveScheme](MoveScheme.lean)
  lifts the translations and inversion to scheme automorphisms over K.
  [RationalPoints](RationalPoints.lean) gives the K-point identification.
- [SurfaceSmooth](SurfaceSmooth.lean) proves `surfaceSmoothProjective`.
  The dense smooth locus contains a classical point. The translations
  carry it to every classical point. An open containing all those points
  is the whole scheme.
- [SurfaceSections](SurfaceSections.lean) tests rational sections s by
  regularity of f_z s at each classical z for the local equation f_z.
  [SurfaceModule](SurfaceModule.lean) checks gluing and scalar action.
  [CartierRank](CartierRank.lean) gives a local generator at every
  scheme point. [CartierClass](CartierClass.lean) proves
  `cartier_module_iff` by recovering a single rational multiplier from
  any module isomorphism on the common generic locus.
- [CartierTensor](CartierTensor.lean) identifies multiplication with
  tensor product via all compatible bilinear maps into arbitrary modules.
  [MoveModules](MoveModules.lean) proves `BiRegular.pullIso` for the
  scheme pullback functor by the pullback and pushforward adjunction.
  [SchemeTheta](SchemeTheta.lean) applies these comparisons to the
  translates and to inversion. The isomorphisms in [SchemeSquare](SchemeSquare.lean)
  follow from the Cartier calculation.
- [FieldFrames](FieldFrames.lean) and [FieldCocycle](FieldCocycle.lean)
  evaluate changes of local frames at the generic point. The cocycle
  relation there determines a rational coefficient for each frame.
  [SurfaceCocycle](SurfaceCocycle.lean) checks the unit condition at every
  classical point. [GlueChanges](GlueChanges.lean) glues the frame maps.
  [SurfaceRecovery](SurfaceRecovery.lean) proves `surface_all_modules`
  for every scheme module locally isomorphic to the structure module.
- [SurfaceClasses](SurfaceClasses.lean) gives the equivalence
  `surfaceClasses` between isomorphism classes of all such modules and
  Cartier classes on the surface. `tensor_law` identifies tensor product
  with addition. `pull_law` identifies scheme pullback by the constructed
  automorphisms with their action on Cartier classes.

## Group law over the field

- [FieldPoints](FieldPoints.lean) and [LocalRealization](LocalRealization.lean)
  glue maps on a reduced source locally of finite type over K, with
  separated target locally of finite type. Equality is tested on K-points.
  [Evaluation](Evaluation.lean) detects sections by evaluation.
  [SpecValues](SpecValues.lean) and [RealizeAffine](RealizeAffine.lean)
  compare these functions with actual maps to affine schemes.
- [ClearOpens](ClearOpens.lean) and [ShrinkAffine](ShrinkAffine.lean)
  clear finitely many denominators on one open. [ChartValues](ChartValues.lean)
  checks the resulting field-valued point in the translated spectrum.
  [RealizeJ](RealizeJ.lean) turns a locally regular family of classes into
  a morphism. [PointAddition](PointAddition.lean) applies this to sums.
- [TensorDomain](TensorDomain.lean) uses a basis of the second algebra
  and simultaneous nonvanishing of two coefficient functions to prove
  integrality after scalar extension. [GeometricChart](GeometricChart.lean)
  and [SurfaceIntegral](SurfaceIntegral.lean) prove
  `jac_geometrically_integral` for every field extension. The chart
  intersections remain nonempty by surjectivity of base change.
- [RelativeSurface](RelativeSurface.lean) proves the product properties
  used to test identities on K-points. [JointAddition](JointAddition.lean)
  realizes the sum of the projections on the fiber product over K.
  [GroupLaws](GroupLaws.lean) proves the unit, inverse, associativity and
  translation laws as equalities of morphisms. [AbelianSurface](AbelianSurface.lean)
  packages these as a Mathlib `GrpObj`, proves commutativity and records the
  smooth, projective, geometrically integral surface in `abelianSurface`.

## Jacobian property

[JacobianProperty](JacobianProperty.lean) proves `jacobian_universal`.
Fix an algebraically closed field K of characteristic zero and the
smooth quintic model above. The Abel map sends W to the identity.
For every smooth proper geometrically integral group scheme B over K,
each K-morphism from C to B taking W to the identity has exactly one
extension to a group morphism J → B. The target is commutative by
Mathlib's theorem for proper geometrically integral groups. The proof
of `pointed_universal` also works for separated locally finite type
commutative group schemes. The proof proceeds as follows.

1. [PairCover](PairCover.lean) realizes the Abel sum on C×C as a proper
   morphism surjective on K-points. [GeneralPairs](GeneralPairs.lean)
   works with ordered affine pairs over a dense open. The quadratic
   extension there has invariant scalars exactly in the base.
2. [PoleTest](PoleTest.lean) tests poles by irreducible components of
   the zero set of a denominator after local cancellation.
   [ScalarDescent](ScalarDescent.lean) uses surjectivity to exclude a
   pole whenever the pullback is regular. [SurfaceDescent](SurfaceDescent.lean)
   applies the scalar argument in affine neighborhoods of the target.
   [PairDescent](PairDescent.lean) thus descends symmetric maps off the
   zero sum, including repeated points and pairs with W.
3. For a based map h define F(P+Q) = h(P)h(Q) on nonzero sums and
   F(0) = 1. [CurveConstants](CurveConstants.lean) proves that a
   morphism from C into an affine target is constant.
   [CurveRigidity](CurveRigidity.lean) propagates constancy on one
   fiber of C×T. [AbelRigidity](AbelRigidity.lean) applies this to a
   quotient of two translates of F. [AbelIncrement](AbelIncrement.lean)
   obtains the translation rule for Abel points and proves additivity
   for all pairs by evaluating at a general third point.
4. [PointedExtension](PointedExtension.lean) transfers regularity to
   the origin by translation. Local morphisms on the resulting cover
   glue and equality on K-points gives the morphism identities. Abel
   sums cover the group, so the extension is unique.
5. [JacobianUnique](JacobianUnique.lean) gives the unique group
   isomorphism respecting the Abel maps. [ChangeJacobian](ChangeJacobian.lean)
   compares translations and [TransportSquare](TransportSquare.lean)
   pulls the square back along any group morphism to J.
   [JacobianSquare](JacobianSquare.lean) computes the line class via
   the unique pointed isomorphism. [JacobianSymmetry](JacobianSymmetry.lean)
   proves symmetry for the origin representative and two-torsion
   invariance of the tensor square for every translate.

## Closed Abel image

[CurveValues](CurveValues.lean) identifies K-points of the projective
curve with the finite points and W. [CurveFamilies](CurveFamilies.lean)
gives the two regular families on the affine spectra.
[AbelScheme](AbelScheme.lean) constructs `abelMap` over K and proves its
uniqueness and its action on points. [AbelClosed](AbelClosed.lean)
proves `ThetaSquare.Quintic.abel_closed` for this same morphism.

- [OpenValues](OpenValues.lean) and [SurfaceValues](SurfaceValues.lean)
  compare evaluations of sections with the rational representatives
  near each closed point.
- [ClosedWindow](ClosedWindow.lean) proves a proper map is locally a
  closed immersion when two recovered coordinates separate the source
  through an affine chart generated by them. [AbelWindows](AbelWindows.lean)
  applies this test on opens of the surface.
- [AbelFinite](AbelFinite.lean) recovers x and y away from the origin by
  adjoining a fixed finite point. At the origin use two points P,Q
  with distinct abscissas and P ordinary. [InversePole](InversePole.lean)
  recovers 1/x and y/x³ by clearing the slope denominator.
  [PoleRegular](PoleRegular.lean) verifies the cleared expressions on
  the image. The new denominator is 4y(P)² at the origin.

[ShiftedAbel](ShiftedAbel.lean) proves that the immersion followed by
translation through −a is closed for every a. [ThetaIdeal](ThetaIdeal.lean)
proves `theta_ideal` for the kernel ideal sheaf of this morphism. On each
affine open it consists of exactly the regular functions that belong
to the sheaf of the negative Cartier divisor. The equality of sections
`ideal_sections` holds on arbitrary opens. The proof uses
[OpenExt](OpenExt.lean) on the reduced curve and local divisibility by
the theta equations on the surface.

## Restriction to the curve

[BundleRestriction](BundleRestriction.lean) constructs
`ThetaSquare.Quintic.restriction` for any scheme map from the curve to
the surface. It maps PicJ to Pic × ℤ and is additive. Its value on every
rank-one module is the class of the scheme pullback by
`restriction_module`. The specialization to the Abel map is `abelPull`.
Its integer component `degreeOn` is the intersection degree with the
Abel curve.

- [OpenExtension](OpenExtension.lean) and [DirectImageOpen](DirectImageOpen.lean)
  extend maps with target the direct image from an open subscheme.
  [TestBasis](TestBasis.lean) characterizes bases by maps to these modules.
- [PullBasis](PullBasis.lean) proves that the adjunction unit sends
  bases to bases. [BasisCriterion](BasisCriterion.lean) compares a
  proposed pullback with Mathlib's by checking the images of generators.
- [TensorBasis](TensorBasis.lean) proves that tensoring two bases
  gives a basis for every representing object. [PullTensor](PullTensor.lean)
  uses this to prove `Sections.pull_tensor` for any morphism and any
  choices of tensor objects for the two lines and their pullbacks.

The following results compute local equations for the restriction.

- [IdealInclusion](IdealInclusion.lean) gives a monomorphism of the
  negative theta line into the structure sheaf. Its image is the
  kernel of restriction to the translated curve on every open.
  [EquationBasis](EquationBasis.lean) produces a local basis from an
  equation of this image. [SectionMorphism](SectionMorphism.lean)
  computes its image under the pullback adjunction.
- [IncidenceCut](IncidenceCut.lean) proves `incidence_equation` and
  `incidence_value`. At P with y(P) nonzero and x(P) different from
  x(Q), shift the chart by −[Q−W]. The equation for the translate
  indexed by −[P+Q−2W] restricts along R ↦ [R−W] to
  (x(R)−x(P))(x(Q)−x(P)) for finite R different from Q.
- [PointPatch](PointPatch.lean) and [PointParameter](PointParameter.lean)
  prove `parameter_pair`. At P, x−x(P) generates the ideal of P+Q
  if P is ordinary and P and Q are distinct. The proof uses both
  the ideal and its inverse. [ImageComparison](ImageComparison.lean)
  gives a criterion for gluing these local tests on the curve.
  [FunctionResidue](FunctionResidue.lean) gives residue and unit tests
  for a scheme constructed in a common function field.

[CurveResidue](CurveResidue.lean), [ReadPolynomial](ReadPolynomial.lean)
and [AbelEvaluation](AbelEvaluation.lean) recover the restricted
rational function from its values on the finite chart.
[RestrictGenerator](RestrictGenerator.lean) uses the unit test to
show it generates the point ideal at each ordinary contact.
[PairRestriction](PairRestriction.lean) proves `ordinary_ideal`
and `ordinary_restriction` for P,Q ordinary with x(P) ≠ x(Q).

[OrdinaryExtension](OrdinaryExtension.lean) proves that an additive map
plus a constant which vanishes on all these signed pairs vanishes
everywhere. Subtracting the equations for P,R and Q,R shows constancy
on ordinary points. Two simultaneous representations avoiding the branch
points then give vanishing of the additive part. This works with
torsion in the target. Applying the square and this extension gives
the following statements in [RestrictionLaw](RestrictionLaw.lean).

- `restrict_theta` gives (−x,2) for every x. At x = 0 this gives the
  self-intersection and the line of 2W, even though the section restricts
  to zero.
- `degree_theta` gives degree two for every translate.
  `restrict_difference` gives (−x,0) for δ(x) = tₓ*Θ − Θ. Consequently
  `theta_difference_injective` gives the trivial stabilizer.
- [SurfaceZeros](SurfaceZeros.lean) proves the full multiset statement
  `theta_zeros` of the conditional interface, including the principal
  part at a repeated point. It uses the degree, support and normalized
  class.

[CompleteCut](CompleteCut.lean) proves the stronger ideal statement at
**every nonzero shift**. For P,Q representing −x, `restriction_mono`
proves injectivity and `complete_cut` identifies the image of the actual
restriction map on every open with the ideal of P+Q. The two factors
are both present for P=Q. This includes W and finite branch points.
[LineFunctional](LineFunctional.lean) recovers a rational multiplier
from any map to the structure sheaf. [PairSections](PairSections.lean)
shows the dual line has just the scalar multiples of 1 as global
sections. [RestrictionOrder](RestrictionOrder.lean) finds a nonzero value
off the incidence set and proves the multiplier is a nonzero constant.

## Families of line bundles

[PresheafTensor](PresheafTensor.lean) constructs the sectionwise tensor
product and [SheafTensor](SheafTensor.lean) proves its sheafification
represents bilinear maps of arbitrary scheme modules. [FamilyPull](FamilyPull.lean)
compares successive pullbacks and transported tensor objects.

[ThetaFamily](ThetaFamily.lean) constructs a rank-one module on the
scheme product J × J over K by tensoring the addition pullback of the
theta line with the first projection pullback of its inverse.
`difference_fiber` gives a scheme module isomorphism and `family_class`
identifies its class over each x on the second factor with δ(x).

[CurveFamily](CurveFamily.lean) pulls this module back along the Abel
immersion on the first factor and inversion on the second.
`curve_family_class` identifies the fiber over x with (x,0).
`unique_fiber` proves that every degree-zero line bundle on the
completed curve occurs at exactly one K-point. This is a statement
about fibers over K. Representability on general base schemes requires
a further descent and base change argument.

[ThetaSpan](ThetaSpan.lean) defines `thetaSpan` as the subgroup of
surface classes generated by all translates and `thetaFlat` as the
kernel of degree on this span. It proves degree invariance on the span
and that δ has image exactly `thetaFlat`. [FamilyTopology](FamilyTopology.lean)
equips this subgroup with the topology induced by normalized restriction
to the curve. The same map sends δ(x) to −x, and `restrictionChart`
is the homeomorphism x ↦ δ(x). This gives the irreducible surface,
dimension, continuity and closedness assertions of `SurfaceFamily`.

[AlgebraicFamily](AlgebraicFamily.lean) also defines a subgroup generated
by differences of fibers of line bundles on J × T, with T smooth, proper
and geometrically integral over K. The proof `flat_algebraic` puts all
members of `thetaFlat` in this subgroup, using T = J. The proof
`flat_homogeneous` gives translation invariance for each such member.
`homogeneous_module` expresses it as isomorphisms of scheme modules.

## Restriction in arbitrary algebraic families

[AlgebraicRestriction](AlgebraicRestriction.lean) proves
`algebraic_degree` and `algebraic_shift` for the entire subgroup
`algebraicSubgroup`. Every such class has degree zero on the Abel
curve, and its restriction is unchanged when that curve is translated.

1. Over an algebraically closed field the construction in
   [FiberLine](FiberLine.lean) reads a section of a line in a local
   basis at each rational point. On reduced schemes locally of finite
   type [FiberGlue](FiberGlue.lean) recovers the section on any open.
   [ClassicPicard](ClassicPicard.lean) proves an equivalence with the
   isomorphism classes of **all** rank-one modules. In the reverse
   direction [ClassicModule](ClassicModule.lean) uses direct image
   from the subspace of classical points. [ClassicBasis](ClassicBasis.lean)
   proves local freeness. [FiberPull](FiberPull.lean),
   [FiberTensor](FiberTensor.lean) and [FiberGlobal](FiberGlobal.lean)
   compare pullback, tensor product and global sections.
2. [ClearScalar](ClearScalar.lean) clears poles along a principal
   open by localization and [ClearLine](ClearLine.lean) finds one
   exponent on a quasi-compact open. The nonvanishing loci supplied
   by [CurveGeneration](CurveGeneration.lean) are the two explicit
   affine charts. These results give finitely many homomorphisms
   from a line on C × T to lines from C, over any affine open of T.
   They have no common zero.
3. [ColumnRange](ColumnRange.lean) identifies the fiber sections
   with a subspace of a fixed finite-dimensional space by linear
   equations. [ColumnEquations](ColumnEquations.lean) proves these
   equations vary regularly. [KernelVariation](KernelVariation.lean)
   proves upper semicontinuity and continuation where the rank
   stays constant. Its proof uses a projection and a matrix inverse
   regular near the central fiber. It allows infinitely many rows.
4. For T smooth, proper and geometrically integral,
   [DegreeConstant](DegreeConstant.lean) uses the section formula
   for a twist of degree three on the central fiber and repeats it
   for the inverse line. This proves constant degree, then closedness
   of the triviality locus. Subtraction of the explicit family gives
   [ClosedClassGraph](ClosedClassGraph.lean). Both projections are
   closed, so the curve-class map is continuous and closed.
5. [ClassConstant](ClassConstant.lean) uses finiteness of a proper
   closed subset contained in an affine open. [ClassRigidity](ClassRigidity.lean)
   shows that a zero slice implies constancy on every parallel slice.
   [NormalizedFamily](NormalizedFamily.lean) applies it after subtracting
   a reference fiber from the given surface family.

## The connected component of the line classes

The parameter varieties in this section are smooth, proper and
geometrically integral over the given algebraically closed field.
[FamilyOpens](FamilyOpens.lean) defines an open on **all** surface
line classes by requiring open preimage under every family of
invertible scheme modules on J × T for every such T. This definition
uses no preferred map from J or to the curve.

1. [ExtendSections](ExtendSections.lean) extends a section on one fiber
   locally in the parameter when the dimension of sections is locally
   constant. [SeeSaw](SeeSaw.lean) normalizes the resulting local
   generators at a marked point. Their ratios are constant on complete
   fibers. [CurveSeeSaw](CurveSeeSaw.lean) proves `scheme_see_saw` for
   families with trivial restrictions to the curves C × {t}.
2. [PairTrivial](PairTrivial.lean) uses this result on C × C. A line
   trivial on every translate of C pulls back to a trivial line under
   the Abel sum. [SymmetricFrame](SymmetricFrame.lean) checks symmetry
   of a nowhere-zero section by evaluation on the diagonal.
   [SymmetricDescent](SymmetricDescent.lean) descends regular scalars
   across the exceptional fiber. [PairFaithful](PairFaithful.lean)
   concludes that the original line was trivial.
3. Subtract δ(−res D) from an algebraically trivial class D. Every Abel
   restriction of the result vanishes, so [PicardZero](PicardZero.lean)
   gives `algebraic_flat` and the unique parameter in `algebraic_iff`.
   [AllTranslations](AllTranslations.lean) applies this to tₓ*D − D for
   **arbitrary** D using the addition morphism. Its translation invariance
   proves the square, and its degree vanishes.
4. [CurveInvolution](CurveInvolution.lean) restricts inversion to the
   curve as a scheme morphism. [OppositePair](OppositePair.lean) splits
   the pullback of a homogeneous line on C × C and restricts to the
   graph of this involution. [HomogeneousLines](HomogeneousLines.lean)
   uses degree preservation to conclude that the original restriction
   has degree zero. The only cancellation of a factor of two is in ℤ.
5. [FamilyChart](FamilyChart.lean) proves continuity of normalized
   restriction and that δ is an embedding. [FamilyComponent](FamilyComponent.lean)
   proves the image is clopen and connected, and its subspace topology
   equals the earlier restriction topology. In [PicardComponent](PicardComponent.lean)
   `component_iff` tests membership by actual translation isomorphisms,
   and `component_family` by existence of a unique parameter whose
   difference line is isomorphic to the given module.

## Reduced divisors and the surface interface

[LocalPrincipal](LocalPrincipal.lean) shows that reduction modulo one
local parameter gives a principal ideal locally. The proof proceeds
by Noetherian induction on ideals using the colon by the other parameter.
[PrimeCut](PrimeCut.lean) then uses Nakayama to find one local generator
of a nonmaximal prime. [PrimeCurve](PrimeCurve.lean) applies this lemma
in an ordinary translated chart through each point. Its local equations
generate the full vanishing ideal of the curve. [PrimeDivisor](PrimeDivisor.lean)
proves that the ratios are units and assembles Cartier data.

[SurfaceComponents](SurfaceComponents.lean) proves the point atlas
Noetherian and shows that two distinct irreducible closed curves cannot
contain one another. [ReducedSupport](ReducedSupport.lean) takes the
closure, sums each codimension-one component once and proves the
pullback law for every biregular change of coordinates. A dense support
has no codimension-one components. `reduced_theta` in
[GeometricData](GeometricData.lean) identifies the resulting class
with the class used in the square.

Every field of the original `Geometry` structure is now supplied
in `geometricData`. This instance uses the direct Cartier square in
computing the restriction law. The application `realized_square` is
a verification of the interface, and the independent direct proof is
`cartier_square`.

### Argument with abstract surface data

The separate conditional proof uses the Abel image as the support of the reduced
theta divisor D. For a nonzero translation the incidence set has at
most two points. At the translate by a branch point the two points
are that branch and W. Their distinct canonical directions exclude
a repeated intersection under the first-order hypothesis in `zeros`.
This computes the degree two used by `cut`.

Write δ(x) = tₓ*D − D. Away from zero the normalized restriction of
tₓ*D is −x. If c = res(D), collisions of δ are confined to {0,−c}.
`fills` transports chains of irreducible closed subsets despite those
two exceptions. The dimension bound gives surjectivity onto the specified subgroup.
The subgroup argument in `originRestriction` then gives c = 0.
`faithful` proves injectivity of restriction and `deltaAdd` gives the square.

## What remains open

- Prove passage from an arbitrary smooth genus-two curve to the
  quintic model. Representation of the Picard functor on all test
  schemes is a stronger statement than the pointed mapping property
  proved here and is also open.
- The connected-component calculation uses the topology tested by
  the stated smooth proper parameter varieties. Comparing this with
  the Picard scheme on arbitrary bases, including nonreduced schemes,
  still requires a scheme-level representation theorem.

## Reproduction

Set MATHLIB_PARENT to the Lake packages directory with compiled Mathlib
and dependencies. The verified versions are Lean 4.35.0 and Mathlib
cfc55fc58714a59dc06e6e79edc6d1d95140d3c2. Run from this directory.

```bash
set -eo pipefail
exp build -- bash verify.sh "$MATHLIB_PARENT" | diff -u audit.txt -
g++ -std=c++17 -Wall -Wextra -Werror check.cpp -o /tmp/theta-check
/tmp/theta-check | diff -u native.txt -
g++ -std=c++17 -Wall -Wextra -Werror charts.cpp -o /tmp/theta-charts
/tmp/theta-charts | diff -u charts.txt -
g++ -std=c++17 -Wall -Wextra -Werror tensors.cpp -lgmpxx -lgmp -o /tmp/theta-tensors
/tmp/theta-tensors | diff -u tensors.txt -
g++ -std=c++17 -Wall -Wextra -Werror smooth.cpp -lgmpxx -lgmp -o /tmp/theta-smooth
/tmp/theta-smooth | diff -u smooth.txt -
g++ -std=c++17 -Wall -Wextra -Werror atlas.cpp -lgmpxx -lgmp -o /tmp/theta-atlas
/tmp/theta-atlas | diff -u atlas.txt -
g++ -std=c++17 -Wall -Wextra -Werror inverse.cpp -lgmpxx -lgmp -o /tmp/theta-inverse
/tmp/theta-inverse | diff -u inverse.txt -
g++ -std=c++17 -Wall -Wextra -Werror contacts.cpp -lgmpxx -lgmp -o /tmp/theta-contacts
/tmp/theta-contacts | diff -u contacts.txt -
g++ -std=c++17 -Wall -Wextra -Werror forms.cpp -lgmpxx -lgmp -o /tmp/theta-forms
/tmp/theta-forms | diff -u forms.txt -
g++ -std=c++17 -Wall -Wextra -Werror quotients.cpp -lgmpxx -lgmp -o /tmp/theta-quotients
/tmp/theta-quotients | diff -u quotients.txt -
g++ -std=c++17 -Wall -Wextra -Werror variation.cpp -lgmpxx -lgmp -o /tmp/theta-variation
/tmp/theta-variation | diff -u variation.txt -
```

[check.cpp](check.cpp) uses monic quintics with roots (−2,−1,0,1,2)
and (0,1,3,4,7) over the algebraic closure of Q. The repeated-root
input (0,1,1,4,7) is rejected. Per smooth curve the quadrics are
tested on 43,272 scaled affine inputs, 52 scaled nonbranch fibers
and the point at infinity, with corrupted coordinates as controls.
On the branch set, a parity criterion and a pole-space test agree in
both directions on 16,807 signed divisors of degree zero. On the six charts omitting
all but one branch point each, a separate check encodes transition
units by signed products of Y and (X−r₀)²/Y. It checks 13,824 triples,
recovers local coordinates using each possible reference chart and
detects both a sign flip and a changed order. These checks use the
orders and signs of the chosen products. Independent value and derivative matrices
test 190 complementary dimensions per smooth curve in degrees −8 to 10.
Removing the derivative at a double point changes the computed dimension.
The checks distinguish a double unramified point from a conjugate pair.
For each curve the checker also tests 30 ordered branch contacts, rejects
15 nonzero offsets, and checks 256 restricted squares with one deliberate
corruption each. These finite checks do not establish the surface hypotheses.


[charts.cpp](charts.cpp) independently expands both chart equations
from the roots. On each smooth curve it checks the change of variables
on 3,025 products in both directions, detects 2,304 changes to the
reciprocal equation and checks 55 denominator normalizations with both
neighboring exponents as negative controls. The singular input is
regular at W, so the finite derivative check is essential.


[tensors.cpp](tensors.cpp) uses GMP rational arithmetic in Q[t]/(t⁷).
It lifts the coordinate equation at all five finite branches and W.
It checks changes of local generators against independent bilinear
tables on all pairs of monomials. Per smooth input there are 2,352
products, 48 changed tables and 48 changed factors detected.
Both occurrences of the repeated root fail the lift. Truncated jets
test the local formula only. The universal property is proved in Lean.

[smooth.cpp](smooth.cpp) lifts from Q[t]/(t⁴) to Q[t]/(t⁸) at all five
finite branches, W and one ordinary point in both charts. At an ordinary
point y = √d w, so the test only needs rational coefficients for x and w.
It checks the quadrics and common rescaling wherever both charts apply.
All 800 corrected lifts per smooth curve satisfy the equation and all
800 reversed corrections fail it. At the double root on the singular
input, (x,y) = (1,t) modulo t² has no lift modulo t³ among 50 tested
corrections counting the two occurrences of that root.

[atlas.cpp](atlas.cpp) uses Q(√f(5)) and the five branches together
with the two ordinary points above 5. Per smooth curve, 42 ordered
pairs give 212 reversible steps, including 22 requiring the second
denominator. A separate four-point evaluation matrix for 1,X,X²,Y
tests 120 theta cuts and 700 commuting squares. Of these matrices,
220 use higher Taylor coefficients at repeated points. Reversing the
gap sign and perturbing the residual cubic are negative controls. A
pair supported at the repeated root satisfies the coefficient equations
on the singular model and fails the smoothness check.

The local equations are also checked on triples of ordinary points.
On A the abscissas are 6, 7, −4/3 over Q(√6720). On B they are 5, 6, 2
over Q(√−80). Both choices of sign occur. Interpolation over the dual
numbers gives the differential of the origin equation in 576 directions
per curve. It agrees with the sum of dX/(2Y) on the two factors after
scaling by 4(x_Q−x_P)y_P y_Q, including 96 tangent directions.
Changing the subtraction to addition fails in all 480 directions where
the second term has nonzero derivative. The same tests check 48 cleared
pole coefficients and 48 reciprocal slope identities per curve.

For two ordinary shifts P,R and a third point Q, the test multiplies
the two slope differences in each order, evaluating the second one
after translation by the first point. It checks the cleared expression
independently. Of 480 configurations on each curve, 48 on A and 96 on
B have intermediate poles, detected in both charts and by the slope
equalities. The other 432 and 384 products agree exactly. Dropping the
translation or reversing a sign changes every one of those products.

For each smooth quintic the branch tests repeat with leading coefficients
one and four. In 1,680 rows per curve they recover the seven coefficients
up to the signs of the two linear coefficients, check the 80 simultaneous
zeros and compare 2,400 single and 1,920 double translations with direct
division of the whole polynomial. Negating D fails in all 1,360 nonzero
cases. Omitting the leading coefficient fails on 1,200 translated
nonmonic charts. On the singular control a move at the repeated root is
defined in one direction, but the resulting chart cannot move back.

[inverse.cpp](inverse.cpp) uses two further smooth quintics A+1 and
4B+9, where A and B are the monic products with the roots above.
It checks squarefreeness by exact polynomial division. At infinity,
write X=t⁻² and Y=B(t)t⁻⁵ with B(t)²=t¹⁰f(t⁻²). Interpolate a
parabola through this point and two fixed ordinary points. Divide
out the three known factors and reduce the parabola modulo the
remaining quadratic. The recovered 1/X and Y/X³ agree modulo t²⁰.
On each curve, the test checks 160 pole inverses, rejects 480
corruptions and checks 1,280 contacts of orders 1 to 4 with the
theta equations. The wrong sign, wrong root and a doubled order all
fail. On Y²=X²(X³−X+1), the two branches through the node have
opposite residues of Y/X. The abscissa alone cannot generate the
point ideal there. [Recorded output](inverse.txt) is reproducible
with the ordinary and undefined behavior sanitizer builds.

[contacts.cpp](contacts.cpp) checks the restricted ideal by an independent
determinant of the sections 1,X,X² of 4W at P,Q and S, where S is the
conjugate of the moving point R. The residual class 4W−P−Q−S is
R+2W−P−Q. Derivative rows handle P=Q. At S=P or S=Q the test removes
one factor of the moving parameter per coincidence. On A and 4B
it checks 2,548 moving cuts each, including eight double contacts,
26 contacts at W and 130 at finite branches. It separately checks
196 identically zero determinants per input. [Recorded output](contacts.txt)
includes the counts for wrong signs, missing diagonal factors and lost
derivative rows. On Y²=X²(X−1)(X−2)(X−3) the two normalized branches
have opposite leading ordinates, and the attempted smooth branch
parameter makes both first derivatives zero.

[forms.cpp](forms.cpp) computes power series in a local parameter
through degree 13 with exact rational coefficients after removing a
constant square root. It differentiates a quotient directly and compares
with the two partial derivatives. It tests A and 4B at ordinary points,
finite ramification points and W. On overlaps it checks the sign of
the transition. At W it checks the orders of ω, Xω and X²ω, where
ω = dX/(2Y). The singular input Y²=X²(X−1)(X−2)(X−3) gives a simple
pole on each normalized branch. See the [counts](forms.txt).

[quotients.cpp](quotients.cpp) checks principal divisors for the
two maps from Y²=X⁵+aX³+X to v²=(u+2s)(u²+a−2), where s=±1,
u=X+1/X and v=Y(X+s)/X². For a=−1 and 3 the source and target
are smooth. For each sign and each source the test compares the
norms of 625 sections Y−h(X) along both routes to the u-line.
It multiplies the conjugates on the source and compares both
coefficients before taking the norm on the cubic. The order at
infinity drops in 225 cases per map. The test detects 600 sign
errors and 125 omissions of a zero over X=0 per map. For a=−2
it verifies repeated factors on both sides. These are exact
polynomial checks of specific maps. The universal assertion is
proved separately in Lean. See the [counts](quotients.txt).

[variation.cpp](variation.cpp) checks H⁰(dW−P−Q) for 0 ≤ d ≤ 10 on
Y² = b² + ∏(X−r). The two inputs are b=4 with r running through
−2,−1,1,2,4 and b=6 with r running through −3,−1,1,3,4. The program
checks squarefreeness over Q. It forms evaluation matrices on twelve
rational points per curve including the branch over zero and W.
At a collision it uses a derivative row. For d ≥ 5 it lifts the kernel
basis to first order using cofactors of the divided difference matrix.
Each curve gives 1,584 dimensions, twelve trivial classes in degree
zero, twelve jumps in degree two and 324 basis lifts. All 72 dropped
derivative rows and all 281 applicable sign errors per curve are
detected. The repeated-root input fails the smooth parameter test.
See the [counts](variation.txt).
