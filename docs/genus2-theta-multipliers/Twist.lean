import Frobenius

/-! The three representatives over a nonzero m in H_{-e}.
    Keep m fixed by following F with inversion if d = -e = -1. -/
namespace ThetaTwist
open ThetaWitness Lean.Grind

def over (m : Fin 3) (x : Lift) : Prop :=
  low x.1.1 = 0 ∧ low x.1.2 = 0 ∧ low x.2.1 = 0 ∧ low x.2.2 = m

def same (x y : Lift) : Prop :=
  ∃ w : Triple, ((x.1.1-y.1.1,x.1.2-y.1.2),(x.2.1-y.2.1,x.2.2-y.2.2)) =
    ((embed w.1,embed w.2.1),(0,embed w.2.2))

def label (x : Lift) := high x.2.1

def rep (m a : Fin 3) : Lift := ((0,0),(embed a,⟨m.val,by omega⟩))

theorem representatives (m a : Fin 3) : over m (rep m a) ∧ label (rep m a) = a := by
  unfold over; revert m a; decide +kernel

theorem classes {m : Fin 3} {x y : Lift} (hx : over m x) (hy : over m y) :
    same x y ↔ label x = label y := by
  have sub : ∀ a b : Fin 9, low a = low b → a-b = embed (high (a-b)) := by decide +kernel
  have eq : ∀ a b : Fin 9, low a = low b → (a-b = 0 ↔ high a = high b) := by decide +kernel
  have h := eq _ _ (hx.2.2.1.trans hy.2.2.1.symm)
  constructor
  · rintro ⟨w,e⟩
    exact h.mp (congrArg (fun z : Lift => z.2.1) e)
  · intro e
    refine ⟨(high (x.1.1-y.1.1),high (x.1.2-y.1.2),high (x.2.2-y.2.2)),?_⟩
    exact Prod.ext (Prod.ext (sub _ _ (hx.1.trans hy.1.symm))
      (sub _ _ (hx.2.1.trans hy.2.1.symm))) (Prod.ext (h.mpr e)
        (sub _ _ (hx.2.2.2.trans hy.2.2.2.symm)))

/-- s times (S+7J)/2 on a summand with the indicated J eigenvalue. -/
def blockF (s j : Fin 9) (v : Local) : Local :=
  scale (s*5) ((timesS v).1 + 7*j*v.1,(timesS v).2 + 7*j*v.2)

def normalized (d : Fin 3) (v : Lift) : Lift :=
  let s := sign9 d
  (blockF s (4*s) v.1,blockF s (-4*s) v.2)

def step (d m a : Fin 3) := a+2*d*m

theorem translation (d : Fin 3) (hd : d ≠ 0) {m : Fin 3} {x : Lift} (hx : over m x) :
    over m (normalized d x) ∧ label (normalized d x) = step d m (label x) := by
  have first : ∀ b : Fin 3, ∀ i j : Fin 9, low i = 0 → low j = 0 →
      let y := blockF (sign9 b) (4*sign9 b) (i,j)
      low y.1 = 0 ∧ low y.2 = 0 := by decide +kernel
  have last : ∀ b : Fin 3, ∀ i j : Fin 9, b ≠ 0 → low i = 0 →
      let y := blockF (sign9 b) (-4*sign9 b) (i,j)
      low y.1 = 0 ∧ low y.2 = low j ∧ high y.1 = step b (low j) (high i) := by decide +kernel
  have h := first d _ _ hx.1 hx.2.1
  have e := last d x.2.1 x.2.2 hd hx.2.2.1
  rw [hx.2.2.2] at e
  exact ⟨⟨h.1,h.2,e.1,e.2.1⟩,e.2.2⟩

theorem cycle (d m : Fin 3) (hd : d ≠ 0) (hm : m ≠ 0) (a : Fin 3) :
    let b := step d m a
    let c := step d m b
    a ≠ b ∧ b ≠ c ∧ c ≠ a ∧ step d m c = a := by
  revert d m a; decide +kernel

variable {E : Type} [Field E]

private theorem roots {x y : E} (h : x^2 = y^2) : x = y ∨ x = -y := by
  have e : (x-y)*(x+y) = 0 := by grind
  rcases Field.of_mul_eq_zero e with a | a
  · left; grind
  · right; grind

/-- A Frobenius orbit of length dividing three in the roots of a quadratic
    y²=B contains a rational root. -/
theorem rationalRoot {x y z B : E} {q : Nat} (hx : x^2 = B) (hy : y^2 = B)
    (hz : z^2 = B) (a : x^q = y) (b : y^q = z) (c : z^q = x) :
    ∃ w : E, w^q = w ∧ w^2 = B := by
  rcases roots (hx.trans hy.symm) with e | e
  · exact ⟨x,a.trans e.symm,hx⟩
  rcases roots (hx.trans hz.symm) with f | f
  · exact ⟨z,c.trans f,hz⟩
  exact ⟨y,b.trans (by grind),hy⟩

/-- The exponent (2q-1)/3 inverts cubing on the q-fixed elements. -/
theorem sixth {q : Nat} (hq : q%3 = 2) {w B : E} (hw : w^q = w) (hb : w^2 = B) :
    ∃ t : E, t^q = t ∧ t^6 = B := by
  let n := (2*q-1)/3
  have powers : ∀ i : Nat, (w^i)^q = w^i := by
    intro i
    induction i with
    | zero => rw [Semiring.pow_zero,Semiring.one_pow]
    | succ i ih => rw [Semiring.pow_succ,CommSemiring.mul_pow,ih,hw]
  refine ⟨w^n,powers n,?_⟩
  have cube : (w^n)^3 = w := by
    rw [show 3 = 2+1 from rfl,Semiring.pow_succ,Semiring.pow_two,
      ← Semiring.pow_add,← Semiring.pow_add,show n+n+n = (q-1)+q by unfold n; omega,
      Semiring.pow_add,hw,← Semiring.pow_succ,show q-1+1=q by omega]
    exact hw
  rw [show 6 = 3+3 from rfl,Semiring.pow_add,cube,← Semiring.pow_two,hb]

def move (d m a : Fin 3) := label (normalized d (rep m a))

/-- Geometric inputs on the short model y²=x³+B. For distinct labels the
    point difference is a nonzero fixed point of the linear part of the
    symmetry, of the form (0,y). The ordinate commutes with Frobenius. -/
theorem twist (d m : Fin 3) (hd : d ≠ 0) (hm : m ≠ 0)
    (B : E) (y : Fin 3 → Fin 3 → E)
    (difference : ∀ a b, a ≠ b → y a b ^ 2 = B)
    (natural : ∀ a b, a ≠ b → y a b ^ p.toNat = y (move d m a) (move d m b)) :
    ∃ t : E, t ^ p.toNat = t ∧ t^6 = B := by
  have action : ∀ a, move d m a = step d m a := by
    intro a
    rw [move,(translation d hd (representatives m a).1).2,(representatives m a).2]
  let b := step d m 0
  let c := step d m b
  obtain ⟨ab,bc,ca,last⟩ := cycle d m hd hm 0
  have ha := natural 0 b ab
  have hb := natural b c bc
  have hc := natural c 0 ca
  simp only [action] at ha hb hc
  change step d m c = 0 at last
  rw [last] at hb hc
  obtain ⟨w,hw,sq⟩ := rationalRoot (difference 0 b ab) (difference b c bc)
    (difference c 0 ca) ha hb hc
  exact sixth (by decide : p.toNat%3 = 2) hw sq

/-- Short Weierstrass model with a nontrivial order-three linear part.
    The coordinate functions at the origin are unconstrained. -/
structure Model (E X : Type) [Field E] [IntModule X] where
  A : E
  B : E
  omega : E
  nontrivial : omega ≠ 1
  cube : omega^3 = 1
  x : X → E
  y : X → E
  short : ∀ P, P ≠ 0 → y P ^ 2 = x P ^ 3 + A*x P + B
  affine : ∃ P, P ≠ 0 ∧ x P ≠ 0
  rot : X → X
  rotAdd : ∀ P Q, rot (P+Q) = rot P + rot Q
  rotInj : Function.Injective rot
  rotX : ∀ P, P ≠ 0 → x (rot P) = omega*x P
  rotY : ∀ P, P ≠ 0 → y (rot P) = y P
  F : X → X
  fAdd : ∀ P Q, F (P+Q) = F P + F Q
  fY : ∀ P, P ≠ 0 → y (F P) = y P ^ p.toNat

variable {X : Type} [IntModule X] {d m : Fin 3}

/-- Realization of the fiber over m in the inversion quotient. -/
structure Fiber (M : Model E X) (d m : Fin 3) where
  point : Lift → X
  base : X
  quotient : ∀ a b, over m a → over m b → (point a = point b ↔ same a b)
  fixed : ∀ a, over m a → point a = base + M.rot (point a)
  liftF : ∀ a, over m a → M.F (point a) = point (normalized d a)

open ThetaCover.Diagram

theorem Model.vanish (M : Model E X) : M.A = 0 := by
  obtain ⟨P,hp,hx⟩ := M.affine
  have hr : M.rot P ≠ 0 := fun e => hp (M.rotInj (e.trans (mapZero M.rotAdd).symm))
  have eq := M.short (M.rot P) hr
  rw [M.rotY P hp,M.rotX P hp,CommSemiring.mul_pow,M.cube,M.short P hp] at eq
  have z : M.A * ((M.omega-1)*M.x P) = 0 := by grind
  rcases Field.of_mul_eq_zero z with a | b
  · exact a
  · rcases Field.of_mul_eq_zero b with u | v
    · exact False.elim (M.nontrivial (by grind))
    · exact False.elim (hx v)

variable {M : Model E X} (h : Fiber M d m)

def Fiber.atLabel (a : Fin 3) := h.point (rep m a)

theorem Fiber.injective : Function.Injective h.atLabel := by
  intro a b e
  have x := representatives m a
  have y := representatives m b
  have z := (classes x.1 y.1).mp ((h.quotient _ _ x.1 y.1).mp e)
  exact x.2.symm.trans (z.trans y.2)

theorem Fiber.action (hd : d ≠ 0) (a : Fin 3) :
    M.F (h.atLabel a) = h.atLabel (move d m a) := by
  have hx := (representatives m a).1
  have hy := (translation d hd hx).1
  have hz := representatives m (move d m a)
  rw [Fiber.atLabel,h.liftF _ hx]
  exact (h.quotient _ _ hy hz.1).mpr ((classes hy hz.1).mpr hz.2.symm)

theorem Fiber.nonzero {a b : Fin 3} (ne : a ≠ b) : h.atLabel a - h.atLabel b ≠ 0 := by
  intro eq
  exact ne (h.injective (by grind))

theorem Fiber.ordinate {a b : Fin 3} (ne : a ≠ b) :
    M.y (h.atLabel a - h.atLabel b) ^ 2 = M.B := by
  have eq : M.rot (h.atLabel a - h.atLabel b) = h.atLabel a - h.atLabel b := by
    rw [AddCommGroup.sub_eq_add_neg,M.rotAdd,mapNeg M.rotAdd]
    have u : h.atLabel a = h.base + M.rot (h.atLabel a) :=
      h.fixed _ (representatives m a).1
    have v : h.atLabel b = h.base + M.rot (h.atLabel b) :=
      h.fixed _ (representatives m b).1
    grind
  have x := M.rotX _ (h.nonzero ne)
  rw [eq] at x
  have zero : M.x (h.atLabel a - h.atLabel b) = 0 := by
    have mul : (M.omega-1) * M.x (h.atLabel a - h.atLabel b) = 0 := by grind
    exact (Field.of_mul_eq_zero mul).resolve_left (by have := M.nontrivial; grind)
  rw [M.short _ (h.nonzero ne),zero]
  grind

include h in
theorem shortTwist (hd : d ≠ 0) (hm : m ≠ 0) :
    M.A = 0 ∧ ∃ t : E, t ^ p.toNat = t ∧ t^6 = M.B := by
  refine ⟨M.vanish,twist d m hd hm M.B (fun a b => M.y (h.atLabel a - h.atLabel b))
    (fun _ _ ne => h.ordinate ne) ?_⟩
  intro a b ne
  rw [← M.fY _ (h.nonzero ne),AddCommGroup.sub_eq_add_neg,M.fAdd,mapNeg M.fAdd,
    h.action hd,h.action hd,AddCommGroup.sub_eq_add_neg]

#print axioms Model.vanish
#print axioms Fiber.injective
#print axioms Fiber.action
#print axioms Fiber.nonzero
#print axioms Fiber.ordinate
#print axioms shortTwist

#print axioms representatives
#print axioms classes
#print axioms translation
#print axioms cycle
#print axioms rationalRoot
#print axioms sixth
#print axioms twist
end ThetaTwist
