import FieldChecks
import ECDLPv2.L109_CountChallenge

namespace P61Call
open CostBridge

private theorem excludes (n : ℕ) (hn : n < 421) (tail rest : List Bool) :
    ¬ List.IsPrefix (true :: true :: true :: tail)
      ((List.range (Nat.size 421)).reverse.map n.testBit ++ rest) := by
  change ¬ List.IsPrefix _ (n.testBit 8 :: n.testBit 7 :: n.testBit 6 :: _)
  rintro ⟨xs, eq⟩
  simp only [List.cons_append, List.cons.injEq] at eq
  obtain ⟨h8, h7, h6, -⟩ := eq
  norm_num [Nat.testBit_eq_decide_div_mod_eq] at h8 h7 h6
  omega

/-- The first three bits of a nine-bit coordinate cannot all be set below 421. -/
theorem emptyCount (a b x y : ℕ) (tail : List Bool) :
    ECDLP109.count 7 (modulus, a, b, x, y, true :: true :: true :: tail) = 0 := by
  apply (ECDLP109.count_eq_zero_iff _ _).2
  apply Set.eq_empty_of_forall_notMem
  intro s
  simp only [ECDLP109.strings, dite_eq_left prime, root, Set.mem_ofPred_eq]
  rintro ⟨-, P, rfl, hpre, small, -⟩
  rw [List.ofFn_succ, List.flatten_cons, List.append_assoc] at hpre
  exact excludes _ (small 0).2 tail _ hpre

end P61Call
#print axioms P61Call.emptyCount
