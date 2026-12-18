import AddLine

/-! Use X = u + r(Y-v) at the finite input (u,v).
    At infinity r and the reciprocal ordinate difference both vanish. -/
namespace ThetaWitness.OrdinaryModel.Cubic.Addition
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v m c z r t N D : k} {P Q : Point a b}

variable {w s A B C E d : k}

theorem thirdOffset (sl : Slice a b m c x u z) (l : y = m*x+c) (q : v = m*u+c)
    (rm : r*m = 1) (kt : t*(y-v) = 1)
    (cf : C = r*(3*u*u+a)-2*v) (ef : E = 1-3*u*r*r-C*t) :
    E * ((m*z+c)-v) = C := by
  obtain ⟨top,mid,_⟩ := sl
  have p : 3*u*u+a-2*v*m = (x-u)*(z-u) := by grind
  have i : C = r*(x-u)*(z-u) := by grind
  have j : (x-u)*t = r := by grind
  have o : C*t = r*r*(z-u) := by grind
  have e : E = r*r*(x-u) := by grind
  grind

theorem mixedSecant (h : CurveData a b) (p : y*y = poly a b x) (q : v*v = poly a b u)
    (j : t*(y-v) = 1) (i : r = (x-u)*t)
    (cf : C = r*(3*u*u+a)-2*v) (ef : E = 1-3*u*r*r-C*t) (ne : E ≠ 0)
    (sd : d = C*E⁻¹) :
    View (plus h (.aff x y p) (.aff u v q)) false (u+r*d) (-(v+d)) := by
  have nv : ¬ (x = u ∧ y = -v) := by grind
  obtain ⟨M,K,Z,l,g,sl⟩ := existsSlice h p q nv
  have rm : r*M = 1 := by grind
  have o := thirdOffset sl l g rm j cf ef
  have iv := Field.mul_inv_cancel ne
  have de : d = M*Z+K-v := by grind
  rw [slant h p q sl l g,point_eq sl.third]
  exact ⟨True.intro, show Z = u+r*d by grind, show -(M*Z+K) = -(v+d) by grind⟩

theorem mixed (h : CurveData a b) (p : View P true w s) (q : View Q false u v)
    (se : A = 1-v*s) (nz : A ≠ 0) (sr : r = (w-u*s)*A⁻¹) (st : t = s*A⁻¹)
    (cf : C = r*(3*u*u+a)-2*v) (ef : E = 1-3*u*r*r-C*t) (ne : E ≠ 0)
    (sd : d = C*E⁻¹) :
    View (plus h P Q) false (u+r*d) (-(v+d)) := by
  obtain ⟨e,rfl⟩ := affineView q
  have iv := Field.mul_inv_cancel ne
  cases P with
  | origin =>
    have i : 0 = w := p.2.1
    have j : 0 = s := p.2.2
    have z : r = 0 := by grind
    have l : E = 1 := by grind
    exact ⟨True.intro, show u = u+r*d by grind, show v = -(v+d) by grind⟩
  | aff x y f =>
    have i : x*y⁻¹ = w := p.2.1
    have j : y⁻¹ = s := p.2.2
    have inv := Field.mul_inv_cancel (show y ≠ 0 from p.1)
    have aa := Field.mul_inv_cancel nz
    exact mixedSecant h f e (by grind) (by grind) cf ef ne sd

#print axioms thirdOffset
#print axioms mixedSecant
#print axioms mixed
end
end ThetaWitness.OrdinaryModel.Cubic.Addition
