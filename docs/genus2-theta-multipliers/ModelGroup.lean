import ModelChord

/-! Associativity by comparing the fourth intersections for two chords
    through a common point. No generic position hypothesis is needed. -/

namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
open Classical
variable {k : Type} [Field k] {a b m c x u z y v : k}

variable {n e w r H D : k}

/-- Divide each line section by the common root u. Subtraction
    works even if one of the lines is tangent at u. -/
theorem divided (s : Slice a b m c x u z) (t : Slice a b n e w u r)
    (l : v = m*u+c) (j : v = n*u+e) :
    (w-x)*(w-z) = (n-m)*((m+n)*(w-u)+2*v) := by
  obtain ⟨sx,sy,_⟩ := s
  obtain ⟨tx,ty,_⟩ := t
  grind

theorem across (s : Slice a b m c x u z) (t : Slice a b n e w u r)
    (l : v = m*u+c) (j : v = n*u+e) (ne : n ≠ m) (scale : (n-m)*H = w-x) :
    H*(w-z) = (m+n)*(w-u)+2*v := by
  have f := divided s t l j
  have zero : (n-m)*(H*(w-z)-((m+n)*(w-u)+2*v)) = 0 := by grind
  have g := (Field.of_mul_eq_zero zero).resolve_left (by grind)
  grind

/-- The second chord has slope H-m. Its restriction factors with
    roots z, w and D, without division by any root differences. -/
theorem fourth (h : CurveData a b) (s : Slice a b m c x u z)
    (scale : (n-m)*H = w-x) (atW : H*(w-z) = (m+n)*(w-u)+2*(m*u+c))
    (last : D = u+H*H-H*(m+n)) :
    Slice a b (H-m) (-(H*z+c)) z w D := by
  have factor : ∀ t, (t-x)*(t-u)+2*H*(m*t+c)-H*H*(t-z) = (t-w)*(t-D) := by
    intro t
    grind
  apply coefficients h
  intro t
  calc
    _ = (t-x)*(t-u)*(t-z)+(t-z)*(2*H*(m*t+c)-H*H*(t-z)) := by
      have eq := s.eval t
      grind
    _ = (t-z)*((t-x)*(t-u)+2*H*(m*t+c)-H*H*(t-z)) := by grind
    _ = _ := by rw [factor]; grind

theorem common (s : Slice a b m c x u z) (t : Slice a b n e w u r)
    (l : v = m*u+c) (j : v = n*u+e)
    (scale : (n-m)*H = w-x) (last : D = u+H*H-H*(m+n)) :
    (H-m)*D + -(H*z+c) = (H-n)*D + -(H*r+e) := by
  have f := s.1
  have g := t.1
  grind

#print axioms divided
#print axioms across
#print axioms fourth
#print axioms common
end
end ThetaWitness.OrdinaryModel.Cubic

namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
open Classical
variable {k : Type} [Field k] {a b m c x u z y v : k}

variable {n e w r Y : k} (h : CurveData a b)

theorem through (p : y*y = poly a b x) (q : v*v = poly a b u)
    (o : Y*Y = poly a b w) (s : Slice a b m c x u z) (t : Slice a b n e w u r)
    (i : y = m*x+c) (l : v = m*u+c) (j : v = n*u+e) (k' : Y = n*w+e)
    (ne : n ≠ m) {H D : k} (scale : (n-m)*H = w-x) (last : D = u+H*H-H*(m+n)) :
    plus h (plus h (.aff x y p) (.aff u v q)) (.aff w Y o) =
      point a b D (-((H-m)*D + -(H*z+c))) := by
  have f := across s t l j ne scale
  rw [l] at f
  have g := fourth h s scale f last
  rw [slant h p q s i l,point_eq s.third]
  exact slant h _ _ g (by grind) (by grind)

theorem coincident (p : y*y = poly a b x) (q : v*v = poly a b u)
    (o : Y*Y = poly a b w) (s : Slice a b m c x u z) (t : Slice a b m e w u r)
    (i : y = m*x+c) (l : v = m*u+c) (j : v = m*u+e) (k' : Y = m*w+e)
    (ne : w ≠ x) :
    plus h (plus h (.aff x y p) (.aff u v q)) (.aff w Y o) = .origin := by
  have g := divided s t l j
  have wz := (Field.of_mul_eq_zero (show (w-x)*(w-z) = 0 by grind)).resolve_left (by grind)
  rw [slant h p q s i l,show z = w by grind,show m*w+c = Y by grind,
    point_eq (show (-Y)*(-Y) = poly a b w by grind)]
  exact (result h (show (-Y)*(-Y) = poly a b w by grind) o).choose_spec.1 ⟨rfl,rfl⟩

theorem affine (p : y*y = poly a b x) (q : v*v = poly a b u) (o : Y*Y = poly a b w) :
    plus h (plus h (.aff x y p) (.aff u v q)) (.aff w Y o) =
    plus h (plus h (.aff w Y o) (.aff u v q)) (.aff x y p) := by
  by_cases f : x = u ∧ y = -v
  · obtain ⟨rfl,rfl⟩ := f
    change plus h (plus h (opp (.aff x v q)) (.aff x v q)) (.aff w Y o) =
      plus h _ (opp (.aff x v q))
    rw [comm h (opp _),inverse,comm h _ (opp _),comm h (.aff w Y o),undo]
    rfl
  by_cases g : w = u ∧ Y = -v
  · obtain ⟨rfl,rfl⟩ := g
    change plus h _ (opp (.aff w v q)) =
      plus h (plus h (opp (.aff w v q)) (.aff w v q)) (.aff x y p)
    rw [comm h (opp _),inverse,comm h _ (opp _),comm h (.aff x y p),undo]
    rfl
  obtain ⟨m,c,z,i,l,s⟩ := existsSlice h p q f
  obtain ⟨n,e,r,k',j,t⟩ := existsSlice h o q g
  by_cases ne : n = m
  · subst n
    by_cases wx : w = x
    · have yy : Y = y := by grind
      subst w Y
      rfl
    rw [coincident h p q o s t i l j k' wx,coincident h o q p t s k' j l i (Ne.symm wx)]
  obtain ⟨H,scale⟩ := solve (r:=n-m) (by grind) (w-x)
  let D := u+H*H-H*(m+n)
  have alt : (m-n)*H = x-w := by grind
  rw [through h p q o s t i l j k' ne scale (show D = _ from rfl),
      through h o q p t s k' j l i (Ne.symm ne) alt (show D = u+H*H-H*(n+m) by unfold D; grind),
      common s t l j scale (show D = _ from rfl)]

theorem assoc (P Q R : Point a b) :
    plus h (plus h P Q) R = plus h P (plus h Q R) := by
  cases P with
  | origin => rfl
  | aff x y p =>
    cases Q with
    | origin => rfl
    | aff u v q =>
      cases R with
      | origin => rw [right,right]
      | aff w Y o => rw [comm h (.aff u v q),comm h (.aff x y p) (plus h _ _),affine h p q o]

#print axioms through
#print axioms coincident
#print axioms affine
#print axioms assoc
end
end ThetaWitness.OrdinaryModel.Cubic

namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
open Classical
variable {k : Type} [Field k] {a b m c x u z y v : k}

variable (h : CurveData a b)

def times (P : Point a b) : Nat → Point a b
  | 0 => .origin
  | n+1 => plus h P (times P n)

def multiple (P : Point a b) : Int → Point a b
  | .ofNat n => times h P n
  | .negSucc n => times h (opp P) (n+1)

theorem step (P : Point a b) (n : Int) :
    multiple h P (n+1) = plus h P (multiple h P n) := by
  cases n with
  | ofNat n => rfl
  | negSucc n =>
    have back := undo h (opp P) (times h (opp P) n)
    rw [twice] at back
    cases n with
    | zero => exact back.symm
    | succ n =>
      rw [show Int.negSucc (n+1)+1 = Int.negSucc n by omega]
      exact back.symm

theorem back (P : Point a b) (n : Int) :
    multiple h P (n-1) = plus h (opp P) (multiple h P n) := by
  have f := step h P (n-1)
  rw [show n-1+1 = n by omega] at f
  rw [f,undo]

theorem linear (P : Point a b) (i j : Int) :
    multiple h P (i+j) = plus h (multiple h P i) (multiple h P j) := by
  cases i with
  | ofNat n =>
    induction n with
    | zero => rw [show Int.ofNat 0 + j = j from Int.zero_add j]; rfl
    | succ n ih =>
      rw [show Int.ofNat (n+1) + j = (Int.ofNat n + j)+1 by
        change (↑(n+1):Int) + j = ((↑n:Int) + j)+1
        omega,step,ih,←assoc]
      rfl
  | negSucc n =>
    induction n with
    | zero => rw [show Int.negSucc 0 + j = j-1 by omega,back]
              change _ = plus h (plus h (opp P) .origin) _
              rw [right]
    | succ n ih =>
      rw [show Int.negSucc (n+1) + j = (Int.negSucc n + j)-1 by omega,back,ih,←assoc]
      rfl

@[instance_reducible] def group : IntModule (Point a b) where
  zero := .origin
  add := plus h
  add_zero := right h
  add_comm := comm h
  add_assoc := assoc h
  neg := opp
  sub P Q := plus h P (opp Q)
  neg_add_cancel P := (comm h _ _).trans (inverse h P)
  sub_eq_add_neg _ _ := rfl
  nsmul := ⟨fun n P => times h P n⟩
  zsmul := ⟨fun n P => multiple h P n⟩
  zero_zsmul _ := rfl
  one_zsmul P := right h P
  add_zsmul i j P := linear h P i j
  zsmul_natCast_eq_nsmul _ _ := rfl

#print axioms step
#print axioms back
#print axioms linear
#print axioms group
end
end ThetaWitness.OrdinaryModel.Cubic
