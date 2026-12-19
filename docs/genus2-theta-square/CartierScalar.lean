import CartierDomains

/-! A module isomorphism is multiplication by a single rational function. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions
variable {D E : Cartier c} (e : ModuleData.Change (surfaceData c D) (surfaceData c E))

def imageSection (U : JOpen c) (s : surfaceSections c D U) :
    surfaceSections c E U := e.app U s

theorem cartier_scalar :
    ∃ u : Mer c, ∀ U (s : surfaceSections c D U) (p : U),
      (imageSection c e U s).val p = u * s.val p := by
  let A := sectionDomain c D 1
  let t := fixedSection c D 1 A le_rfl
  let a : A := ⟨(genericJ c).pt,domain_generic c D 1⟩
  refine ⟨(imageSection c e A t).val a,?_⟩
  intro U s p
  let W := (U ⊓ A) ⊓ sectionDomain c 1 (s.val p)
  have i : W ≤ U := le_trans inf_le_left inf_le_left
  have j : W ≤ A := le_trans inf_le_left inf_le_right
  let b : W := ⟨(genericJ c).pt,⟨(genericJ c).common U p,a.property⟩,domain_generic c 1 _⟩
  let r : (presheaf (X := SurfaceCat c) (surfaceRing c) ⋙ forget₂ CommRingCat RingCat).obj (op W) :=
    fixedScalar c (s.val p) W inf_le_right
  have h : (surfaceData c D).res i s = r • (surfaceData c D).res j t := by
    apply Subtype.ext
    funext q
    change s.val ⟨_,i q.property⟩ = s.val p * 1
    rw [mul_one]
    exact s.property.1 _ _
  have g := e.smul W r ((surfaceData c D).res j t)
  rw [← h,e.natural i s,e.natural j t] at g
  have v := congrArg (fun l : surfaceSections c E W => l.val b) g
  change (imageSection c e U s).val ⟨_,i b.property⟩ =
    s.val p * (imageSection c e A t).val ⟨_,j b.property⟩ at v
  rw [(imageSection c e U s).property.1 _ p,(imageSection c e A t).property.1 _ a,mul_comm] at v
  exact v

include e in
theorem cartier_germs :
    ∃ u : Mer c, ∀ z : Pic c, (∀ a, cartierGerm c D z a → cartierGerm c E z (u*a)) ∧
      ∀ b, cartierGerm c E z b → ∃ a, cartierGerm c D z a ∧ u*a = b := by
  obtain ⟨u,h⟩ := cartier_scalar c e
  refine ⟨u,fun z => ⟨?_,?_⟩⟩
  · intro a ha
    let U := sectionDomain c D a
    let s := fixedSection c D a U le_rfl
    have b := (imageSection c e U s).property.2 z ((domain_test c D a z).mpr ha)
    rw [h] at b
    exact b
  intro b hb
  let U := sectionDomain c E b
  let w := (domain_test c E b z).mpr hb
  obtain ⟨s,hs⟩ := (e.app U).surjective (fixedSection c E b U le_rfl)
  let a : surfaceSections c D U := s
  refine ⟨a.val ⟨_,w⟩,a.property.2 z w,?_⟩
  rw [← h]
  exact congrArg (fun l : surfaceSections c E U => l.val ⟨_,w⟩) hs

end ThetaSquare.Quintic
