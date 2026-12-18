import ModelTrace

/-! The two summands, written in coordinates on one elliptic point group.
    The second coordinate is identified by relative Frobenius.
    The square of the exchange acts by the quadratic-field Frobenius. -/
namespace ThetaWitness.OrdinaryModel
open Lean.Grind ThetaCover.Diagram
variable {E : Type} [IntModule E]

structure Axes (E : Type) where
  x : E
  y : E

namespace Axes

omit [IntModule E] in
theorem ext {x y : Axes E} (a : x.x = y.x) (b : x.y = y.y) : x = y := by
  cases x; cases y; simp_all

instance : Zero (Axes E) := ⟨⟨0,0⟩⟩
instance : Add (Axes E) := ⟨fun a b => ⟨a.x+b.x,a.y+b.y⟩⟩
instance : Neg (Axes E) := ⟨fun a => ⟨-a.x,-a.y⟩⟩
instance : Sub (Axes E) := ⟨fun a b => a + -b⟩
instance : SMul Int (Axes E) := ⟨fun n a => ⟨n • a.x,n • a.y⟩⟩
instance : SMul Nat (Axes E) := ⟨fun n a => (n:Int) • a⟩

instance : IntModule (Axes E) where
  add_zero x := ext (AddCommMonoid.add_zero x.x) (AddCommMonoid.add_zero x.y)
  add_comm x y := ext (AddCommMonoid.add_comm x.x y.x) (AddCommMonoid.add_comm x.y y.y)
  add_assoc x y z := ext (AddCommMonoid.add_assoc x.x y.x z.x)
    (AddCommMonoid.add_assoc x.y y.y z.y)
  neg_add_cancel x := ext (AddCommGroup.neg_add_cancel x.x) (AddCommGroup.neg_add_cancel x.y)
  sub_eq_add_neg _ _ := rfl
  zero_zsmul x := ext (IntModule.zero_zsmul x.x) (IntModule.zero_zsmul x.y)
  one_zsmul x := ext (IntModule.one_zsmul x.x) (IntModule.one_zsmul x.y)
  add_zsmul n m x := ext (IntModule.add_zsmul n m x.x) (IntModule.add_zsmul n m x.y)
  zsmul_natCast_eq_nsmul _ _ := rfl

def proj (z : Axes E) : Axes E := ⟨z.x,0⟩

theorem idem (z : Axes E) : proj (proj z) = proj z := rfl

theorem bound (b : ∃ f : {x : E // (7:Int) • x = 0} → Fin 49, Function.Injective f) :
    Bound (proj (E:=E)) := by
  obtain ⟨f,inj⟩ := b
  let axis (z : {z : Axes E // proj z = z ∧ (7:Int) • z = 0}) :
      {x : E // (7:Int) • x = 0} := ⟨z.val.x,congrArg Axes.x z.property.2⟩
  refine ⟨fun z => f (axis z),?_⟩
  intro u v huv
  have e : u.val.x = v.val.x := congrArg Subtype.val (inj huv)
  apply Subtype.ext
  rw [← u.property.1,← v.property.1]
  exact ext e rfl

theorem thirds (h : ∀ x : E, ∃ y, y+y+y = x) (z : Axes E) :
    ∃ w, w+w+w = z := by
  obtain ⟨x,hx⟩ := h z.x
  obtain ⟨y,hy⟩ := h z.y
  exact ⟨⟨x,y⟩,ext hx hy⟩

end Axes

structure FrobeniusLaw (pi : E → E) where
  add : ∀ x y, pi (x+y) = pi x + pi y
  onto : ∀ x, ∃ y, pi y = x
  inj : Function.Injective pi
  T : Int
  low : -2*p ≤ T
  high : T ≤ 2*p
  polynomial : ∀ x, pi (pi x) + (p*p) • x = T • pi x
  sevenths : ∀ x : E, ∃ y, (7:Int) • y = x

def exchange (pi : E → E) (z : Axes E) : Axes E := ⟨pi z.y,z.x⟩

namespace FrobeniusLaw
variable {pi : E → E} (h : FrobeniusLaw pi)

noncomputable def back (x : E) := p • Classical.choose (h.onto x)

theorem close (x : E) : pi (h.back x) = p • x := by
  rw [back,mapCoeff h.add,Classical.choose_spec (h.onto x)]

theorem backAt (x : E) : h.back (pi x) = p • x := by
  apply h.inj
  rw [h.close,mapCoeff h.add]

theorem backAdd (x y : E) : h.back (x+y) = h.back x + h.back y := by
  apply h.inj
  rw [h.close,h.add,h.close,h.close,IntModule.zsmul_add]

theorem trace (x : E) : pi x + p • h.back x = h.T • x := by
  obtain ⟨y,rfl⟩ := h.onto x
  rw [h.backAt,← IntModule.mul_zsmul,h.polynomial]

noncomputable def source : Source (exchange pi) where
  P := Axes.proj
  V z := ⟨p • z.y,h.back z.x⟩
  fAdd x y := Axes.ext (h.add x.y y.y) rfl
  vAdd x y := Axes.ext (IntModule.zsmul_add p x.y y.y) (h.backAdd x.x y.x)
  pAdd _ _ := Axes.ext rfl (AddCommMonoid.add_zero (0:E)).symm
  onto z := by
    obtain ⟨y,e⟩ := h.onto z.x
    exact ⟨⟨z.y,y⟩,Axes.ext e rfl⟩
  fv z := Axes.ext (h.close z.x) rfl
  vf z := Axes.ext rfl (h.backAt z.y)
  exchange z := by
    apply Axes.ext
    · change pi z.y = pi z.y + -pi 0
      rw [mapZero h.add]
      grind
    · change (0:E) = z.x + -z.x
      grind
  sevenths z := by
    obtain ⟨x,hx⟩ := h.sevenths z.x
    obtain ⟨y,hy⟩ := h.sevenths z.y
    exact ⟨⟨x,y⟩,Axes.ext hx hy⟩
  T := h.T
  low := h.low
  high := h.high
  trace z := Axes.ext (h.trace z.x)
    ((AddCommMonoid.add_zero (0:E)).trans (IntModule.zsmul_zero _).symm)

end FrobeniusLaw

variable {k : Type} [Field k]

/-- Laws on one ordinary elliptic factor over the algebraic closure. -/
structure PlaneModel (pi : E → E) (a b : k) where
  pt : k → k → E
  affine : ∀ x y, y*y = x*x*x + a*x + b → pt x y ≠ 0
  inject : ∀ x y u v, y*y = x*x*x + a*x + b → v*v = u*u*u + a*u + b →
    pt x y = pt u v → x = u
  opposite : ∀ x y, y*y = x*x*x + a*x + b → pt x (-y) = -pt x y
  frob : ∀ x y, y*y = x*x*x + a*x + b → pi (pt x y) = pt (x^size) (y^size)
  chord : ∀ x y u v m z w, y*y = x*x*x + a*x + b → v*v = u*u*u + a*u + b →
    (x = u ∧ y = v ∧ y ≠ 0 ∧ (y+y)*m = x*x+(x*x+x*x)+a ∨
      u-x ≠ 0 ∧ (u-x)*m = v-y) →
    z = m*m-x-u → w = m*(x-z)-y → pt x y + pt u v = pt z w


def PlaneModel.axes {pi : E → E} {a b : k} (g : PlaneModel pi a b) (zero : pi 0 = 0) :
    Chart (exchange pi) Axes.proj a b where
  pt x y := ⟨g.pt x y,0⟩
  affine x y h e := g.affine x y h (congrArg Axes.x e)
  inject x y u v e f eq := g.inject x y u v e f (congrArg Axes.x eq)
  axis _ _ _ := rfl
  opposite x y e := Axes.ext (g.opposite x y e) (by change (0:E) = -0; grind)
  frob x y e := Axes.ext (g.frob x y e) (by
    change pi 0 = 0
    exact zero)
  chord x y u v m z w e f t r s := Axes.ext
    (g.chord x y u v m z w e f t r s) (AddCommMonoid.add_zero (0:E))

/-- Degree data for one elliptic curve. The shift law says that
    (π† + [n])(π + [n]) acts by its nonnegative degree. -/
structure Degrees (pi : E → E) where
  dual : E → E
  add : ∀ x y, pi (x+y) = pi x + pi y
  dualAdd : ∀ x y, dual (x+y) = dual x + dual y
  onto : ∀ x, ∃ y, pi y = x
  inj : Function.Injective pi
  norm : ∀ x, dual (pi x) = (p*p) • x
  shift : ∀ n : Int, ∃ d : Int, 0 ≤ d ∧ ∀ x,
    dual (pi x + n • x) + n • (pi x + n • x) = d • x
  sevenths : ∀ x : E, ∃ y, (7:Int) • y = x

theorem faithfulByDivision (sevenths : ∀ x : E, ∃ y, (7:Int) • y = x)
    {z : E} (nz : z ≠ 0) (k : (7:Int) • z = 0)
    (n : Int) (e : ∀ x : E, n • x = 0) : n = 0 := by
  by_cases eq : n = 0
  · exact eq
  have d : 7 ∣ n := annihilator nz primes.1 k (e z)
  have recStep : ∀ x : E, (n/7) • x = 0 := by
    intro x
    obtain ⟨y,rfl⟩ := sevenths x
    rw [← IntModule.mul_zsmul,show n/7*7=n by omega,e]
  have t := faithfulByDivision sevenths nz k (n/7) recStep
  omega
termination_by n.natAbs
decreasing_by omega

namespace Degrees
variable {pi : E → E} (h : Degrees pi)
include h

theorem faithful {z : E} (nz : z ≠ 0) (k : (7:Int) • z = 0)
    (n : Int) (e : ∀ x : E, n • x = 0) : n = 0 :=
  faithfulByDivision h.sevenths nz k n e

theorem trace : ∃ T : Int, ∀ x, pi x + h.dual x = T • x := by
  obtain ⟨d,_,hd⟩ := h.shift 1
  refine ⟨d-p*p-1,fun x => ?_⟩
  have eq := hd x
  rw [IntModule.one_zsmul,IntModule.one_zsmul,h.dualAdd,h.norm] at eq
  rw [IntModule.sub_zsmul,IntModule.sub_zsmul,IntModule.one_zsmul,← eq]
  grind

theorem positive {z : E} (nz : z ≠ 0) (k : (7:Int) • z = 0)
    {T : Int} (t : ∀ x, pi x + h.dual x = T • x) (n : Int) :
    0 ≤ p*p+n*T+n*n := by
  obtain ⟨d,pos,hd⟩ := h.shift n
  have e : p*p+n*T+n*n-d = 0 := by
    apply h.faithful nz k
    intro x
    rw [IntModule.sub_zsmul,IntModule.add_zsmul,IntModule.add_zsmul,
        IntModule.mul_zsmul n T,← t x,IntModule.zsmul_add,← hd x,
        h.dualAdd,h.norm,mapCoeff h.dualAdd,IntModule.zsmul_add,
        IntModule.mul_zsmul n n]
    grind
  omega

theorem hasse {z : E} (nz : z ≠ 0) (k : (7:Int) • z = 0)
    {T : Int} (t : ∀ x, pi x + h.dual x = T • x) : -2*p ≤ T ∧ T ≤ 2*p := by
  have lo := h.positive nz k t p
  have hi := h.positive nz k t (-p)
  unfold p at *
  omega

theorem law {z : E} (nz : z ≠ 0) (k : (7:Int) • z = 0) :
    ∃ f : FrobeniusLaw pi, ∀ x, pi x + h.dual x = f.T • x := by
  obtain ⟨T,t⟩ := h.trace
  obtain ⟨lo,hi⟩ := h.hasse nz k t
  refine ⟨⟨h.add,h.onto,h.inj,T,lo,hi,?_,h.sevenths⟩,t⟩
  intro x
  rw [← h.norm,t]

end Degrees

#print axioms faithfulByDivision
#print axioms Degrees.faithful
#print axioms Degrees.trace
#print axioms Degrees.positive
#print axioms Degrees.hasse
#print axioms Degrees.law
#print axioms Axes.bound
#print axioms Axes.thirds
#print axioms FrobeniusLaw.trace
#print axioms FrobeniusLaw.source
#print axioms PlaneModel.axes

end ThetaWitness.OrdinaryModel
