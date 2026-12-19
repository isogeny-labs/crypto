import Vanishing
import ProjectionIntegral

/-! Strictness of projection along a chain through the distinct-root open. -/
noncomputable section
open Polynomial ThetaSquare.Affine TopologicalSpace
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
def projectRing : planeRing c →+* datumRing c :=
  (Subalgebra.inclusion (plane_sub c)).toRingHom

def projectedIdeal (P : Set (Datum c)) := Ideal.comap (projectRing c) (vanish (datumRing c) P)

theorem scaled_element {f : datumRing c} (h : Bounded c f.val) :
    ∃ g : datumRing c, (projectRing c).IsIntegralElem g ∧
      ∃ n : ℕ, g.val = disc c ^ n * f.val := by
  obtain ⟨n,p⟩ := h
  let g : datumRing c := ⟨_,(datumRing c).mul_mem
    ((datumRing c).pow_mem (plane_sub c (disc_mem c)) n) f.property⟩
  refine ⟨g,?_,n,rfl⟩
  exact RingHom.IsIntegralElem.of_map (g := (datumRing c).val.toRingHom)
    (show Function.Injective _ from Subtype.val_injective) p

variable [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem locus_strict {P Q : Set (Datum c)} (a : P ⊆ Q) (b : ¬ Q ⊆ P) (h : IsClosed P)
    (k : IsIrreducible Q) {d : Datum c} (m : d ∈ Q) (ne : disc c d ≠ 0) :
    projectedIdeal c Q < projectedIdeal c P := by
  obtain ⟨t,ht,hp⟩ := Set.not_subset.mp b
  obtain ⟨f,hf,nf⟩ := affine_separate (datumRing c) h hp
  obtain ⟨g,e,n,w⟩ := scaled_element c (f := f) (bounded_all c f.property)
  have hg : g ∈ vanish (datumRing c) P := by
    intro u hu
    rw [w,Pi.mul_apply,hf u hu,mul_zero]
  let r : datumRing c := ⟨_,plane_sub c (disc_mem c)⟩
  obtain ⟨z,hz,p,q⟩ := k.isPreirreducible _ _ (nonvanishing_open _ r) (nonvanishing_open _ f)
    ⟨d,m,ne⟩ ⟨t,ht,nf⟩
  have hn : g ∉ vanish (datumRing c) Q := by
    intro u
    have j := u z hz
    rw [w,Pi.mul_apply,Pi.pow_apply] at j
    exact mul_ne_zero (pow_ne_zero n p) q j
  obtain ⟨poly,hpoly,eq⟩ := e
  have := vanish_prime (datumRing c) k
  have hle : vanish (datumRing c) Q ≤ vanish (datumRing c) P :=
    fun _ he z hz => he z (a hz)
  exact Ideal.comap_lt_comap_of_root_mem_sdiff hle ⟨hg,hn⟩ (map_monic_ne_zero hpoly)
    (by rw [eq]; exact Ideal.zero_mem _)

theorem chart_strict {P Q : IrreducibleCloseds (Pic c)} (h : P < Q)
    (b : Pic c) {d : Datum c} (hd : chart c b d ∈ P) (ne : disc c d ≠ 0) :
    projectedIdeal c ((chart c b) ⁻¹' (Q : Set (Pic c))) <
      projectedIdeal c ((chart c b) ⁻¹' (P : Set (Pic c))) := by
  have k := chart_open c b
  have m : (Q : Set (Pic c)) ∩ Set.range (chart c b) |>.Nonempty :=
    ⟨_,h.le hd,d,rfl⟩
  refine locus_strict c (Set.preimage_mono h.le) ?_ (P.isClosed.preimage k.continuous)
    (Q.isIrreducible.preimage k m) (d := d) (h.le hd) ne
  obtain ⟨x,hx⟩ := Set.not_subset.mp (show ¬ (Q : Set (Pic c)) ⊆ P from h.not_ge)
  obtain ⟨_,hz,⟨z,rfl⟩,n⟩ := Q.isIrreducible.isPreirreducible _ _ k.isOpen_range
    P.isClosed.isOpen_compl m ⟨x,hx⟩
  exact fun e => n (e (show z ∈ (chart c b) ⁻¹' (Q : Set (Pic c)) from hz))

end ThetaSquare.Quintic
