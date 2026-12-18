import SevenFactor

/-! Arithmetic certificates for an explicit Weierstrass equation.
    A pair represents a + b i in any field of the given characteristic
    with a chosen square root of -1. All arithmetic checks reduce in Lean. -/
namespace ThetaWitness.OrdinaryModel
open Lean.Grind
attribute [local instance] Ring.intCast

abbrev R := Int × Int
abbrev Point := R × R

def red (z : R) : R := (z.1 % p,z.2 % p)
def add (z w : R) := red (z.1+w.1,z.2+w.2)
def neg (z : R) := red (-z.1,-z.2)
def sub (z w : R) := add z (neg w)
def mul (z w : R) := red (z.1*w.1-z.2*w.2,z.1*w.2+z.2*w.1)
def sq (z : R) := mul z z
def cube (z : R) := mul (sq z) z

/-- Binary powering with an explicit recursion bound. -/
def power (z : R) (n : Nat) : Nat → R
  | 0 => (1,0)
  | h+1 =>
    let r := power (sq z) (n/2) h
    if n%2 = 0 then r else mul z r

structure FieldData (k : Type) [Field k] where
  i : k
  root : i*i = -1
  char : (p:k) = 0

namespace FieldData
variable {k : Type} [Field k] (h : FieldData k)

def read (x : R) : k := (x.1:k) + (x.2:k)*h.i

include h in
theorem rem (n : Int) : ((n%p:Int):k) = (n:k) := by
  have eq := congrArg (fun a : Int => (a:k)) (Int.emod_add_mul_ediv n p)
  change ((n%p+p*(n/p):Int):k) = _ at eq
  rw [Ring.intCast_add,Ring.intCast_mul,h.char,Semiring.zero_mul,AddCommMonoid.add_zero] at eq
  exact eq

theorem readRed (x : R) : h.read (red x) = h.read x := by
  simp only [read,red,h.rem]

theorem readOne : h.read (1,0) = 1 := by
  rw [read]; simp only [Ring.intCast_one,Ring.intCast_zero]; grind

theorem readAdd (x y : R) : h.read (add x y) = h.read x + h.read y := by
  rw [add,h.readRed]
  simp only [read,Ring.intCast_add]
  grind

theorem readNeg (x : R) : h.read (neg x) = -h.read x := by
  rw [neg,h.readRed]
  simp only [read,Ring.intCast_neg]
  grind

theorem readSub (x y : R) : h.read (sub x y) = h.read x - h.read y := by
  rw [sub,h.readAdd,h.readNeg,AddCommGroup.sub_eq_add_neg]

theorem readMul (x y : R) : h.read (mul x y) = h.read x * h.read y := by
  rw [mul,h.readRed]
  simp only [read,Ring.intCast_sub,Ring.intCast_add,Ring.intCast_mul]
  have := h.root
  grind

theorem nonzero {x w : R} (eq : mul x w = (1,0)) : h.read x ≠ 0 := by
  have one := congrArg h.read eq
  rw [h.readMul,h.readOne] at one
  intro e
  rw [e,Semiring.zero_mul] at one
  exact Field.zero_ne_one one

theorem squarePow (x : k) (m : Nat) : (x*x)^m = x^(m+m) := by
  rw [CommSemiring.mul_pow,Semiring.pow_add]

theorem readPower (z : R) (n m : Nat) (small : n < 2^m) :
    h.read (power z n m) = h.read z ^ n := by
  induction m generalizing z n with
  | zero =>
    have en : n = 0 := by simp at small; omega
    rw [en,power,h.readOne,Semiring.pow_zero]
  | succ m ih =>
    rw [Nat.pow_succ] at small
    rw [power,sq]
    have ind := ih (sq z) (n/2) (by omega)
    rw [sq,h.readMul,squarePow] at ind
    split
    · rw [ind]
      congr 1
      omega
    rw [h.readMul,ind,CommSemiring.mul_comm]
    have e := Semiring.pow_succ (h.read z) (n/2+n/2)
    rw [show n/2+n/2+1=n by omega] at e
    exact e.symm

end FieldData

def size : Nat := 2685041103321907009

structure Curve where
  A : R
  B : R
  D : R

def valid (c : Curve) (u : Point) : Bool :=
  mul c.D (sq u.2) == add (add (cube u.1) (mul c.A u.1)) c.B

def negative (u : Point) : Point := (u.1,neg u.2)

structure Step where
  double : Bool
  slope : R
  inverse : R
  next : Point

def check (c : Curve) (u v : Point) (s : Step) : Bool :=
  let den := if s.double then add u.2 u.2 else sub v.1 u.1
  let num := if s.double then add (add (sq u.1) (add (sq u.1) (sq u.1))) c.A else sub v.2 u.2
  let val := if s.double then mul c.D den else den
  (mul den s.inverse == (1,0)) && (mul val s.slope == num) &&
  (s.next.1 == sub (sub (mul c.D (sq s.slope)) u.1) v.1) &&
  (s.next.2 == sub (mul s.slope (sub u.1 s.next.1)) u.2) && valid c s.next

def path (c : Curve) (u v : Point) (n goal : Nat) : List Step → Bool
  | [] => n+1 == goal && v == negative u
  | s :: ss => check c v (if s.double then v else u) s &&
    path c u s.next (if s.double then n+n else n+1) goal ss

variable {k X : Type} [Field k] [IntModule X]

/-- Geometric point interpretation for y² = x³ + ax + b on the first
    axis. The Frobenius here exchanges the axes, so its square acts by
    the size of the quadratic field. Only affine rules are used. -/
structure Chart (F P : X → X) (a b : k) where
  pt : k → k → X
  affine : ∀ x y, y*y = x*x*x + a*x + b → pt x y ≠ 0
  inject : ∀ x y u v, y*y = x*x*x + a*x + b → v*v = u*u*u + a*u + b →
    pt x y = pt u v → x = u
  axis : ∀ x y, y*y = x*x*x + a*x + b → P (pt x y) = pt x y
  opposite : ∀ x y, y*y = x*x*x + a*x + b → pt x (-y) = -pt x y
  frob : ∀ x y, y*y = x*x*x + a*x + b → F (F (pt x y)) = pt (x^size) (y^size)
  chord : ∀ x y u v m z w, y*y = x*x*x + a*x + b → v*v = u*u*u + a*u + b →
    (x = u ∧ y = v ∧ y ≠ 0 ∧ (y+y)*m = x*x+(x*x+x*x)+a ∨
      u-x ≠ 0 ∧ (u-x)*m = v-y) →
    z = m*m-x-u → w = m*(x-z)-y → pt x y + pt u v = pt z w

namespace Chart
variable {F P : X → X} {c : Curve} {h : FieldData k}
  (g : Chart F P (h.read c.A) (h.read c.B)) {w : k}

def lift (g : Chart F P (h.read c.A) (h.read c.B)) (w : k) (u : Point) :=
  g.pt (h.read u.1) (w*h.read u.2)

theorem onCurve (hw : w*w = h.read c.D) {u : Point} (ok : valid c u) :
    (w*h.read u.2)*(w*h.read u.2) =
      h.read u.1*h.read u.1*h.read u.1 + h.read c.A*h.read u.1 + h.read c.B := by
  simp only [valid,beq_iff_eq,sq,cube] at ok
  have eq := congrArg h.read ok
  simp only [h.readMul,h.readAdd] at eq
  rw [← eq,← hw]
  grind

theorem plus (hw : w*w = h.read c.D) (nz : w ≠ 0) {u v : Point} {s : Step}
    (hu : valid c u) (hv : valid c v) (hd : s.double = true → v = u)
    (ok : check c u v s) : g.lift w u + g.lift w v = g.lift w s.next := by
  simp only [check,Bool.and_eq_true,beq_iff_eq] at ok
  obtain ⟨⟨⟨⟨e,em⟩,ex⟩,ey⟩,_⟩ := ok
  have line := congrArg h.read em
  have x := congrArg h.read ex
  have y := congrArg h.read ey
  apply g.chord _ _ _ _ (w*h.read s.slope) _ _ (onCurve hw hu) (onCurve hw hv)
  · cases k' : s.double with
    | false =>
      simp only [k',Bool.false_eq_true,↓reduceIte] at e line
      have n := h.nonzero e
      rw [h.readSub] at n
      simp only [h.readMul,h.readSub] at line
      exact .inr ⟨n,by grind⟩
    | true =>
      have ve := hd k'
      subst v
      simp only [k',↓reduceIte] at e line
      have n := h.nonzero e
      rw [h.readAdd] at n
      simp only [sq,h.readMul,h.readAdd] at line
      refine .inl ⟨rfl,rfl,?_,?_⟩
      · intro bad
        have e' := (Field.of_mul_eq_zero bad).resolve_left nz
        grind
      grind
  · simp only [sq,h.readMul,h.readSub] at x
    grind
  · simp only [h.readMul,h.readSub] at y
    grind

theorem flipped (hw : w*w = h.read c.D) {u : Point} (hu : valid c u) :
    g.lift w (negative u) = -g.lift w u := by
  change g.pt (h.read u.1) (w*h.read (neg u.2)) = _
  rw [lift,h.readNeg,← g.opposite _ _ (onCurve hw hu)]
  congr 1
  grind

theorem pathSound (hw : w*w = h.read c.D) (nz : w ≠ 0) {u v : Point}
    (hu : valid c u) (hv : valid c v) {n goal : Nat}
    (ev : g.lift w v = (n:Int) • g.lift w u)
    (ss : List Step) (ok : path c u v n goal ss) : (goal:Int) • g.lift w u = 0 := by
  induction ss generalizing n v with
  | nil =>
    simp only [path,Bool.and_eq_true,beq_iff_eq] at ok
    obtain ⟨rfl,rfl⟩ := ok
    rw [g.flipped hw hu] at ev
    rw [Int.natCast_add,Int.natCast_one,IntModule.add_zsmul,IntModule.one_zsmul,← ev]
    exact AddCommGroup.neg_add_cancel _
  | cons s ss ih =>
    simp only [path,Bool.and_eq_true] at ok
    have e := g.plus hw nz hv (s:=s) (v:=if s.double then v else u)
      (by split; exact hv; exact hu) (by intro es; simp [es]) ok.1
    have hn := ok.1
    simp only [check,Bool.and_eq_true] at hn
    refine ih hn.2 ?_ ok.2
    rw [← e]
    split
    · rw [ev,Int.natCast_add,IntModule.add_zsmul]
    · rw [ev,Int.natCast_add,Int.natCast_one,IntModule.add_zsmul,IntModule.one_zsmul]

theorem killed (hw : w*w = h.read c.D) (nz : w ≠ 0) {u : Point} (hu : valid c u)
    {n : Nat} (ss : List Step) (ok : path c u u 1 n ss) :
    (n:Int) • g.lift w u = 0 :=
  g.pathSound hw nz hu hu (by rw [Int.natCast_one,IntModule.one_zsmul]) ss ok

theorem fixed (h : FieldData k) (x : R) (ok : power x size 62 = x) :
    (h.read x)^size = h.read x := by
  rw [← h.readPower x size 62 (by decide),ok]

theorem sign (hw : w*w = h.read c.D)
    (test : power c.D 1342520551660953504 61 = (1638609502,0)) :
    w^size = -w := by
  have eq := h.readPower c.D 1342520551660953504 61 (by decide)
  rw [test,← hw,FieldData.squarePow] at eq
  have em : h.read (1638609502,0) = -1 := by
    have id : (1638609502:Int) = p-1 := by decide
    change ((1638609502:Int):k) + ((0:Int):k)*h.i = _
    rw [id,Ring.intCast_sub,h.char,Ring.intCast_one,Ring.intCast_zero]
    grind
  rw [em] at eq
  change w^(1342520551660953504+1342520551660953504+1) = _
  rw [Semiring.pow_succ,← eq]; grind

theorem anti (hw : w*w = h.read c.D)
    (test : power c.D 1342520551660953504 61 = (1638609502,0))
    {u : Point} (hu : valid c u) (x : power u.1 size 62 = u.1) (y : power u.2 size 62 = u.2) :
    F (F (g.lift w u)) = -g.lift w u := by
  rw [lift,g.frob _ _ (onCurve hw hu),CommSemiring.mul_pow,fixed h _ x,fixed h _ y,
    sign hw test,Ring.neg_mul,g.opposite _ _ (onCurve hw hu)]

end Chart

#print axioms FieldData.readMul
#print axioms FieldData.nonzero
#print axioms FieldData.readPower
#print axioms Chart.onCurve
#print axioms Chart.plus
#print axioms Chart.pathSound
#print axioms Chart.killed
#print axioms Chart.anti
end ThetaWitness.OrdinaryModel
