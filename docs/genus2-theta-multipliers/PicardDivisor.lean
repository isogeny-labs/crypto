import PicardPrincipal

/-! A degree-zero divisor is a difference of two equally long lists,
    with repetitions counted. Principality uses only rational functions
    and local equations. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}
variable {D₁ D₂ : Point a b → Int}

def countAt (R : Point a b) : List (Point a b) → Int
  | [] => 0
  | P::l => mark P R + countAt R l

def chordSum (h : CurveData a b) : List (Point a b) → Point a b
  | [] => .origin
  | P::l => plus h P (chordSum h l)

structure DivZero (a b : k) where
  pos : List (Point a b)
  neg : List (Point a b)
  balanced : pos.length = neg.length

namespace DivZero

def coeff (D : DivZero a b) (R : Point a b) := countAt R D.pos - countAt R D.neg

def single (P : Point a b) : DivZero a b := ⟨[P],[.origin],rfl⟩

def zero : DivZero a b := ⟨[],[],rfl⟩

def flip (D : DivZero a b) : DivZero a b := ⟨D.neg,D.pos,D.balanced.symm⟩

def join (D E : DivZero a b) : DivZero a b :=
  ⟨D.pos++E.pos,D.neg++E.neg,by simp [D.balanced,E.balanced]⟩

def total (h : CurveData a b) (D : DivZero a b) :=
  plus h (chordSum h D.pos) (opp (chordSum h D.neg))

theorem countJoin (R : Point a b) (l r : List (Point a b)) :
    countAt R (l++r) = countAt R l+countAt R r := by
  induction l with
  | nil => simp [countAt]
  | cons P l ih => simp only [List.cons_append,countAt,ih]; omega

theorem coeffJoin (D E : DivZero a b) (R : Point a b) :
    (D.join E).coeff R = D.coeff R+E.coeff R := by
  simp only [coeff,join,countJoin]; omega

theorem coeffFlip (D : DivZero a b) (R : Point a b) : D.flip.coeff R = -D.coeff R := by
  unfold coeff flip; dsimp only; omega

theorem coeffSingle (P R : Point a b) : (single P).coeff R = based P R := by
  simp [coeff,single,countAt,based]

theorem totalSingle (h : CurveData a b) (P : Point a b) : (single P).total h = P := by
  simp only [total,single,chordSum,opp,right]

theorem sumJoin (h : CurveData a b) (l r : List (Point a b)) :
    chordSum h (l++r) = plus h (chordSum h l) (chordSum h r) := by
  induction l with
  | nil => rfl
  | cons P l ih => simp only [List.cons_append,chordSum,ih,assoc]

theorem totalJoin (h : CurveData a b) (D E : DivZero a b) :
    (D.join E).total h = plus h (D.total h) (E.total h) := by
  simp only [total,join,sumJoin]
  letI := group h
  suffices ∀ x y z w : Point a b, (x+y) + -(z+w) = (x + -z)+(y + -w) from this _ _ _ _
  intros; grind

theorem totalFlip (h : CurveData a b) (D : DivZero a b) :
    D.flip.total h = opp (D.total h) := by
  letI := group h
  suffices ∀ x y : Point a b, y + -x = -(x + -y) from this _ _
  intros; grind

theorem reduceList (h : CurveData a b) (l : List (Point a b)) :
    Principal (fun R => countAt R l - (l.length:Int)*mark .origin R - based (chordSum h l) R) := by
  induction l with
  | nil => exact Principal.zero.congr fun R => by simp [countAt,chordSum,basedOrigin]
  | cons P l ih =>
    apply (ih.add (chordPrincipal h P (chordSum h l))).congr
    intro R
    simp only [countAt,chordSum,List.length_cons,Int.natCast_add,Int.natCast_one,Int.add_mul,
      Int.one_mul,based]
    omega

theorem reduce (h : CurveData a b) (D : DivZero a b) :
    Principal (fun R => D.coeff R - based (D.total h) R) := by
  have l := (reduceList h D.pos).sub (reduceList h D.neg)
  have r := chordPrincipal h (chordSum h D.pos) (opp (chordSum h D.neg))
  have t := chordPrincipal h (chordSum h D.neg) (opp (chordSum h D.neg))
  apply ((l.add r).sub t).congr
  intro R
  simp only [coeff,total,D.balanced,inverse,basedOrigin]
  omega

theorem criterion (H : Closed k) (h : CurveData a b) (D : DivZero a b) :
    Principal D.coeff ↔ D.total h = .origin := by
  constructor
  · intro d
    apply (basedPrincipal H h _).mp
    exact (d.sub (D.reduce h)).congr fun _ => by omega
  intro z
  exact (D.reduce h).congr fun R => by rw [z,basedOrigin]; omega

theorem compare (H : Closed k) (h : CurveData a b) (D E : DivZero a b) :
    Principal (fun R => D.coeff R-E.coeff R) ↔ D.total h = E.total h := by
  have eq : (D.join E.flip).coeff = fun R => D.coeff R-E.coeff R := by
    funext R; rw [coeffJoin,coeffFlip]; omega
  rw [← eq,criterion H h,totalJoin,totalFlip]
  letI := group h
  suffices ∀ x y : Point a b, x + -y = 0 ↔ x = y from this _ _
  intros; constructor <;> intro <;> grind

#print axioms countJoin
#print axioms coeffJoin
#print axioms coeffFlip
#print axioms coeffSingle
#print axioms totalSingle
#print axioms sumJoin
#print axioms totalJoin
#print axioms totalFlip
#print axioms reduceList
#print axioms reduce
#print axioms criterion
#print axioms compare
end DivZero
end
end ThetaWitness.OrdinaryModel.Cubic
