import TestBasis

/-! The adjunction unit sends any basis of sections to a basis after pullback. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}
open Scheme.Modules
variable (f : X ⟶ Y) {A B C : Y.Modules} {T : Y.Opens}

def pullSection (A : Y.Modules) (T : Y.Opens) (s : Sec A T) :
    Sec ((pullback f).obj A) (f ⁻¹ᵁ T) :=
  evalHom ((pullbackPushforwardAdjunction f).unit.app A) T s

theorem adjoint_value (g : (pullback f).obj A ⟶ P) (T : Y.Opens) (s : Sec A T) :
    evalHom ((pullbackPushforwardAdjunction f).homEquiv _ _ g) T s =
      evalHom g (f ⁻¹ᵁ T) (pullSection f A T s) := by
  rw [Adjunction.homEquiv_unit]
  rfl

theorem pull_basis {s : Sec A T} (h : Basis A T s) :
    Basis ((pullback f).obj A) (f ⁻¹ᵁ T) (pullSection f A T s) := by
  apply Tests.basis
  intro P hp
  let e := (pullbackPushforwardAdjunction f).homEquiv A P
  have d := test_one h (from_preimage f hp)
  constructor
  · intro a b ab
    apply e.injective
    apply d.injective
    exact (adjoint_value f a T s).trans (ab.trans (adjoint_value f b T s).symm)
  intro t
  obtain ⟨q,r⟩ := d.surjective t
  obtain ⟨g,rfl⟩ := e.surjective q
  exact ⟨g,(adjoint_value f g T s).symm.trans r⟩

theorem rank_pullback (h : RankOne A) : RankOne ((pullback f).obj A) := by
  apply rankOne_of_local
  intro p
  obtain ⟨T,hT,⟨e⟩⟩ := (rankOne_iff A).mp h (f p)
  exact ⟨f ⁻¹ᵁ T,hT,⟨(pull_basis f (basis_local e.symm (unit_basis T))).iso.symm⟩⟩

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.pull_basis
#print axioms ThetaSquare.Sections.rank_pullback
