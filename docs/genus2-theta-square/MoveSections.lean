import SurfaceModule

/-! The section map for a biregular change of coordinates on the surface. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions
namespace BiRegular
variable {t : Pic c ≃ₜ Pic c} (h : BiRegular c t) (D : Cartier c)

theorem good_iff (z : Pic c) (r : Mer c) :
    JGood c (t z) r ↔ JGood c z (h.field c r) := by
  have e := h.local_iff c (classicalPoint c z) r
  change r ∈ surfaceRing c (ZPoint.move t (ZPoint.point z)) ↔ _ at e
  rw [ZPoint.move_point] at e
  change r ∈ surfaceRing c (classicalPoint c (t z)) ↔ _ at e
  rw [surface_classical,surface_classical] at e
  exact e

theorem germ_iff (z : Pic c) (r : Mer c) :
    cartierGerm c D (t z) r ↔ cartierGerm c (h.onData c D) z (h.field c r) := by
  rw [cartierGerm,cartierGerm,good_iff c h,map_mul,factor_pull,h.field_act]

def shiftedOpen (t : Pic c ≃ₜ Pic c) (U : JOpen c) : JOpen c :=
  Functions.inverseImage (X := SurfaceCat c) (ZPoint.move t) U

theorem shifted_mem (U : JOpen c) (z : Pic c) :
    classicalPoint c z ∈ shiftedOpen c t U ↔ classicalPoint c (t z) ∈ U := by
  change ZPoint.move t (ZPoint.point z) ∈ U ↔ _
  rw [ZPoint.move_point]
  rfl

def back (t : Pic c ≃ₜ Pic c) (U : JOpen c) (q : U) : shiftedOpen c t U :=
  ⟨(ZPoint.move t).symm q.val,show ZPoint.move t ((ZPoint.move t).symm q.val) ∈ U by
    rw [Homeomorph.apply_symm_apply]; exact q.property⟩

theorem inverse_germ (U : JOpen c) (s : surfaceSections c (h.onData c D) (shiftedOpen c t U))
    (z : Pic c) (hz : classicalPoint c z ∈ U) :
    cartierGerm c D z ((h.field c).symm (s.val (back c t U ⟨_,hz⟩))) := by
  have q := (shifted_mem c (t := t) U (t.symm z)).mpr (by rwa [t.apply_symm_apply])
  have a := s.property.2 _ q
  rw [s.property.1 _ (back c t U ⟨_,hz⟩)] at a
  have v := (h.germ_iff c D (t.symm z) ((h.field c).symm (s.val (back c t U ⟨_,hz⟩)))).mpr
    (by rwa [RingEquiv.apply_symm_apply])
  rwa [t.apply_symm_apply] at v

def moveSections (U : JOpen c) :
    surfaceSections c D U ≃ surfaceSections c (h.onData c D) (shiftedOpen c t U) where
  toFun s := ⟨fun p => h.field c (s.val ⟨ZPoint.move t p.val,p.property⟩),
    fun _ _ => congrArg (h.field c) (s.property.1 _ _),fun z hz => by
      apply (h.germ_iff c D z _).mp
      exact (s.property.1 _ ⟨_,(shifted_mem c U z).mp hz⟩).symm ▸
        s.property.2 (t z) ((shifted_mem c U z).mp hz)⟩
  invFun s := ⟨fun p => (h.field c).symm (s.val (back c t U p)),
    fun _ _ => congrArg (h.field c).symm (s.property.1 _ _),h.inverse_germ c D U s⟩
  left_inv s := Subtype.ext (funext fun q =>
    ((h.field c).symm_apply_apply _).trans (s.property.1 _ q))
  right_inv s := Subtype.ext (funext fun q =>
    ((h.field c).apply_symm_apply _).trans (s.property.1 _ q))

end BiRegular
end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.BiRegular.moveSections
