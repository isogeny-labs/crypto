import FieldChecks

namespace P61Call
open CostBridge

def admissible (a b x y : ℕ) : Prop :=
  1 ≤ (4 * a ^ 3 + 27 * b ^ 2) % modulus ∧
    (y * y) % modulus = (x ^ 3 + a * x + b) % modulus

/-- Public P-61 fixture as referenced in PR #5289. -/
def ca := modulus - 3
def cb : ℕ := 0x54aa66b458b77ec
def px : ℕ := 0x112c917afe3d4fd3
def py : ℕ := 0x0ef721929b08bfaa

theorem point : admissible ca cb px py := by
  unfold admissible
  decide

theorem altered : ¬ admissible ca cb px (py+1) := by
  unfold admissible
  decide

def sample (π : List Bool) : ECDLP.Inst := (modulus, ca, cb, px, py, π)

theorem sizes (π : List Bool) :
    (ECDLP.enc (sample π)).length = 307 + π.length ∧
    lengthAt ca cb px py π = 303 + π.length := by
  constructor
  · unfold sample
    rw [ECDLP.enc, List.length_append, List.length_map]
    exact congrArg (· + π.length) (by decide +kernel)
  · unfold lengthAt
    have h : Nat.size modulus + Nat.size (ca % modulus) + Nat.size (cb % modulus) +
        Nat.size (px % modulus) + Nat.size (py % modulus) = 302 := by decide
    omega

end P61Call
#print axioms P61Call.point
#print axioms P61Call.altered
#print axioms P61Call.sizes
