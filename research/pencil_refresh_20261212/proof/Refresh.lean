import Std
namespace Refresh

-- F(k) = scale * sum_{i=1..k} 1/(i+1).
theorem oneStep (F : Nat → Nat) (scale : Nat)
    (slope : ∀ k, (k+2) * (F (k+1) - F k) ≤ scale)
    (k j : Nat) (down : j ≤ k) (two : k ≤ j+2) :
    k * (F k - F j) ≤ (k-j) * scale := by
  have a := slope j
  have b : (j+1+2)*(F (j+2)-F (j+1)) ≤ scale := slope (j+1)
  have cases : k = j ∨ k = j+1 ∨ k = j+2 := by omega
  rcases cases with rfl | rfl | rfl
  · simp
  · have u := Nat.mul_le_mul_right (F (j+1) - F j) (show j+1 ≤ j+2 by omega)
    rw [show j+1-j = 1 by omega, Nat.one_mul]
    omega
  · have u := Nat.mul_le_mul_right (F (j+2) - F (j+1)) (show j+2 ≤ j+1+2 by omega)
    have v := Nat.mul_le_mul_left (j+2)
      (show F (j+2) - F j ≤ F (j+1) - F j + (F (j+2) - F (j+1)) by omega)
    rw [Nat.mul_add] at v
    rw [show j+2-j = 2 by omega]
    omega

def total {E : Type} (es : List E) (f : E → Nat) := (es.map f).sum

theorem drift (F : Nat → Nat) (scale k : Nat)
    (slope : ∀ k, (k+2) * (F (k+1) - F k) ≤ scale)
    {E : Type} (es : List E) (next : E → Nat)
    (ok : ∀ e, next e ≤ k ∧ k ≤ next e+2)
    (touch : total es (fun e => k - next e) ≤ k) :
    total es (fun e => F k - F (next e)) ≤ scale := by
  have sumBound : k * total es (fun e => F k - F (next e)) ≤
      total es (fun e => k - next e) * scale := by
    clear touch
    induction es with
    | nil => simp [total]
    | cons e es ih =>
      have a := oneStep F scale slope k (next e) (ok e).1 (ok e).2
      simp only [total, List.map_cons, List.sum_cons] at *
      rw [Nat.mul_add, Nat.add_mul]
      exact Nat.add_le_add a ih
  by_cases z : k = 0
  · subst k
    have eq : (fun e => F 0 - F (next e)) = (fun _ => 0) := by
      funext e
      have a := ok e
      simp [show next e = 0 by omega]
    rw [eq]
    clear sumBound touch
    induction es <;> simp_all [total]
  · exact Nat.le_of_mul_le_mul_left
      (Nat.le_trans sumBound (Nat.mul_le_mul_right scale touch)) (by omega)

-- A state can retain all receipts and a fixed random tape. A stopped
-- policy has dummy branches with no decrement.
variable {S E : Type}
def gain (F : Nat → Nat) (count : S → Nat) (go : S → E → S)
    (es : List E) : Nat → S → Nat
  | 0, _ => 0
  | n+1, s => total es (fun e =>
      (F (count s) - F (count (go s e))) * es.length^n +
      gain F count go es n (go s e))

theorem budget (F : Nat → Nat) (scale : Nat)
    (slope : ∀ k, (k+2) * (F (k+1) - F k) ≤ scale)
    (count : S → Nat) (go : S → E → S) (es : List E)
    (ok : ∀ s e, count (go s e) ≤ count s ∧ count s ≤ count (go s e)+2)
    (touch : ∀ s, total es (fun e => count s - count (go s e)) ≤ count s)
    (n : Nat) (s : S) :
    es.length * gain F count go es n s ≤ n * scale * es.length^n := by
  induction n generalizing s with
  | zero => simp [gain]
  | succ n ih =>
    let f := fun e => F (count s) - F (count (go s e))
    have d : total es f ≤ scale :=
      drift F scale (count s) slope es (fun e => count (go s e)) (ok s) (touch s)
    let p := es.length
    have sub (xs : List E) :
        p * total xs (fun e => f e * p^n + gain F count go es n (go s e)) ≤
        p * (total xs f * p^n) + xs.length * (n * scale * p^n) := by
      induction xs with
      | nil => simp [total]
      | cons x xs hx =>
        simp only [total, List.map_cons, List.sum_cons, List.length_cons] at *
        have b : p * gain F count go es n (go s x) ≤ n * scale * p^n := ih _
        rw [Nat.mul_add p (_ + _), Nat.mul_add p (f x * _), Nat.add_mul,
            Nat.mul_add p (f x * _), Nat.add_mul xs.length, Nat.one_mul]
        omega
    rw [gain]
    apply Nat.le_trans (sub es)
    have h := Nat.mul_le_mul_left p (Nat.mul_le_mul_right (p^n) d)
    apply Nat.le_trans (Nat.add_le_add h (Nat.le_refl _))
    dsimp [p]
    rw [Nat.pow_succ]
    grind
end Refresh
#print axioms Refresh.budget
