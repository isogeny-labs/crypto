import LineTensor
import TensorIso

/-! The group law computed on all line bundles on the curve. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]

theorem class_tensor (M N L : (scheme c).Modules)
    (m : RankOne M) (n : RankOne N) (l : RankOne L)
    (b : Bilinear M N L) (h : IsTensor M N L b) :
    lineClasses c (lineClass L l) =
      lineClasses c (lineClass M m) + lineClasses c (lineClass N n) := by
  obtain ⟨x,⟨e⟩⟩ := all_modules c M m
  obtain ⟨y,⟨f⟩⟩ := all_modules c N n
  have a : lineClass L l = bundle c (x+y) :=
    (lineClass_eq _ _ _ _).mpr ⟨tensorIso h (lineTensor c x y) e f⟩
  have d : lineClass M m = bundle c x := (lineClass_eq _ _ _ _).mpr ⟨e⟩
  have k : lineClass N n = bundle c y := (lineClass_eq _ _ _ _).mpr ⟨f⟩
  rw [a,d,k,lineClasses_bundle,lineClasses_bundle,lineClasses_bundle,map_add]

/-- The square for the incidence bundles, using any choices of tensor objects. -/
def tensorSquare (z a b : Pic c) (L P : (scheme c).Modules)
    (g : Bilinear (lineModule c (axis c (z+a))) (lineModule c (axis c (z+b))) L)
    (d : Bilinear (lineModule c (axis c (z+(a+b)))) (lineModule c (axis c z)) P)
    (h : IsTensor _ _ _ g) (k : IsTensor _ _ _ d) : L ≅ P :=
  tensorIso h (lineTensor c _ _) (Iso.refl _) (Iso.refl _) ≪≫
    axis_module_square c z a b ≪≫
    tensorIso (lineTensor c _ _) k (Iso.refl _) (Iso.refl _)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.class_tensor
#print axioms ThetaSquare.Quintic.tensorSquare
