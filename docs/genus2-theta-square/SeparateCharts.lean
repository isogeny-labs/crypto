import BranchRatios
import Denominators

/-! A common positive exponent clears all the affine coordinates on every overlap. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

abbrev SurfaceIndex := Fin 4 × Option (Fin 7)

def extended : Option (Fin 7) → datumRing c
  | none => 1
  | some k => generator c k

variable (B : BranchPair c)

def lifted (t : SurfaceIndex) := embedAt c (center4 c B t.1) (extended c t.2)

theorem clear_row (i : Fin 4) (t : SurfaceIndex) :
    ∃ n : ℕ, ∃ r, embedAt c (center4 c B i) (ratio4 c B i t.1)^n * lifted c B t =
      embedAt c (center4 c B i) r := by
  apply clear_power
  intro d hd
  have a := (ratio_open c B i t.1 d).mp hd
  have w := (rep_embed c (center4 c B t.1)
    (readChart c (chart c (center4 c B i) d + center4 c B t.1)) (extended c t.2)).good c
  rw [chart_read c a] at w
  exact w

def ClearsRows (n : ℕ) : Prop :=
  ∀ i (t : SurfaceIndex), ∃ r, embedAt c (center4 c B i) r =
    (fourMer c B t.1)^n * lifted c B t / (fourMer c B i)^n

theorem uniform_power : ∃ n : ℕ, 0 < n ∧ ClearsRows c B n := by
  choose k a e using clear_row c B
  obtain ⟨m,h⟩ := Finite.bddAbove_range (fun t : Fin 4 × SurfaceIndex => k t.1 t.2)
  refine ⟨m+1,Nat.succ_pos _,fun i t => ?_⟩
  have w : k i t ≤ m + 1 := Nat.le_succ_of_le (h (Set.mem_range_self (i,t)))
  refine ⟨ratio4 c B i t.1 ^ (m+1-k i t) * a i t,?_⟩
  rw [map_mul,map_pow,← e i t,← mul_assoc,pow_sub_mul_pow _ w,ratio_embed,div_pow,
    div_mul_eq_mul_div]

variable {n : ℕ} (h : ClearsRows c B n)
include h

theorem ClearsRows.base (i j : Fin 4) :
    (h i (j,none)).choose = ratio4 c B i j ^ n := by
  apply embed_injective c (center4 c B i)
  rw [(h i (j,none)).choose_spec,map_pow,ratio_embed,div_pow]
  change _ * embedAt c _ 1 / _ = _
  rw [map_one,mul_one]

theorem ClearsRows.self (i : Fin 4) (k : Fin 7) :
    (h i (i,some k)).choose = generator c k := by
  apply embed_injective c (center4 c B i)
  rw [(h i (i,some k)).choose_spec]
  exact mul_div_cancel_left₀ _ (pow_ne_zero n (fourMer_ne c B i))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.uniform_power
