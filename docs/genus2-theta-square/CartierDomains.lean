import CartierTransport

/-! Maximal domain of a rational section, including the common generic point. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions
variable (D : Cartier c) (r : Mer c)

theorem change_factor {x z : Pic c}
    (e : JUnit c z (localFactor c D x / localFactor c D z)) :
    JGood c z (localFactor c D x * r) ↔ cartierGerm c D z r := by
  rw [cartierGerm,good_times_unit c e (r := localFactor c D z * r),
    ← mul_assoc,div_mul_cancel₀ _ (factor_ne c D z)]

theorem cartier_open : IsOpen {z | cartierGerm c D z r} := by
  apply isOpen_iff_mem_nhds.mpr
  intro z a
  exact ((compatible c D z).and (JGood.near c a)).mono fun _ h =>
    (change_factor c D r h.1).mp h.2

def sectionDomain : JOpen c := ⟨_,ZPoint.open_touch (cartier_open c D r)⟩

theorem domain_test (z : Pic c) :
    classicalPoint c z ∈ sectionDomain c D r ↔ cartierGerm c D z r :=
  ZPoint.point_touch (cartier_open c D r) z

theorem domain_generic : (genericJ c).pt ∈ sectionDomain c D r := by
  have e := (compatible c D 0).filter_mono (gen_le c 0)
  obtain ⟨z,u,v⟩ := (e.and (gen_good c (localFactor c D 0 * r))).exists
  exact ⟨z,Set.mem_univ _,(change_factor c D r u).mp v⟩

def fixedSection (U : JOpen c) (i : U ≤ sectionDomain c D r) : surfaceSections c D U :=
  ⟨fun _ => r,fun _ _ => rfl,fun z hz => (domain_test c D r z).mp (i hz)⟩

def fixedScalar (U : JOpen c) (i : U ≤ sectionDomain c 1 r) :
    ringOn (surfaceRing c) U :=
  ⟨fun _ => r,(on_classical c U _ (fun _ _ => rfl)).mpr
    (fun z hz => (cartierGerm_one c z r).mp ((domain_test c 1 r z).mp (i hz)))⟩

end ThetaSquare.Quintic
