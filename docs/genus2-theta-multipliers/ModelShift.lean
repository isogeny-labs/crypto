import ModelAction

/-! On geometric points the norm operator is multiplication by Q
    after inverse Frobenius. This alone does not identify a polarized
    dual morphism. Two coprime shifts suffice for the degree interface. -/
namespace ThetaWitness.OrdinaryModel
open Lean.Grind ThetaCover.Diagram
noncomputable section

variable {E : Type} [IntModule E] {pi : E → E}

structure Auto (pi : E → E) : Prop where
  add : ∀ x y, pi (x+y) = pi x + pi y
  onto : ∀ x, ∃ y, pi y = x
  inj : Function.Injective pi

namespace Auto
variable (f : Auto pi)

def inverse (x : E) := Classical.choose (f.onto x)

theorem right (x : E) : pi (f.inverse x) = x := Classical.choose_spec (f.onto x)

theorem left (x : E) : f.inverse (pi x) = x := f.inj (f.right _)

def dual (x : E) := (p*p) • f.inverse x

theorem norm (x : E) : f.dual (pi x) = (p*p) • x := by rw [dual,left]

theorem other (x : E) : pi (f.dual x) = (p*p) • x := by
  rw [dual,mapCoeff f.add,f.right]

theorem plus (x y : E) : f.dual (x+y) = f.dual x + f.dual y := by
  apply f.inj
  rw [f.add,f.other,f.other,f.other,IntModule.zsmul_add]

theorem unique (v : E → E) (h : ∀ x, v (pi x) = (p*p) • x) : v = f.dual := by
  funext x
  obtain ⟨u,rfl⟩ := f.onto x
  rw [h,norm]

def Shift (n : Int) : Prop :=
  ∃ d : Int, 0 ≤ d ∧ ∀ x, f.dual (pi x + n • x) + n • (pi x + n • x) = d • x

theorem expand (n : Int) (x : E) :
    f.dual (pi x + n • x) + n • (pi x + n • x) =
      (p*p+n*n) • x + n • (pi x + f.dual x) := by
  rw [f.plus,f.norm,mapCoeff f.plus,IntModule.zsmul_add,IntModule.zsmul_add,
    IntModule.add_zsmul,IntModule.mul_zsmul n n]
  grind

theorem cross {n : Int} (s : f.Shift n) :
    ∃ r : Int, 0 ≤ p*p+n*n+r ∧ ∀ x, n • (pi x + f.dual x) = r • x := by
  obtain ⟨d,pos,h⟩ := s
  refine ⟨d-(p*p+n*n),by omega,fun x => ?_⟩
  have e := h x
  rw [f.expand] at e
  rw [IntModule.sub_zsmul,← e]
  grind

theorem bounds (pos : f.Shift p) (neg : f.Shift (1-p))
    (faithful : ∀ n : Int, (∀ x : E, n • x = 0) → n = 0) :
    ∃ T : Int, -2*p ≤ T ∧ T ≤ 2*p ∧ ∀ x, pi x + f.dual x = T • x := by
  obtain ⟨r,hp,pr⟩ := f.cross pos
  obtain ⟨s,hm,ms⟩ := f.cross neg
  have t (x : E) : pi x + f.dual x = (r+s) • x := by
    rw [IntModule.add_zsmul,← pr,← ms,← IntModule.add_zsmul,
      show p + (1-p) = 1 by omega,IntModule.one_zsmul]
  have e : p*(r+s)-r = 0 := by
    apply faithful
    intro x
    rw [IntModule.sub_zsmul,IntModule.mul_zsmul,← t,pr]
    grind
  refine ⟨r+s,?_,?_,t⟩ <;> unfold p at * <;> omega

private theorem square (x : Int) : 0 ≤ x*x := by
  by_cases h : 0 ≤ x
  · exact Int.mul_nonneg h h
  have n : 0 ≤ -x := by omega
  rw [show x*x = (-x)*(-x) by grind]
  exact Int.mul_nonneg n n

theorem shifts (pos : f.Shift p) (neg : f.Shift (1-p))
    (faithful : ∀ n : Int, (∀ x : E, n • x = 0) → n = 0) (n : Int) : f.Shift n := by
  obtain ⟨T,lo,hi,t⟩ := f.bounds pos neg faithful
  refine ⟨p*p+n*n+n*T,?_,fun x => ?_⟩
  · by_cases hn : 0 ≤ n
    · have nn := Int.mul_nonneg hn (show 0 ≤ T+2*p by omega)
      have sq : 0 ≤ (p-n)*(p-n) := square _
      rw [show p*p+n*n+n*T = (p-n)*(p-n)+n*(T+2*p) by grind]
      omega
    · have nn := Int.mul_nonneg (show 0 ≤ -n by omega) (show 0 ≤ 2*p-T by omega)
      have sq : 0 ≤ (p+n)*(p+n) := square _
      rw [show p*p+n*n+n*T = (p+n)*(p+n)+(-n)*(2*p-T) by grind]
      omega
  rw [f.expand,t,IntModule.add_zsmul (p*p+n*n),IntModule.mul_zsmul n T]

def degrees (pos : f.Shift p) (neg : f.Shift (1-p))
    (seven : ∀ x : E, ∃ y, (7:Int) • y = x)
    {z : E} (nz : z ≠ 0) (killed : (7:Int) • z = 0) : Degrees pi :=
  ⟨f.dual,f.add,f.plus,f.onto,f.inj,f.norm,
    f.shifts pos neg (faithfulByDivision seven nz killed),seven⟩

#print axioms right
#print axioms left
#print axioms norm
#print axioms other
#print axioms plus
#print axioms unique
#print axioms expand
#print axioms cross
#print axioms bounds
#print axioms shifts
#print axioms degrees
end Auto
end
end ThetaWitness.OrdinaryModel
