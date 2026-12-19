import ClearScalar

/-! A single exponent works throughout a quasi-compact open. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
namespace PLine
variable {L M : PLine S} {v w : FieldPoint S → K}

theorem frame_pow (L : PLine S) (n : ℕ) (p q : FieldPoint S) :
    (L ^ n).frame p q = (L.frame p q)^n := by
  simp [frame]

theorem RegularAt.pow (h : L.RegularAt v p) (n : ℕ) :
    (L^n).RegularAt (fun q => v q ^ n) p := by
  simp only [RegularAt,frame_pow,← div_pow]
  exact ScalarAt.pow h n

theorem RegularAt.clear [IsAlgClosed K] [LocallyOfFiniteType S.hom]
    [AlgebraicGeometry.IsReduced S.left] (h : L.RegularAt v p)
    (j : ∀ᶠ q in 𝓝 p, v q ≠ 0 → M.RegularAt w q) :
    ∃ n : ℕ, (L^n * M).RegularAt (fun q => v q^n * w q) p := by
  have r : ∀ᶠ q in 𝓝 p, v q / L.frame p q ≠ 0 →
      ScalarAt (fun x => w x / M.frame p x) q := by
    filter_upwards [M.regular_frame p,j] with q t e i
    exact (e (fun b => i (by rw [b,zero_div]))).ratio t (M.frame_ne _ _)
  obtain ⟨n,o⟩ := clear_scalar h r
  refine ⟨n,o.congr (Eventually.of_forall fun q => ?_)⟩
  change (v q / L.frame p q)^n * (w q / M.frame p q) =
    v q^n * w q / ((L^n).frame p q * M.frame p q)
  rw [div_pow,div_mul_div_comm,frame_pow]

theorem clear_open [IsAlgClosed K] [LocallyOfFiniteType S.hom]
    [AlgebraicGeometry.IsReduced S.left] {D : Set (FieldPoint S)} (o : IsOpen D) (k : IsCompact D)
    (h : ∀ p ∈ D, L.RegularAt v p) (j : ∀ p ∈ D, v p ≠ 0 → M.RegularAt w p) :
    ∃ n : ℕ, ∀ p ∈ D, (L^n * M).RegularAt (fun q => v q^n * w q) p := by
  let V (n : ℕ) := {p | p ∈ D ∧ (L^n * M).RegularAt (fun q => v q^n * w q) p}
  have m : Monotone V := by
    apply monotone_nat_of_le_succ
    intro n p i
    refine ⟨i.1,?_⟩
    simpa only [pow_succ',mul_assoc] using (h p i.1).mul i.2
  have u (n : ℕ) : IsOpen (V n) := isOpen_iff_mem_nhds.mpr fun p i =>
    (o.eventually_mem i.1).and i.2.near
  have v' : D ⊆ ⋃ n, V n := by
    intro p i
    obtain ⟨n,z⟩ := (h p i).clear ((o.eventually_mem i).mono j)
    exact Set.mem_iUnion.mpr ⟨n,i,z⟩
  obtain ⟨n,t⟩ := k.elim_directed_cover V u v' m.directed_le
  exact ⟨n,fun _ i => (t i).2⟩

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.PLine.clear_open
