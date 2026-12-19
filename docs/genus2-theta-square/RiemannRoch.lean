import Filtered
import LineLaw

/-! Global sections of arbitrary line bundles on the completed quintic. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] [CharZero K] [IsAlgClosed K] (c : Model K)

def invariant (M : (scheme c).Modules) (h : RankOne M) :=
  lineClasses c (lineClass M h)

theorem invariant_iso (M N : (scheme c).Modules) (m : RankOne M) (n : RankOne N) :
    invariant c M m = invariant c N n ↔ Nonempty (M ≅ N) :=
  (lineClasses c).injective.eq_iff.trans (lineClass_eq M N m n)

theorem normalized (x : Pic c) :
    ∃ p q : Points c, Reduced c p q ∧ -(abel c p + abel c q) = x := by
  by_cases hx : x = 0
  · exact ⟨none,none,Or.inl rfl,by simp [abel,hx]⟩
  obtain ⟨p,q,h⟩ := covers c (-x)
  refine ⟨p,q,Or.inr (Or.inr ?_),by rw [h,neg_neg]⟩
  intro he
  rw [← he,neg_bar,add_neg_cancel] at h
  exact neg_ne_zero.mpr hx h.symm

variable (M : (scheme c).Modules) (m : RankOne M)

def compareSections (p q : Points c) (red : Reduced c p q) (d : ℤ)
    (h : invariant c M m = (-(abel c p + abel c q),d)) :
    (sections c p q red d) ≃ₗ[K] (Hzero c M : Type) := by
  let x := filtered c p q d
  have e : invariant c (lineModule c x) (lineRank c x) = invariant c M m :=
    (lineClasses_bundle c x).trans ((filtered_class c p q d).trans h.symm)
  let a := ((invariant_iso c _ _ _ _).mp e).some
  exact (filteredEquiv c p q red d).trans (isoK (scalars c) a).toLinearEquiv

include m in
theorem finiteSections : Module.Finite K (Hzero c M) := by
  obtain ⟨p,q,r,h⟩ := normalized c (invariant c M m).1
  let d := (invariant c M m).2
  let e := compareSections c M m p q r d (Prod.ext h.symm rfl)
  let _ (n : ℕ) : Module.Finite K (degreeLT K n) :=
    Module.Finite.equiv (degreeLTEquiv K n).symm
  have : Module.Finite K (sections c p q r d) := by
    unfold sections
    exact Module.Finite.range _
  exact Module.Finite.equiv e

theorem globalDimension (p q : Points c) (red : Reduced c p q) (d : ℤ)
    (h : invariant c M m = (-(abel c p + abel c q),d)) :
    Module.finrank K (Hzero c M) = bound (d - weight c p q) + bound (d + weight c p q - 5) :=
  (compareSections c M m p q red d h).finrank_eq.symm.trans (dimension c p q red d)

/-- The complementary class is the class of 2W minus the given class. -/
theorem globalRiemannRoch (N : (scheme c).Modules) (n : RankOne N)
    (h : invariant c M m + invariant c N n = (0,2)) :
    (Module.finrank K (Hzero c M) : ℤ) - Module.finrank K (Hzero c N) =
      (invariant c M m).2 - 1 := by
  obtain ⟨p,q,r,k⟩ := normalized c (invariant c M m).1
  let d := (invariant c M m).2
  have l : invariant c N n = (-(abel c (bar c p) + abel c (bar c q)),2-d) := by
    obtain ⟨a,b⟩ := Prod.ext_iff.mp h
    change (invariant c M m).1 + (invariant c N n).1 = 0 at a
    change d + (invariant c N n).2 = 2 at b
    refine Prod.ext ?_ (show (invariant c N n).2 = 2 - d by omega)
    change (invariant c N n).1 = -(abel c (bar c p) + abel c (bar c q))
    rw [neg_bar,neg_bar,← neg_add,k]
    exact eq_neg_of_add_eq_zero_right a
  rw [← (compareSections c M m p q r d (Prod.ext k.symm rfl)).finrank_eq,
    ← (compareSections c N n _ _ (reduced_bar c p q r) (2-d) l).finrank_eq]
  exact riemannRoch c p q r d

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.finiteSections
#print axioms ThetaSquare.Quintic.globalRiemannRoch
