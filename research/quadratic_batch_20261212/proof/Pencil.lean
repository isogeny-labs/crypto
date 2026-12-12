import Std
open Lean.Grind
namespace Pencil
variable {K : Type} [Field K]

def value (b c x : K) := x*x - b*x + c
def roots (b c x y : K) := x ≠ y ∧ value b c x = 0 ∧ value b c y = 0

theorem receipt (b c x y : K) :
    roots b c x y ↔ x ≠ y ∧ x+y = b ∧ x*y = c := by
  unfold roots value
  constructor
  · rintro ⟨ne,hx,hy⟩
    have hz : (x-y)*(x+y-b) = 0 := by grind
    have h : x+y = b := by
      have aux : x-y ≠ 0 := by grind
      grind
    exact ⟨ne,h,by grind⟩
  · rintro ⟨ne,h,k⟩
    exact ⟨ne,by grind,by grind⟩

-- S is the set of allowed linear coefficients, c ranges over the field.
def edge (S : K → Prop) (x y : K) := ∃ b c, S b ∧ roots b c x y
inductive Walk (S : K → Prop) : K → K → Prop
  | stay (x) : Walk S x x
  | step {x y z} : Walk S x y → edge S y z → Walk S x z

theorem reflect (S : K → Prop) (x y b : K)
    (h : Walk S x y) (hb : S b) : Walk S x (b-y) := by
  by_cases he : y = b-y
  · rw [← he]; exact h
  · exact .step h ⟨b, y*(b-y), hb, (receipt ..).mpr ⟨he,by grind,rfl⟩⟩

theorem one (b x y : K) :
    Walk (fun a => a = b) x y ↔ y = x ∨ y = b-x := by
  constructor
  · intro w
    induction w with
    | stay => exact .inl rfl
    | step _ edge ih =>
      obtain ⟨a,c,ha,h⟩ := edge
      have eq := ((receipt ..).mp h).2.1
      change a = b at ha
      grind
  · rintro (rfl | rfl)
    · exact .stay _
    · exact reflect _ _ _ _ (.stay _) rfl

def copies (K : Type) [Field K] : Nat → K
  | 0 => 0
  | n+1 => copies K n + 1

theorem translate (S : K → Prop) (a b x : K) (ha : S a) (hb : S b) (n : Nat) :
    Walk S x (x + (copies K n)*(b-a)) := by
  induction n with
  | zero =>
    have eq : x + (copies K 0)*(b-a) = x := by rw [copies]; grind
    rw [eq]
    exact .stay x
  | succ n ih =>
    have h := reflect S x _ b (reflect S x _ a ih ha) hb
    have eq : x + (copies K (n+1))*(b-a) =
        b - (a - (x + (copies K n)*(b-a))) := by rw [copies]; grind
    rw [eq]
    exact h

theorem two (primeField : ∀ z : K, ∃ n : Nat, (copies K n) = z)
    (a b x y : K) (distinct : a ≠ b) :
    Walk (fun d => d = a ∨ d = b) x y := by
  obtain ⟨n,hn⟩ := primeField ((y-x)/(b-a))
  have nz : b-a ≠ 0 := by grind
  have eq : x + (copies K n)*(b-a) = y := by grind
  have w := translate (fun d => d = a ∨ d = b) a b x (.inl rfl) (.inr rfl) n
  rw [eq] at w
  exact w
end Pencil
#print axioms Pencil.receipt
#print axioms Pencil.one
#print axioms Pencil.two
