import Frames
import ECDLP.L76_RootMath

namespace P61Call
open CostBridge

/-- Primality for the public modulus without a trial-division assumption. -/
theorem prime : modulus.Prime := by
  apply lucas_lehmer_sufficiency 61 (by decide)
  apply (LucasLehmer.residue_eq_zero_iff_sMod_eq_zero 61 (by decide)).2
  decide +kernel

/-- The integer root used by the published length test, including equality. -/
theorem root : sInf {b : ℕ | modulus ≤ b ^ 7} = 421 := by
  exact (ECDLP.L76.cseq_final modulus 7 9 (by decide) (by decide) (by decide)).symm.trans
    (by decide)

theorem width : 7 * (Nat.size (sInf {b : ℕ | modulus ≤ b ^ 7}) + 1) = 70 := by
  rw [root]
  decide

end P61Call
#print axioms P61Call.prime
#print axioms P61Call.root
#print axioms P61Call.width
