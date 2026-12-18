import Divisors
import Witness

/-! Recover conjugation on functions and classes from Frobenius on one sheet. -/
namespace ThetaWitness
open Lean.Grind ThetaCover ThetaCover.Sheets

variable {g : Diagram} {d : Fin 3}

namespace SheetMap
variable {L : Type} [IntModule L]

/-- The image of the first sheet can have different offsets over different
    base points. Rotate by the signed sheet index for the other two. -/
def transport (d : Fin 3) (first : L → Sheets L) (x : Sheets L) : Sheets L :=
  let a := first x.1
  let b := first x.2.1
  let c := first x.2.2
  if d = 1 then sum (sum a (rotate (rotate b))) (rotate c)
  else sum (sum a (rotate b)) (rotate (rotate c))

theorem turn (first : L → Sheets L) (x : Sheets L) :
    transport d first (rotate x) =
      if d = 1 then rotate (transport d first x)
      else rotate (rotate (transport d first x)) := by
  by_cases e : d = 1 <;>
    simp only [transport,e,ite_true,ite_false,rotate,sum,Prod.mk.injEq] <;> grind

theorem reverse (first : L → Sheets L) (x : Sheets L) :
    transport d first (if d = 1 then rotate x else rotate (rotate x)) =
      rotate (transport d first x) := by
  by_cases e : d = 1 <;> simp only [e,ite_true,ite_false,turn]
  rfl

theorem total (first : L → Sheets L) (a : L) :
    transport d first (diag a) = diag ((first a).1+(first a).2.1+(first a).2.2) := by
  by_cases e : d = 1 <;>
    simp only [transport,e,ite_true,ite_false,rotate,sum,diag,Prod.mk.injEq] <;> grind

end SheetMap

open SheetMap

/-- The common transport on the two Picard groups and the function field.
    The action on classes is specified on degree-zero representatives. -/
structure BaseAction (h : Divisors g) (d : Fin 3) (F : g.Z → g.Z) (FA : g.A → g.A) where
  represent : ∀ x, ∃ a, h.deg a = 0 ∧ h.down a = x
  add : ∀ a b, h.deg a = 0 → h.deg b = 0 → h.down (a+b) = h.down a + h.down b
  principal : ∀ {f a}, f ≠ 0 → h.c.σ f = f → h.div f = diag a → h.down a = 0
  first : h.L → Sheets h.L
  degreeFirst : ∀ a, degree h.deg (first a) = h.deg a
  upstairs : ∀ x, degree h.deg x = 0 → h.up (transport d first x) = F (h.up x)
  downstairs : ∀ a, h.deg a = 0 →
    h.down ((first a).1+(first a).2.1+(first a).2.2) = FA (h.down a)
  φ : h.K → h.K
  plus : ∀ f t, φ (f+t) = φ f + φ t
  mul : ∀ f t, φ (f*t) = φ f * φ t
  constants : ∀ {c}, c ≠ 0 → h.div c = diag 0 → φ c = c ^ p.toNat
  divisor : ∀ {u}, u ≠ 0 → h.div (φ u) = transport d first (h.div u)

namespace BaseAction
variable {h : Divisors g} {F : g.Z → g.Z} {FA : g.A → g.A}
  (r : BaseAction h d F FA)

theorem one : r.φ 1 = 1 := by
  rw [r.constants (Ne.symm Field.zero_ne_one) h.emptyOne,Semiring.one_pow]

theorem nonzero {u : h.K} (hu : u ≠ 0) : r.φ u ≠ 0 := by
  intro e
  have eq := r.mul u u⁻¹
  rw [Field.mul_inv_cancel hu,r.one,e,Semiring.zero_mul] at eq
  exact Field.zero_ne_one eq.symm

/-- The ratio of functions with the same divisor is fixed. -/
theorem proportional {u v : h.K} (hu : u ≠ 0) (hv : v ≠ 0) (e : h.div u = h.div v) :
    h.c.σ u * v = u * h.c.σ v := by
  have hi : v⁻¹ ≠ 0 := fun bad => hv (Field.inv_eq_zero_iff.mp bad)
  have hn : u*v⁻¹ ≠ 0 := fun bad => hi ((Field.of_mul_eq_zero bad).resolve_left hu)
  have empty : h.div (u*v⁻¹) = diag 0 := by
    rw [h.mul hu hi,e,← h.mul hv hi,Field.mul_inv_cancel hv,h.emptyOne]
  have fixed := h.fixed hn empty
  have recover : u*v⁻¹*v = u := by rw [Semiring.mul_assoc,Field.inv_mul_cancel hv,Semiring.mul_one]
  have eq := congrArg h.c.σ recover
  rw [h.c.mul,fixed] at eq
  rw [← eq]
  calc
    _ = u*v⁻¹*v * h.c.σ v := by grind
    _ = _ := by rw [recover]

/-- Comparing the translate by one removes the scalar ambiguity away
    from the fixed field. -/
theorem rigid {u v : h.K} (moved : h.c.σ u ≠ u)
    (eq : h.c.σ u * v = u * h.c.σ v)
    (next : h.c.σ (u+1) * (v+1) = (u+1) * h.c.σ (v+1)) : u = v := by
  rw [h.c.add,h.c.add,h.c.one] at next
  have p : (h.c.σ u-u)*(v-u) = 0 := by grind
  rcases Field.of_mul_eq_zero p with e|e
  · exfalso
    apply moved
    grind
  · grind

theorem zero : r.φ 0 = 0 := by
  have eq := r.plus 0 0
  grind

theorem deckZero (c : Cubic h.K) : c.σ 0 = 0 := by
  have eq := c.add 0 0
  grind

theorem fieldInj : Function.Injective r.φ := by
  intro x y e
  by_cases eq : x = y
  · exact eq
  have nz : x + -y ≠ 0 := by grind
  have m := r.plus y (-y)
  apply False.elim
  apply r.nonzero nz
  rw [r.plus,e,← m,show y + -y = 0 by grind,r.zero]

/-- Evaluate the monomial symbolically, without constructing a list at
    the particular characteristic of the example. -/
theorem rootOfConstant {a : h.K} (ha : a ≠ 0) (da : h.div a = diag 0)
    {n : Nat} (hn : n ≠ 0) :
    ∃ t : h.K, t ≠ 0 ∧ h.div t = diag 0 ∧ t^n = a := by
  have fold (u : h.K) (m : Nat) (z : h.K) :
      (List.replicate m (0 : h.K)).foldl (fun b v => b*u+v) z = z*u^m := by
    induction m generalizing z with
    | zero => rw [List.replicate_zero,List.foldl_nil,Semiring.pow_zero,Semiring.mul_one]
    | succ m ih =>
      rw [List.replicate_succ,List.foldl_cons,ih,Semiring.pow_succ]
      grind
  have ne : List.replicate n (0 : h.K) ≠ [] := by
    intro e
    have s := congrArg List.length e
    simp only [List.length_replicate,List.length_nil] at s
    exact hn s
  have z : Constant h.div 0 := .inl rfl
  obtain ⟨u,cu,eq⟩ := h.closed 1 (List.replicate n 0) a (Ne.symm Field.zero_ne_one)
    (.inr h.emptyOne) ne (by simp [z]) (.inr da)
  rw [fold,Semiring.one_mul] at eq
  have nz : u ≠ 0 := by
    intro bad
    apply ha
    rw [← eq,bad]
    cases n with
    | zero => exact False.elim (hn rfl)
    | succ n => rw [Semiring.pow_succ,Semiring.mul_zero]
  exact ⟨u,nz,cu.resolve_left nz,eq⟩

theorem reflectEmpty {x : h.K} (hx : x ≠ 0) (e : h.div (r.φ x) = diag 0) :
    h.div x = diag 0 := by
  obtain ⟨u,nu,du,eu⟩ := rootOfConstant (r.nonzero hx) e (by decide : p.toNat ≠ 0)
  have same := r.fieldInj ((r.constants nu du).trans eu)
  rw [← same,du]

theorem reflectDiv {x y : h.K} (hx : x ≠ 0) (hy : y ≠ 0)
    (e : transport d r.first (h.div x) = transport d r.first (h.div y)) :
    h.div x = h.div y := by
  have hi : y⁻¹ ≠ 0 := fun bad => hy (Field.inv_eq_zero_iff.mp bad)
  have nz : x*y⁻¹ ≠ 0 := fun bad => hi ((Field.of_mul_eq_zero bad).resolve_left hx)
  have empty : h.div (r.φ (x*y⁻¹)) = diag 0 := by
    rw [← r.divisor hx,← r.divisor hy] at e
    rw [r.mul,h.mul (r.nonzero hx) (r.nonzero hi),e,
      ← h.mul (r.nonzero hy) (r.nonzero hi),← r.mul,Field.mul_inv_cancel hy,r.one,h.emptyOne]
  have eq := h.mul nz hy
  rw [r.reflectEmpty nz empty,Semiring.mul_assoc,Field.inv_mul_cancel hy,Semiring.mul_one] at eq
  simpa only [diag,sum,AddCommMonoid.zero_add] using eq

theorem reflectFixed (u : h.K) (e : h.c.σ (r.φ u) = r.φ u) :
    h.c.σ u = u := by
  have same (x : h.K) (fx : h.c.σ (r.φ x) = r.φ x) :
      h.c.σ x * h.c.σ x = x * h.c.σ (h.c.σ x) := by
    by_cases z : x = 0
    · rw [z,deckZero h.c,deckZero h.c]
    apply proportional z (h.c.ne z)
    have rot := h.equiv (r.nonzero z)
    rw [fx,r.divisor z] at rot
    apply r.reflectDiv z (h.c.ne z)
    rw [h.equiv z,turn,← rot,← rot]
    split <;> rfl
  by_cases fixed : h.c.σ u = u
  · exact fixed
  have step := same (u+1) (by rw [r.plus,r.one,h.c.add,h.c.one,e])
  rw [h.c.add u 1,h.c.one] at step
  exact (rigid fixed (same u e) (by rw [h.c.add u 1,h.c.one]; exact step)).symm

def twist (d : Fin 3) (c : Cubic h.K) (u : h.K) :=
  if d = 1 then c.σ u else c.σ (c.σ u)

theorem twistAdd (c : Cubic h.K) (u v : h.K) :
    twist d c (u+v) = twist d c u + twist d c v := by
  unfold twist
  split <;> simp only [c.add]

/-- The two composites agree up to a constant on every nonzero function. -/
theorem cross (u : h.K) :
    h.c.σ (h.c.σ (r.φ u)) * r.φ (twist d h.c u) =
      h.c.σ (r.φ u) * h.c.σ (r.φ (twist d h.c u)) := by
  by_cases z : u = 0
  · rw [z,r.zero,deckZero h.c,deckZero h.c,Semiring.zero_mul,Semiring.zero_mul]
  have nz : twist d h.c u ≠ 0 := by
    unfold twist
    split
    · exact h.c.ne z
    exact h.c.ne (h.c.ne z)
  have t : h.div (twist d h.c u) =
      (if d = 1 then rotate (h.div u) else rotate (rotate (h.div u))) := by
    unfold twist
    split <;> simp only [h.equiv z,h.equiv (h.c.ne z)]
  apply proportional (h.c.ne (r.nonzero z)) (r.nonzero nz)
  rw [h.equiv (r.nonzero z),r.divisor z,r.divisor nz,t,reverse]

theorem onMoved {u : h.K} (m : h.c.σ (r.φ u) ≠ r.φ u) :
    h.c.σ (r.φ u) = r.φ (twist d h.c u) := by
  have moved : h.c.σ (h.c.σ (r.φ u)) ≠ h.c.σ (r.φ u) := by
    intro fixed
    have e := congrArg h.c.σ fixed
    rw [h.c.cycle,fixed] at e
    exact m e.symm
  apply rigid moved (r.cross u)
  have e := r.cross (u+1)
  have t : twist d h.c 1 = 1 := by unfold twist; split <;> simp only [h.c.one]
  rw [r.plus,r.one,h.c.add (r.φ u),h.c.one,twistAdd,t,r.plus,r.one] at e
  exact e

/-- Translate a fixed argument by a moved one, then cancel the translate. -/
theorem conjugate (u : h.K) : h.c.σ (r.φ u) = r.φ (twist d h.c u) := by
  by_cases e : h.c.σ (r.φ u) = r.φ u
  · obtain ⟨x,hx⟩ := h.c.moves
    have m : h.c.σ (r.φ x) ≠ r.φ x := fun eq => hx (r.reflectFixed x eq)
    have mx : h.c.σ (r.φ (u+x)) ≠ r.φ (u+x) := by
      rw [r.plus,h.c.add,e]
      grind
    have eq := r.onMoved mx
    rw [r.plus,h.c.add,twistAdd,r.plus,r.onMoved m] at eq
    grind
  exact r.onMoved e

theorem split (hd : d = 1) (u : h.K) : h.c.σ (r.φ u) = r.φ (h.c.σ u) := by
  rw [r.conjugate,twist,ite_eq_left hd]

theorem exchange (hd : d = 2) (u : h.K) :
    h.c.σ (r.φ u) = r.φ (h.c.σ (h.c.σ u)) := by
  rw [r.conjugate,twist,ite_eq_right (by omega)]

theorem degree (x : Sheets h.L) :
    Sheets.degree h.deg (transport d r.first x) = Sheets.degree h.deg x := by
  have a := r.degreeFirst x.1
  have b := r.degreeFirst x.2.1
  have c := r.degreeFirst x.2.2
  unfold Sheets.degree at *
  unfold transport
  split <;> simp only [sum,rotate,h.add] <;> omega

theorem sumDegree (a : h.L) :
    h.deg ((r.first a).1+(r.first a).2.1+(r.first a).2.2) = h.deg a := by
  rw [h.add,h.add]
  exact r.degreeFirst a

theorem diagonal {u : h.K} {a : h.L} (hu : u ≠ 0) (e : h.div u = diag a) :
    ∃ b, h.deg b = 0 ∧ h.div (r.φ u) = diag b ∧ h.down b = FA (h.down a) := by
  have z := h.principal hu
  rw [e] at z
  simp only [Sheets.degree,diag] at z
  have da : h.deg a = 0 := by omega
  exact ⟨_,(r.sumDegree a).trans da,by rw [r.divisor hu,e,SheetMap.total],r.downstairs a da⟩

include r in
theorem pullI (x : g.A) : F (g.i x) = g.i (FA x) := by
  obtain ⟨a,da,rfl⟩ := r.represent x
  have z : Sheets.degree h.deg (diag a) = 0 := by simp only [Sheets.degree,diag,da]; rfl
  rw [h.pull a da,← r.upstairs _ z,SheetMap.total,← r.downstairs a da,
    h.pull _ ((r.sumDegree a).trans da)]

private theorem rotDegree (x : Sheets h.L) (z : Sheets.degree h.deg x = 0) :
    Sheets.degree h.deg (rotate x) = 0 := by
  simp only [Sheets.degree,rotate] at *
  omega

include r in
theorem onClass (z : g.Z) :
    F (g.deck z) = if d = 1 then g.deck (F z) else g.deck (g.deck (F z)) := by
  obtain ⟨x,hx,rfl⟩ := h.represent z
  have eq := (r.degree x).trans hx
  rw [← h.deck x hx,← r.upstairs _ (rotDegree x hx),← r.upstairs x hx,turn]
  split
  · exact h.deck _ eq
  rw [h.deck _ (rotDegree _ eq),h.deck _ eq]


end BaseAction

#print axioms SheetMap.turn
#print axioms SheetMap.reverse
#print axioms SheetMap.total
#print axioms BaseAction.one
#print axioms BaseAction.nonzero
#print axioms BaseAction.proportional
#print axioms BaseAction.rigid
#print axioms BaseAction.zero
#print axioms BaseAction.deckZero
#print axioms BaseAction.fieldInj
#print axioms BaseAction.rootOfConstant
#print axioms BaseAction.reflectEmpty
#print axioms BaseAction.reflectDiv
#print axioms BaseAction.reflectFixed
#print axioms BaseAction.twistAdd
#print axioms BaseAction.cross
#print axioms BaseAction.onMoved
#print axioms BaseAction.conjugate
#print axioms BaseAction.split
#print axioms BaseAction.exchange
#print axioms BaseAction.degree
#print axioms BaseAction.sumDegree
#print axioms BaseAction.diagonal
#print axioms BaseAction.pullI
#print axioms BaseAction.onClass

end ThetaWitness
