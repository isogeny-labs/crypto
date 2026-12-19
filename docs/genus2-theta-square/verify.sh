#!/bin/bash
set -euo pipefail
root=${1:?Pass the Lake packages directory}
cd "$(dirname "$0")"
build=$(mktemp -d)
modules=(Vertical ProjectiveCurve Pairs Representatives Sections Tangents Infinity
         Sheaf Degree Frames Comparison Incidence Support Rigidity Descent
         LocalLines Glue Presentation Coordinates AffineFunctions Ringed CurveSpace
         Centers Reciprocal Generators Boundary Overlap CurveScheme
         ModuleData ModuleConstruction LineModules ModuleMaps ModuleClass
         ModuleFrame RecoverFrames ModuleSections LocalChange LineRank
         FrameCoordinates FrameComparison ModulePic Bilinear TensorGluing
         TensorUniversal VectorTensor TensorIso LineTensor LineLaw
         Ground Filtered RiemannRoch
         Plane PlaneSmooth Reflected SecondPlane Windows StructureMap CurveSmooth
         DegreeZero ProjMap ProjCoordinates GlueTwo ProjectiveGluing WindowValues
         RationalGluing RationalCharts QuinticCoordinates ProjectiveMap ChartClosed
         ChartRings ImageCharts Cone ProjectiveBase ConeCover ClosedModel OverBase
         OffTheta Mumford ChartPoints ChartClasses Residual Slope Step GraphClass
         TranslatePoint InverseMove Crossing AffineDatum LocalQuotient LocalMap
         LocalPolynomial DatumRegular StepRegular Avoidance ChartFamily Transitions
         DoubleCover RootRing ChartDescent Ordered Joint Atlas JacobianPoints
         FiniteDensity GroupTopology Projection ScaledCoordinates ProjectionIntegral
         Vanishing ProjectedChains UpperDimension SurfaceDimension ReciprocalSlope
         AtInfinity LowTerms BackRegular AbelMap BackPoints ThetaClosure LocalSpan
         PlaneIdeal Expansion ChartGenerators Interpolation LocalParameters ChartIdeal
         ThetaEquations OriginTheta SurfaceLocal LocalEquation GenericOpen ThetaOverlap
         SurfaceField LocalRep SurfaceStalk AffinePoints DatumPoints ChartField
         Denominators CommonField CancelPole Extension RationalPull SlopeFunction
         SlopeProduct ThetaFrame SimplePole PoleCoefficient FourOrders CartierIdentity
         SurfacePic PullClasses TranslatedTheta OrdinaryGeneration CartierSquare
         GenericPoints GenericMaps PrimeLoci PrimeCharts SurfaceSpace SurfaceScheme
         SurfaceCompact SurfaceBase SchemeDimension BranchPair BranchWindows
         BranchProducts BranchCoordinates BranchZeros BranchTable BranchAction
         BranchRatios BranchSubring BranchSquares BranchFinite FamilyGlue SurfaceOverlap
         SurfaceRows SurfaceDomains ChartFinite RowRings SurfaceProper SeparateCharts
         SeparatingSystem SurfaceProjective FieldIsom MovePoints MoveField MoveScheme
         SurfaceSmooth RationalPoints SurfaceSections SurfaceModule CartierTransport
         CartierFrame CartierRank CartierDomains CartierScalar CartierClass CartierTensor
         MoveSections MoveModules TensorChange SchemeTheta SchemeSquare ChartChanges
         GlueChanges FieldFrames FieldCocycle SurfaceCocycle SurfaceRecovery
         SurfaceClasses FieldPoints LocalRealization Evaluation SpecValues RealizeAffine
         ClearOpens ShrinkAffine ChartValues RealizeJ PointAddition TensorDomain
         GeometricChart SurfaceIntegral RelativeSurface JointAddition GroupLaws
         AbelianSurface GroupSquare FiniteValues CurveValues BackValues CurveFamilies
         AbelScheme OpenValues SectionResidue SurfaceValues RecoverPlane ClosedWindow
         CurveGenerators AbelWindows AbelFinite InversePole PoleRegular AbelClosed OpenExt
         ShiftedAbel ThetaIdeal SectionBasis BasisMaps OpenExtension DirectImageOpen
         TestBasis PullBasis BasisCriterion ExtendPairing TensorBasis PullTensor
         BundleRestriction ImageFrame ImageComparison PointPatch PointParameter
         SectionMorphism IdealInclusion EquationBasis IncidenceCut FunctionResidue
         BasicUnit CurveResidue ReadPolynomial AbelEvaluation RestrictGenerator
         PairRestriction OrdinaryExtension RestrictionLaw SurfaceZeros ThetaStabilizer
         FamilyPull PresheafTensor SheafTensor ThetaFamily CurveFamily ThetaSquare
         LineFunctional PairSections RestrictionOrder CompleteCut ThetaSpan FamilyTopology
         AlgebraicFamily LocalPrincipal PrimeCut PrimeCurve PrimeDivisor SurfaceComponents
         ReducedSupport GeometricData DerivationAlong PlaneDifferential FieldDifferential
         CurveDifferential BackDifferential GlueOn RelativeForms FractionGenerators
         PlaneForms FormCharts BackForms RegularForms ChartSections UniversalForms
         UniqueForms CanonicalClass CanonicalRiemannRoch PoleComponent PoleTest
         ClassicalTopology PointGerms ComposeGerms ProperPoints GeneralPoints ScalarGerms
         SurfaceTopology ScalarDescent AffineValues RealizeSections DescentMap
         SurfaceDescent AffineFraction AffineCoordinates CurveIntegral PairCover
         FiniteFamilies OrderedFamilies GeneralPairs PairDescent CurveConstants
         CurveRigidity SymmetricRule AbelRigidity AbelIncrement PointedExtension
         JacobianProperty JacobianUnique ChangeJacobian TransportSquare JacobianSquare
         JacobianSymmetry ScalarArithmetic PointLines PointSections PointClasses
         PointEquivalence FiberValue FiberLinear FiberLine FiberExt FiberGlue FiberMaps
         FiberComparison FiberPull FiberTensor FiberGlobal ClassicSheaf ClassicModule
         ScalarSections ClassicBasis ClassicRecovery ClassicPicard PointPicard
         PointDimensions PointDegree ClearScalar ClearLine AffineGenerate ProductOpens
         AffineSections CurveCoordinates CurveGeneration FamilyGenerator FamilyColumns
         ColumnSlices ColumnEmbedding ColumnRange LocalRows RowProjection RegularMatrix
         RegularInverse KernelVariation ColumnRows ColumnEquations UpperSections
         CurveVariation DegreeConstant Reparameterize ClosedClassGraph ClassTopology
         AffineProper ClassConstant RigidNeighborhood ClassRigidity SurfaceSlices
         MovingFamily NormalizedFamily AlgebraicRestriction VectorGerms ColumnEvaluation
         LiftFamily ExtendSections TrivialFibers FiberRatio SeeSaw CurveSeeSaw PairSlices
         PairTrivial DescentValues SymmetricDescent SymmetricFrame PairFaithful PicardZero
         FamilyOpens FamilyChart FamilyComponent AllTranslations AllLines ClosedFactor
         CurveInvolution ExternalSum OppositePair InversionClasses HomogeneousLines
         PicardComponent)
cleanup() {
  for module in "${modules[@]}"; do
    rm -f "$build/$module.olean"
  done
  rmdir "$build"
}
trap cleanup EXIT
dependencies=$(printf '%s:' "$root"/*/.lake/build/lib/lean)
export LEAN_PATH="$build:${dependencies%:}"
for module in "${modules[@]}"; do
  lean +leanprover/lean4:v4.35.0 -o "$build/$module.olean" "$module.lean"
done
