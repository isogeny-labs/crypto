import LineRank
import FrameComparison

/-! Isomorphism classes of all line bundles on the constructed scheme. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare

def related (X : Scheme.{0}) : Setoid {M : X.Modules // RankOne M} where
  r M N := Nonempty (M.val ≅ N.val)
  iseqv := {
    refl := fun _ => ⟨Iso.refl _⟩
    symm := fun ⟨e⟩ => ⟨e.symm⟩
    trans := fun ⟨e⟩ ⟨f⟩ => ⟨e ≪≫ f⟩ }

def LineClasses (X : Scheme.{0}) := Quotient (related X)

def lineClass {X : Scheme.{0}} (M : X.Modules) (h : RankOne M) : LineClasses X :=
  Quotient.mk (related X) ⟨M,h⟩

theorem lineClass_eq {X : Scheme.{0}} (M N : X.Modules) (h : RankOne M) (k : RankOne N) :
    lineClass M h = lineClass N k ↔ Nonempty (M ≅ N) :=
  Quotient.eq

namespace Quintic
variable {K : Type} [Field K] (c : Model K)

def bundle (x : Patch c) : LineClasses (scheme c) :=
  lineClass (lineModule c x) (lineRank c x)

theorem bundle_surj : Function.Surjective (bundle c) := by
  intro a
  obtain ⟨⟨M,h⟩,rfl⟩ := Quotient.exists_rep a
  obtain ⟨x,⟨e⟩⟩ := all_modules c M h
  exact ⟨x,(lineClass_eq _ M _ h).mpr ⟨e.symm⟩⟩

variable [CharZero K] [IsAlgClosed K]

theorem bundle_eq (x y : Patch c) :
    bundle c x = bundle c y ↔ classify c x = classify c y :=
  (lineClass_eq _ _ _ _).trans (module_class c x y)

/-- The Picard set of the scheme, including all integer degrees. -/
def lineClasses : LineClasses (scheme c) ≃ Pic c × ℤ where
  toFun a := classify c ((bundle_surj c a).choose)
  invFun b := bundle c ((classify_surjective c b).choose)
  left_inv a := ((bundle_eq c _ _).mpr (classify_surjective c _).choose_spec).trans
    (bundle_surj c a).choose_spec
  right_inv b := ((bundle_eq c _ _).mp (bundle_surj c _).choose_spec).trans
    (classify_surjective c b).choose_spec

theorem lineClasses_bundle (x : Patch c) :
    lineClasses c (bundle c x) = classify c x :=
  (bundle_eq c _ x).mp (bundle_surj c _).choose_spec

end Quintic
end ThetaSquare
#print axioms ThetaSquare.Quintic.lineClasses
