import CancelPole
import Denominators

/-! Extension past a finite union of theta translates. All the hypotheses
are local, including the ones along the curves passing through the center. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z y : Pic c} {f g : Pic c → K} {r s : Mer c}

theorem extend_single (a : Pic c)
    (h : ∀ᶠ y in 𝓝 z, y ∉ thetaAt c a → JGood c y r)
    (j : z ∈ thetaAt c a → ∀ᶠ y in alongTheta c a, JGood c y r) :
    JGood c z r := by
  by_cases m : z ∈ thetaAt c a
  · obtain ⟨e,k⟩ := equation_exists c a z
    have u := (k.at_center c).regular.rep c
    obtain ⟨n,q⟩ := local_power c (r := r) (u.good c) (by
      filter_upwards [h,u.near c,k.support c] with y f v b t
      exact f (fun o => (v.unit_iff c).mp t (b.mpr o)))
    exact k.cancel_power c u (j m) n q
  exact h.self_of_nhds m

theorem extend_finite (l : List (Pic c))
    (h : ∀ᶠ y in 𝓝 z, (∀ a ∈ l, y ∉ thetaAt c a) → JGood c y r)
    (j : ∀ a ∈ l, z ∈ thetaAt c a → ∀ᶠ y in alongTheta c a, JGood c y r) :
    JGood c z r := by
  induction l with
  | nil => exact h.self_of_nhds (by simp)
  | cons a l ih =>
    apply ih _ fun b m => j b (List.mem_cons_of_mem a m)
    have w : ∀ᶠ y in 𝓝 z, y ∈ thetaAt c a → ∀ᶠ u in alongTheta c a, JGood c u r := by
      by_cases k : z ∈ thetaAt c a
      · exact Eventually.of_forall fun _ _ => j a (by simp) k
      exact ((closed_thetaAt c a).isOpen_compl.eventually_mem k).mono fun _ b p => (b p).elim
    filter_upwards [eventually_eventually_nhds.mpr h,w] with y g m q
    apply extend_single c a _ m
    have v : ∀ᶠ u in 𝓝 y, ∀ b ∈ l, u ∉ thetaAt c b := by
      exact (eventually_all_finite l.finite_toSet).mpr fun b hb =>
        (closed_thetaAt c b).isOpen_compl.eventually_mem (q b hb)
    filter_upwards [g,v] with u a' b' t
    exact a' (by simpa only [List.forall_mem_cons] using And.intro t b')

theorem unit_extend (l : List (Pic c)) (n : r ≠ 0)
    (h : ∀ᶠ y in 𝓝 z, (∀ a ∈ l, y ∉ thetaAt c a) → JUnit c y r)
    (j : ∀ a ∈ l, z ∈ thetaAt c a → ∀ᶠ y in alongTheta c a, JUnit c y r) :
    JUnit c z r := by
  refine ⟨n,extend_finite c l ?_ ?_,extend_finite c l ?_ ?_⟩
  · exact h.mono fun _ u v => (u v).2.1
  · exact fun a m k => (j a m k).mono fun _ u => u.2.1
  · exact h.mono fun _ u v => (u v).2.2
  · exact fun a m k => (j a m k).mono fun _ u => u.2.2

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.unit_extend
