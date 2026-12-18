import PicardResult

/-! Relative Frobenius between the two short equations. The two
    coefficient identifications are explicit. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}
open FrobField (primeSize)
variable {a' b' : k} [IsCharP k primeSize]

theorem addP (x y : k) : (x+y)^primeSize = x^primeSize+y^primeSize :=
  FrobField.characteristic x y (by decide)

theorem injP : Function.Injective (fun x : k => x^primeSize) := by
  intro x y e
  apply FrobField.inject
  change x^primeSize = y^primeSize at e
  change x^size = y^size
  rw [show size = primeSize*primeSize by decide,FrobField.nested,FrobField.nested,e]

omit [IsCharP k primeSize] in
theorem zeroP : (0:k)^primeSize = 0 := by
  rw [show primeSize = 1638609502+1 by decide,Semiring.pow_succ,Semiring.mul_zero]

theorem negP (x : k) : (-x)^primeSize = -(x^primeSize) := by
  have zero : x + -x = 0 := by grind
  have solve (s t : k) (e : 0 = s+t) : t = -s := by grind
  have e := addP x (-x)
  rw [zero,zeroP] at e
  exact solve _ _ e

theorem subP (x y : k) : (x-y)^primeSize = x^primeSize-y^primeSize := by
  rw [show x-y = x + -y by grind,addP,negP]; grind

theorem twoP : (2:k)^primeSize = 2 := by
  have two : (1:k)+1 = 2 := by grind
  have e := addP (1:k) 1
  rw [Semiring.one_pow,two] at e
  exact e

theorem threeP : (3:k)^primeSize = 3 := by
  have three : (2:k)+1 = 3 := by grind
  have e := addP (2:k) 1
  rw [Semiring.one_pow,twoP,three] at e
  exact e

def relative (a' b' : k) : Point a b → Point a' b'
  | .origin => .origin
  | .aff x y _ => point a' b' (x^primeSize) (y^primeSize)

variable (ha : a^primeSize = a') (hb : b^primeSize = b')
include ha hb

theorem relativeStable : y^primeSize*y^primeSize = poly a' b' (x^primeSize) ↔
    y*y = poly a b x := by
  have rhs : (poly a b x)^primeSize = poly a' b' (x^primeSize) := by
    unfold poly; simp only [addP,CommSemiring.mul_pow,ha,hb]
  rw [← rhs,← CommSemiring.mul_pow]
  exact ⟨fun e => injP e, fun e => congrArg (fun w : k => w^primeSize) e⟩

theorem relativeAff (e : y*y = poly a b x) :
    relative a' b' (.aff x y e) = .aff (x^primeSize) (y^primeSize)
      ((relativeStable ha hb).mpr e) := point_eq _

theorem raisesP : Raises (relative (a:=a) (b:=b) a' b') primeSize :=
  ⟨zeroP,subP,injP,rfl,fun e => ⟨_,relativeAff ha hb e⟩⟩

theorem relativeData (H : Closed k) (h : CurveData a b) : CurveData a' b' := by
  refine ⟨h.two,?_⟩
  intro X Y Z c f g l
  obtain ⟨x,rfl⟩ := H.perfect X
  obtain ⟨y,rfl⟩ := H.perfect Y
  obtain ⟨z,rfl⟩ := H.perfect Z
  have s := h.smooth x y z (by
      apply injP; simp only [addP,CommSemiring.mul_pow,ha,hb]; exact c)
    (by apply injP; simp only [addP,CommSemiring.mul_pow,ha,threeP,zeroP]; exact f)
    (by apply injP; simp only [CommSemiring.mul_pow,twoP,zeroP]; exact g)
    (by apply injP; simp only [addP,CommSemiring.mul_pow,ha,hb,twoP,threeP]; exact l)
  simp only [s.1,s.2.1,s.2.2,zeroP,and_self]

theorem relativeOnto (H : Closed k) (P : Point a' b') :
    ∃ Q : Point a b, relative a' b' Q = P := by
  cases P with
  | origin => exact ⟨.origin,rfl⟩
  | aff x y e =>
    obtain ⟨u,rfl⟩ := H.perfect x
    obtain ⟨v,rfl⟩ := H.perfect y
    exact ⟨.aff u v ((relativeStable ha hb).mp e),relativeAff ha hb _⟩

theorem relativeInj : Function.Injective (relative (a:=a) (b:=b) a' b') := by
  intro P Q e
  cases P <;> cases Q
  · rfl
  · rw [relative,relativeAff ha hb] at e; cases e
  · rw [relativeAff ha hb,relative] at e; cases e
  case aff.aff x y p u v q =>
    rw [relativeAff ha hb p,relativeAff ha hb q] at e
    obtain ⟨hx,hy⟩ := Point.aff.inj e
    have ex : x = u := injP hx
    have ey : y = v := injP hy
    subst u v
    rfl

variable {m c z : k}
theorem Slice.relative (s : Slice a b m c x u z) :
    Slice a' b' (m^primeSize) (c^primeSize) (x^primeSize) (u^primeSize) (z^primeSize) := by
  obtain ⟨l,i,j⟩ := s
  have f := congrArg (fun t : k => t^primeSize) l
  have g := congrArg (fun t : k => t^primeSize) i
  have r := congrArg (fun t : k => t^primeSize) j
  simp only [addP,subP,CommSemiring.mul_pow,twoP,ha,hb] at f g r
  exact ⟨f,g,r⟩

omit ha hb in
theorem alongP (e : y = m*x+c) : y^primeSize = m^primeSize*x^primeSize+c^primeSize := by
  rw [e,addP,CommSemiring.mul_pow]

theorem relativeAdd (d : CurveData a b) (t : CurveData a' b') (P Q : Point a b) :
    relative a' b' (plus d P Q) = plus t (relative a' b' P) (relative a' b' Q) := by
  cases P with
  | origin => rfl
  | aff x y p =>
    cases Q with
    | origin => rw [right]; exact (right t _).symm
    | aff u v q =>
      rw [relativeAff ha hb p,relativeAff ha hb q]
      by_cases h : x = u ∧ y = -v
      · have pair : x^primeSize = u^primeSize ∧ y^primeSize = -(v^primeSize) :=
          ⟨congrArg (fun w : k => w^primeSize) h.1, by rw [h.2,negP]⟩
        have eq : plus d (.aff x y p) (.aff u v q) = .origin :=
          (result d p q).choose_spec.1 h
        rw [eq]
        exact ((result t ((relativeStable ha hb).mpr p) ((relativeStable ha hb).mpr q)).choose_spec.1 pair).symm
      obtain ⟨m,c,z,l,r,s⟩ := existsSlice d p q h
      rw [slant d p q s l r,point_eq s.third,relativeAff ha hb s.third,
          slant t _ _ (Slice.relative ha hb s) (alongP l) (alongP r)]
      rw [← point_eq ((relativeStable ha hb).mpr s.third),negP,addP,CommSemiring.mul_pow]


theorem relativeTimes (d : CurveData a b) (t : CurveData a' b') (P : Point a b) (n : Nat) :
    relative a' b' (times d P n) = times t (relative a' b' P) n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [times,times,relativeAdd ha hb d t,ih]

theorem relativeSquare (P : Point a b) :
    relative a b (relative a' b' P) = powerMap P := by
  cases P with
  | origin => rfl
  | aff x y p =>
    rw [relativeAff ha hb p,relative,powerMap,show size = primeSize*primeSize by decide,
      FrobField.nested,FrobField.nested]

#print axioms addP
#print axioms injP
#print axioms zeroP
#print axioms negP
#print axioms subP
#print axioms twoP
#print axioms threeP
#print axioms relativeStable
#print axioms relativeAff
#print axioms raisesP
#print axioms relativeData
#print axioms relativeOnto
#print axioms relativeInj
#print axioms Slice.relative
#print axioms alongP
#print axioms relativeAdd
#print axioms relativeTimes
#print axioms relativeSquare
end
end ThetaWitness.OrdinaryModel.Cubic
