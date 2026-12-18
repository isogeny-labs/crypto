import ModelCoordinate

/-! Homogeneous abscissas on the quotient by negation.
    The pair (0,0) is excluded, also at infinity. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

def At : Point a b → k → k → Prop
  | .origin, X, Z => Z = 0 ∧ X ≠ 0
  | .aff x _ _, X, Z => Z ≠ 0 ∧ X = x*Z

def dn (a b X Z : k) := (X*X-a*(Z*Z))*(X*X-a*(Z*Z))-8*b*X*(Z*Z)*Z
def dd (a b X Z : k) := 4*Z*(X*X*X+a*X*(Z*Z)+b*(Z*Z)*Z)
def cross (X Z U W : k) := X*W-U*Z
def jd (X Z U W : k) := cross X Z U W * cross X Z U W
def jn (a b t X Z U W : k) :=
  2*(X*U+a*(Z*W))*(X*W+U*Z)+4*b*(Z*W)*(Z*W)-t*jd X Z U W

theorem nzMul {c d : k} (l : c ≠ 0) (r : d ≠ 0) : c*d ≠ 0 :=
  fun e => r ((Field.of_mul_eq_zero e).resolve_left l)

theorem At.scale {P : Point a b} (p : At P X Z) (h : s ≠ 0) :
    At P (s*X) (s*Z) := by
  cases P <;> rw [At] at p ⊢
  · exact ⟨by rw [p.1,Semiring.mul_zero],nzMul h p.2⟩
  · exact ⟨nzMul h p.1,by rw [p.2]; grind⟩

theorem At.zero {P : Point a b} (e : At P X Z) : Z = 0 ↔ P = .origin := by
  cases P <;> simp only [At] at e <;> grind

variable (h : CurveData a b)

theorem tangentProduct {m z : k} (p : y*y = poly a b x)
    (e : 2*y*m = 3*x*x+a) (f : x+x+z = m*m) :
    dn a b x 1 = z*dd a b x 1 := by
  have sq := congrArg (fun q : k => q*q) e
  change 2*y*m*(2*y*m) = (3*x*x+a)*(3*x*x+a) at sq
  unfold dn dd
  unfold poly at p
  grind

theorem doubleOne (p : y*y = poly a b x) :
    At (plus h (.aff x y p) (.aff x y p)) (dn a b x 1) (dd a b x 1) := by
  by_cases ey : y = -y
  · have v : plus h (.aff x y p) (.aff x y p) = .origin :=
      (result h p p).choose_spec.1 ⟨rfl,ey⟩
    have yz := (Field.of_mul_eq_zero (show 2*y = 0 by grind)).resolve_left h.two
    have d : 3*x*x+a ≠ 0 := by
      intro bad
      exact regular h p (m:=0) (by grind) yz
    rw [v,At]
    have eq : dn a b x 1 = (3*x*x+a)*(3*x*x+a) := by
      unfold dn
      unfold poly at p
      grind
    rw [eq]
    exact ⟨by unfold dd; unfold poly at p; grind,nzMul d d⟩
  obtain ⟨m,c,z,l,_,f⟩ := existsSlice h p p (by grind)
  rw [slant h p p f l l,point_eq f.third,At]
  refine ⟨?_,tangentProduct p (tangent f l) f.1⟩
  have n := regular h p (tangent f l)
  have eq : dd a b x 1 = 2*y*(2*y) := by unfold dd; unfold poly at p; grind
  rw [eq]
  exact nzMul (nzMul h.two n) (nzMul h.two n)

theorem doubleAt {P : Point a b} (e : At P X Z) :
    At (plus h P P) (dn a b X Z) (dd a b X Z) := by
  cases P with
  | origin =>
    rw [At] at e
    change At (Point.origin (a:=a) (b:=b)) _ _
    rw [e.1,At,show dn a b X 0 = X*X*(X*X) by unfold dn; grind]
    exact ⟨by unfold dd; grind,nzMul (nzMul e.2 e.2) (nzMul e.2 e.2)⟩
  | aff x y p =>
    rw [At] at e
    have n := nzMul e.1 e.1
    rw [e.2,show dn a b (x*Z) Z = Z*Z*(Z*Z)*dn a b x 1 by unfold dn; grind,
      show dd a b (x*Z) Z = Z*Z*(Z*Z)*dd a b x 1 by unfold dd; grind]
    exact (doubleOne h p).scale (nzMul n n)

theorem secant {m c z : k} (l : y = m*x+c) (r : v = m*u+c)
    (f : Slice a b m c x u z) :
    (x+u+z)*((x-u)*(x-u)) = (y-v)*(y-v) := by
  rw [f.1,l,r]
  grind

theorem joinOne (p : y*y = poly a b x) (q : v*v = poly a b u)
    (e : s*s = poly a b t)
    (diff : plus h (.aff x y p) (opp (.aff u v q)) = .aff t s e) :
    At (plus h (.aff x y p) (.aff u v q)) (jn a b t x 1 u 1) (jd x 1 u 1) := by
  by_cases eq : x = u
  · subst u
    have ne : y ≠ v := by
      intro ey
      subst v
      rw [inverse] at diff
      contradiction
    have oppY : y = -v := by
      have r := (Field.of_mul_eq_zero (show (y-v)*(y+v) = 0 by grind)).resolve_left (by grind)
      grind
    have nz : y ≠ 0 := by grind
    have vertical : plus h (.aff x y p) (.aff x v q) = .origin :=
      (result h p q).choose_spec.1 ⟨rfl,oppY⟩
    have val : jn a b t x 1 x 1 = 2*y*(2*y) := by
      unfold jn jd cross
      unfold poly at p
      grind
    rw [vertical,At,val]
    exact ⟨by unfold jd cross; grind,nzMul (nzMul h.two nz) (nzMul h.two nz)⟩
  obtain ⟨m,c,z,l,r,f⟩ := existsSlice h p q (by grind)
  have neg : (-v)*(-v) = poly a b u := by grind
  obtain ⟨n,d,w,i,j,g⟩ := existsSlice h p neg (by grind)
  rw [opp,slant h p neg g i j,point_eq g.third] at diff
  have wt := (Point.aff.inj diff).1
  rw [slant h p q f l r,point_eq f.third,At]
  have nz : x*1-u*1 ≠ 0 := by grind
  refine ⟨nzMul nz nz,?_⟩
  have first := secant l r f
  have second := secant i j g
  unfold poly at p q
  unfold jn jd cross
  grind

theorem joinAt {P Q : Point a b} (p : At P X Z) (q : At Q U W)
    (e : s*s = poly a b t) (diff : plus h P (opp Q) = .aff t s e) :
    At (plus h P Q) (jn a b t X Z U W) (jd X Z U W) := by
  cases P <;> cases Q
  · contradiction
  case origin.aff u v l =>
    simp only [At] at p q
    change opp (.aff u v l) = .aff t s e at diff
    rw [opp] at diff
    have ut := (Point.aff.inj diff).1
    change At (.aff u v l) _ _
    rw [At,p.1,q.2]
    have nz : X*W-u*W*0 ≠ 0 := by
      have := nzMul p.2 q.1
      grind
    exact ⟨nzMul nz nz,by unfold jn jd cross; grind⟩
  case aff.origin x y l =>
    simp only [At] at p q
    change Point.aff x y l = .aff t s e at diff
    have xt := (Point.aff.inj diff).1
    rw [right,At,p.2,q.1]
    have nz : x*Z*0-U*Z ≠ 0 := by
      have := nzMul q.2 p.1
      grind
    exact ⟨nzMul nz nz,by unfold jn jd cross; grind⟩
  case aff.aff x y l u v r =>
    simp only [At] at p q
    have nz := nzMul p.1 q.1
    rw [p.2,q.2,
      show jn a b t (x*Z) Z (u*W) W = Z*W*(Z*W)*jn a b t x 1 u 1 by
        unfold jn jd cross; grind,
      show jd (x*Z) Z (u*W) W = Z*W*(Z*W)*jd x 1 u 1 by unfold jd cross; grind]
    exact (joinOne h l r e diff).scale (nzMul nz nz)

#print axioms nzMul
#print axioms At.scale
#print axioms At.zero
#print axioms tangentProduct
#print axioms doubleOne
#print axioms doubleAt
#print axioms secant
#print axioms joinOne
#print axioms joinAt
end
end ThetaWitness.OrdinaryModel.Cubic
