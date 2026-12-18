import PicardSubstitution

/-! Pullback on degree-zero classes by a coordinate power map.
    Repeating the unique preimage n times agrees with pulling back
    the local equations, also at infinity and at ramified points. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}

theorem paramOrder (P : Point a b) : OrderAt P (param P) 1 :=
  ⟨_,_,.const 1,.const 1,valueOne P,valueOne P,.all fun _ _ _ => by rw [Field.zpow_one]⟩

theorem repeatCount (R P : Point a b) (n : Nat) :
    countAt R (List.replicate n P) = (n:Int)*mark P R := by
  induction n with
  | zero => simp [countAt]
  | succ n ih =>
    rw [List.replicate_succ,countAt,ih,Int.natCast_succ,Int.add_mul,Int.one_mul,Int.add_comm]

theorem repeatSum (h : CurveData a b) (P : Point a b) (n : Nat) :
    chordSum h (List.replicate n P) = times h P n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [List.replicate_succ,chordSum,ih,times]

variable {a' b' : k} {φ : Point a b → Point a' b'}

def fibers (u : Point a' b' → Point a b) (n : Nat) (l : List (Point a' b')) :=
  l.flatMap (fun P => List.replicate n (u P))

theorem fiberLength (u : Point a' b' → Point a b) (n : Nat) (l : List (Point a' b')) :
    (fibers u n l).length = n*l.length := by
  unfold fibers
  induction l with
  | nil => simp
  | cons x l ih => rw [List.flatMap_cons,List.length_append,List.length_replicate,ih,
                        List.length_cons,Nat.mul_succ,Nat.add_comm]

theorem fiberCoeff (u : Point a' b' → Point a b) (n : Nat)
    (e : ∀ P Q, u P = Q ↔ P = φ Q) (R : Point a b) (l : List (Point a' b')) :
    countAt R (fibers u n l) = (n:Int)*countAt (φ R) l := by
  induction l with
  | nil => simp [fibers,countAt]
  | cons P l ih =>
    have eq : mark (u P) R = mark P (φ R) := by
      unfold mark
      rw [show (R = u P) = (φ R = P) by exact propext (eq_comm.trans ((e P R).trans eq_comm))]
    rw [show fibers u n (P::l) = List.replicate n (u P) ++ fibers u n l by simp [fibers],
      DivZero.countJoin,repeatCount,eq,ih,countAt,Int.mul_add]

def inverseImage (u : Point a' b' → Point a b) (n : Nat) (D : DivZero a' b') : DivZero a b :=
  ⟨fibers u n D.pos,fibers u n D.neg,by rw [fiberLength,fiberLength,D.balanced]⟩

theorem imageCoeff (u : Point a' b' → Point a b) (n : Nat)
    (e : ∀ P Q, u P = Q ↔ P = φ Q) (R : Point a b) (D : DivZero a' b') :
    (inverseImage u n D).coeff R = (n:Int)*D.coeff (φ R) := by
  simp only [inverseImage,DivZero.coeff,fiberCoeff u n e,Int.mul_sub]

theorem imageSingle (u : Point a' b' → Point a b) (n : Nat) (z : u .origin = .origin)
    (h : CurveData a b) (P : Point a' b') :
    (inverseImage u n (.single P)).total h = times h (u P) n := by
  have t : times h .origin n = .origin := by
    induction n with
    | zero => rfl
    | succ n ih => rw [times,ih,plus]
  simp only [DivZero.total,inverseImage,DivZero.single,fibers,List.flatMap_cons,
    List.flatMap_nil,List.append_nil,repeatSum,z,t,opp,right]

variable (hφ : Raises φ n)
include hφ

theorem ramification (H : Closed k) (h : CurveData a b) (P : Point a b) (i : Int) :
    OrderAt P (substitute n (param (φ P))) i ↔ i = (n:Int) := by
  have d := OrderAt.pull hφ (P:=P) (paramOrder (φ P))
  rw [Int.mul_one] at d
  have nz : Live a b (substitute n (param (φ P))) := Generic.pull hφ (paramLive _)
  exact ⟨fun z => z.unique H h d nz, fun eq => eq.symm ▸ d⟩

theorem principalPull {D : Point a' b' → Int} (d : Principal D) :
    Principal (fun R => (n:Int)*D (φ R)) := by
  obtain ⟨f,g,s⟩ := d
  exact ⟨_,g.pull hφ,fun R => OrderAt.pull hφ (P:=R) (s _)⟩

theorem pullRespects (u : Point a' b' → Point a b) (e : ∀ P Q, u P = Q ↔ P = φ Q)
    (D E : DivZero a' b') (eq : classOf D = classOf E) :
    classOf (inverseImage u n D) = classOf (inverseImage u n E) := by
  apply (classEq _ _).mpr
  apply (principalPull hφ ((classEq _ _).mp eq)).congr
  intro R
  rw [imageCoeff u n e,imageCoeff u n e,Int.mul_sub]

def picPull (hφ : Raises φ n)
    (u : Point a' b' → Point a b) (e : ∀ P Q, u P = Q ↔ P = φ Q) :
    PicZero a' b' → PicZero a b :=
  Quotient.lift (fun D => classOf (inverseImage u n D))
    (fun D E i => pullRespects hφ u e D E (Quotient.sound i))

theorem picPullAdd (u : Point a' b' → Point a b) (e : ∀ P Q, u P = Q ↔ P = φ Q)
    (x y : PicZero a' b') :
    picPull hφ u e (picAdd x y) = picAdd (picPull hφ u e x) (picPull hφ u e y) := by
  refine Quotient.inductionOn₂ x y ?_
  intro D E
  apply coeffExt (inverseImage u n (D.join E))
    ((inverseImage u n D).join (inverseImage u n E))
  intro R
  rw [DivZero.coeffJoin,imageCoeff u n e,imageCoeff u n e,imageCoeff u n e,
    DivZero.coeffJoin,Int.mul_add]

#print axioms paramOrder
#print axioms repeatCount
#print axioms repeatSum
#print axioms fiberLength
#print axioms fiberCoeff
#print axioms imageCoeff
#print axioms imageSingle
#print axioms ramification
#print axioms principalPull
#print axioms pullRespects
#print axioms picPullAdd
end
end ThetaWitness.OrdinaryModel.Cubic
