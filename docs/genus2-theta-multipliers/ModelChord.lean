import ModelEquation
import ModelLines

/-! The projective points of a smooth short Weierstrass cubic. Work
    with coefficients so that a repeated abscissa records a tangent. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
open Classical
variable {k : Type} [Field k] {a b m c x u z y v : k}

structure CurveData (a b : k) : Prop where
  two : (2:k) ≠ 0
  smooth : Smooth a b

def Slice (a b m c x u z : k) : Prop :=
  x+u+z = m*m ∧ x*u+x*z+u*z = a-2*m*c ∧ x*u*z = c*c-b

theorem Slice.eval (s : Slice a b m c x u z) (t : k) :
    poly a b t - (m*t+c)*(m*t+c) = (t-x)*(t-u)*(t-z) := by
  unfold poly
  obtain ⟨h,i,j⟩ := s
  grind

theorem Slice.swap (s : Slice a b m c x u z) : Slice a b m c u x z := by
  unfold Slice at *
  grind

theorem Slice.reverse (s : Slice a b m c x u z) : Slice a b (-m) (-c) x z u := by
  unfold Slice at *
  grind

theorem coefficients (h : CurveData a b)
    (e : ∀ t, poly a b t - (m*t+c)*(m*t+c) = (t-x)*(t-u)*(t-z)) :
    Slice a b m c x u z := by
  have f := e 0
  have g := e 1
  have i := e (-1)
  unfold poly at f g i
  have j : 2*(x+u+z-m*m) = 0 := by grind
  have t := (Field.of_mul_eq_zero j).resolve_left h.two
  unfold Slice
  grind

theorem regular (h : CurveData a b) (e : y*y = poly a b x) (d : 2*y*m = 3*x*x+a) :
    y ≠ 0 := by
  intro zero
  unfold poly at e
  have bad := h.smooth x y 1 (by grind) (by grind) (by grind) (by grind)
  have two := h.two
  grind

theorem tangent (s : Slice a b m c x x z) (l : y = m*x+c) :
    2*y*m = 3*x*x+a := by
  unfold Slice at s
  grind

theorem solve {r : k} (nz : r ≠ 0) (t : k) : ∃ w, r*w = t :=
  ⟨r⁻¹*t, by rw [← Semiring.mul_assoc,Field.mul_inv_cancel nz,Semiring.one_mul]⟩

theorem existsSlice (h : CurveData a b) (p : y*y = poly a b x) (q : v*v = poly a b u)
    (nv : ¬ (x = u ∧ y = -v)) :
    ∃ m c z, y = m*x+c ∧ v = m*u+c ∧ Slice a b m c x u z := by
  have slope : ∃ m, x = u ∧ y = v ∧ y ≠ 0 ∧ (y+y)*m = x*x+(x*x+x*x)+a ∨
      u-x ≠ 0 ∧ (u-x)*m = v-y := by
    by_cases e : x = u
    · subst u
      have eq : (y+v)*(y-v) = 0 := by grind
      have t : y-v = 0 := (Field.of_mul_eq_zero eq).resolve_left (by grind)
      obtain ⟨m,l⟩ := solve (r:=y+y) (by grind) (x*x+(x*x+x*x)+a)
      exact ⟨m, .inl ⟨rfl,by grind,by grind,l⟩⟩
    · obtain ⟨m,l⟩ := solve (r:=u-x) (by grind) (v-y)
      exact ⟨m,.inr ⟨by grind,l⟩⟩
  obtain ⟨m,sm⟩ := slope
  unfold poly at p q
  obtain ⟨l,d⟩ := secondRoot p q sm
  unfold line at l
  refine ⟨m,y-m*x,m*m-x-u,by grind,by grind,coefficients h ?_⟩
  intro t
  rw [show m*t+(y-m*x) = line m x y t by unfold line; grind]
  exact cut p d rfl t

inductive Point (a b : k)
  | origin
  | aff (x y : k) (onCurve : y*y = poly a b x)

def point (a b x y : k) : Point a b :=
  if e : y*y = poly a b x then .aff x y e else .origin

theorem point_eq (e : y*y = poly a b x) : point a b x y = .aff x y e := dite_eq_left e

def opp : Point a b → Point a b
  | .origin => .origin
  | .aff x y p => .aff x (-y) (by grind)

theorem twice (P : Point a b) : opp (opp P) = P := by
  cases P with
  | origin => rfl
  | aff x y p => simp only [opp,AddCommGroup.neg_neg]

#print axioms Slice.eval
#print axioms Slice.swap
#print axioms Slice.reverse
#print axioms coefficients
#print axioms regular
#print axioms tangent
#print axioms solve
#print axioms existsSlice
#print axioms point_eq
#print axioms twice
end
end ThetaWitness.OrdinaryModel.Cubic

namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
open Classical
variable {k : Type} [Field k] {a b m c x u z y v : k}
variable (h : CurveData a b)

include h
theorem unique (p : y*y = poly a b x)
    {n d w : k} (s : Slice a b m c x u z) (t : Slice a b n d x u w)
    (l : y = m*x+c) (r : v = m*u+c) (i : y = n*x+d) (j : v = n*u+d) :
    m = n ∧ c = d ∧ z = w := by
  have mn : m = n := by
    by_cases e : x = u
    · subst u
      have f := tangent s l
      have g := tangent t i
      have nz := regular h p f
      have ne : 2*y ≠ 0 := fun bad => nz ((Field.of_mul_eq_zero bad).resolve_left h.two)
      have eq := (Field.of_mul_eq_zero (show 2*y*(m-n) = 0 by grind)).resolve_left ne
      grind
    · have eq := (Field.of_mul_eq_zero (show (x-u)*(m-n) = 0 by grind)).resolve_left (by grind)
      grind
  have f := s.1
  have g := t.1
  grind

theorem result (p : y*y = poly a b x) (q : v*v = poly a b u) :
    ∃ P : Point a b, ((x = u ∧ y = -v) → P = .origin) ∧
      ∀ m c z, y = m*x+c → v = m*u+c → Slice a b m c x u z →
        P = point a b z (-(m*z+c)) := by
  by_cases nv : x = u ∧ y = -v
  · refine ⟨.origin,fun _ => rfl,?_⟩
    intro m c z l r s
    obtain ⟨rfl,e⟩ := nv
    have ne := regular h p (tangent s l)
    have eq := (Field.of_mul_eq_zero (show 2*y = 0 by grind)).resolve_left h.two
    contradiction
  obtain ⟨m,c,z,l,r,s⟩ := existsSlice h p q nv
  refine ⟨point a b z (-(m*z+c)),fun e => (nv e).elim,?_⟩
  intro n d w i j t
  obtain ⟨rfl,rfl,rfl⟩ := unique h p s t l r i j
  rfl

def plus : Point a b → Point a b → Point a b
  | .origin,Q => Q
  | P,.origin => P
  | .aff _ _ p, .aff _ _ q => (result h p q).choose

theorem right (P : Point a b) : plus h P .origin = P := by cases P <;> rfl

theorem inverse (P : Point a b) : plus h P (opp P) = .origin := by
  cases P with
  | origin => rfl
  | aff x y p =>
    exact (result h p (show (-y)*(-y) = poly a b x by grind)).choose_spec.1 ⟨rfl,by grind⟩

theorem slant (p : y*y = poly a b x) (q : v*v = poly a b u)
    (s : Slice a b m c x u z) (l : y = m*x+c) (r : v = m*u+c) :
    plus h (.aff x y p) (.aff u v q) = point a b z (-(m*z+c)) :=
  (result h p q).choose_spec.2 m c z l r s

theorem comm (P Q : Point a b) : plus h P Q = plus h Q P := by
  cases P <;> cases Q
  · rfl
  · rfl
  · rfl
  case aff.aff x y p u v q =>
    by_cases nv : x = u ∧ y = -v
    · exact ((result h p q).choose_spec.1 nv).trans
        ((result h q p).choose_spec.1 ⟨nv.1.symm,by grind⟩).symm
    obtain ⟨m,c,z,l,r,s⟩ := existsSlice h p q nv
    rw [slant h p q s l r,slant h q p s.swap r l]

omit h in
theorem Slice.third (s : Slice a b m c x u z) :
    (-(m*z+c))*(-(m*z+c)) = poly a b z := by
  have e := s.eval z
  grind

theorem undo (P Q : Point a b) : plus h (opp P) (plus h P Q) = Q := by
  cases P with
  | origin => rfl
  | aff x y p =>
    cases Q with
    | origin =>
      rw [right,comm,inverse]
    | aff u v q =>
      by_cases nv : x = u ∧ y = -v
      · rw [show plus h (.aff x y p) (.aff u v q) = .origin from
            (result h p q).choose_spec.1 nv,right]
        obtain ⟨rfl,rfl⟩ := nv
        simp only [opp,AddCommGroup.neg_neg]
      obtain ⟨m,c,z,l,r,s⟩ := existsSlice h p q nv
      rw [slant h p q s l r,point_eq s.third,opp,
        slant h _ _ s.reverse (by grind) (by grind),
        show -(-m*u + -c) = v by grind,point_eq q]

#print axioms unique
#print axioms result
#print axioms right
#print axioms inverse
#print axioms slant
#print axioms comm
#print axioms undo
end
end ThetaWitness.OrdinaryModel.Cubic
