import Windows

/-! Automorphisms of the scheme defined by a family of local subrings. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Functions
variable {X : TopCat} {F : Type} [Field F] (L : X → Subring F)
  (η : Generic X) (h : AffineCover (space L η))

def inverseImage (t : X ≃ₜ X) (U : Opens X) : Opens X :=
  ⟨t ⁻¹' U,t.continuous.isOpen_preimage _ U.isOpen⟩

variable (t : X ≃ₜ X) (σ : F ≃+* F) (w : ∀ p r, r ∈ L (t p) ↔ σ r ∈ L p)

def movedSections (w : ∀ p r, r ∈ L (t p) ↔ σ r ∈ L p) (U : Opens X) :
    ringOn L U ≃+* ringOn L (inverseImage t U) where
  toFun s := ⟨fun p => σ (s.val ⟨t p.val,p.property⟩),
    fun _ _ => congrArg σ (s.property.1 _ _),fun p => (w _ _).mp (s.property.2 ⟨t p.val,p.property⟩)⟩
  invFun r := ⟨fun p => σ.symm (r.val ⟨t.symm p.val,show t (t.symm p.val) ∈ U by
      rw [t.apply_symm_apply]; exact p.property⟩),
    fun _ _ => congrArg σ.symm (r.property.1 _ _),fun p => by
      have e := w (t.symm p.val)
      rw [t.apply_symm_apply] at e
      rw [e,σ.apply_symm_apply]
      exact r.property.2 ⟨t.symm p.val,show t (t.symm p.val) ∈ U by
        rw [t.apply_symm_apply]; exact p.property⟩⟩
  left_inv s := Subtype.ext (funext fun p => (σ.symm_apply_apply _).trans (s.property.1 _ p))
  right_inv r := Subtype.ext (funext fun p => (σ.apply_symm_apply _).trans (r.property.1 _ p))
  map_mul' _ _ := Subtype.ext (funext fun _ => map_mul σ _ _)
  map_add' _ _ := Subtype.ext (funext fun _ => map_add σ _ _)

def movedSpace (w : ∀ p r, r ∈ L (t p) ↔ σ r ∈ L p) : space L η ≅ space L η := by
  apply SheafedSpace.isoMk
  apply PresheafedSpace.isoOfComponents (TopCat.isoOfHomeo t)
  apply Iso.symm
  refine NatIso.ofComponents (fun U => (movedSections L t σ w U.unop).toCommRingCatIso) ?_
  intro V U i
  apply ConcreteCategory.hom_ext
  intro s
  rfl

def movedScheme (w : ∀ p r, r ∈ L (t p) ↔ σ r ∈ L p) :
    spaceScheme L η h ≅ spaceScheme L η h :=
  Scheme.fullyFaithfulForgetToLocallyRingedSpace.preimageIso
    (LocallyRingedSpace.isoOfSheafedSpaceIso (movedSpace L η t σ w))

include w in
theorem movedScheme_apply (p : X) : (movedScheme L η h t σ w).hom p = t p := rfl

include w in
theorem movedScheme_app (U : Opens X) (s : ringOn L U) :
    (movedScheme L η h t σ w).hom.app U s = movedSections L t σ w U s := rfl

end ThetaSquare.Functions
#print axioms ThetaSquare.Functions.movedScheme
