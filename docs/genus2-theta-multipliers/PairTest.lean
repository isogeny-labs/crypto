import ImageSpace

/-! Regression for the domain of the pairing test in Square. -/
namespace ThetaSections.PairTest
open Lean.Grind
variable {k X : Type} (A : Space k X)

/-- A Space need not even be closed under intersections of opens. -/
def cylinders : Space k (X × X) where
  opened W := (∃ U, A.opened U ∧ W = pre Prod.fst U) ∨
              (∃ U, A.opened U ∧ W = pre Prod.snd U)
  reg _ _ := True
  glue := by intros; trivial

def Universal (S : Space k (X × X)) : Prop :=
  ∀ {Y : Type} {B : Space k Y} {f g : Y → X}, Regular B A f →
    Regular B A g → Regular B S (fun y => (f y,g y))

variable [IntModule X]

theorem collapse {S : Space k (X × X)} (all : Universal A S)
    (sum : Regular S A (fun z => z.1 + z.2))
    {U : X → Prop} (h : A.opened U) (x : X) (hx : U x) (y : X) : U y := by
  have fst : Regular (cylinders A) A Prod.fst :=
    ⟨fun V hv => .inl ⟨V,hv,rfl⟩, by intros; trivial⟩
  have snd : Regular (cylinders A) A Prod.snd :=
    ⟨fun V hv => .inr ⟨V,hv,rfl⟩, by intros; trivial⟩
  rcases ((sum.after (all fst snd)).cont U h) with ⟨V,_,e⟩ | ⟨V,_,e⟩
  · have eq (t : X) : U (0 + t) = V 0 := congrFun e (0,t)
    rw [← AddCommMonoid.zero_add x,eq] at hx
    rwa [← AddCommMonoid.zero_add y,eq]
  · have eq (t : X) : U (t + 0) = V 0 := congrFun e (t,0)
    rw [← AddCommMonoid.add_zero x,eq] at hx
    rwa [← AddCommMonoid.add_zero y,eq]

/-- Sanity check only. Discrete sections and opens on any carrier. -/
def disc (k Y : Type) : Space k Y where
  opened _ := True
  reg _ _ := True
  glue := by intros; trivial

theorem reg (k : Type) {Y Z : Type} (f : Y → Z) : Regular (disc k Y) (disc k Z) f :=
  ⟨by intros; trivial, by intros; trivial⟩

def square (k X : Type) [IntModule X] : Square (disc k X) where
  space := disc k (X × X)
  first := reg k _
  second := reg k _
  pair := by intros; exact reg k _
  pairSquare := by intros; exact reg k _
  sum := reg k _
  scale _ := reg k _

theorem strict (k : Type) {x y : X} (hne : x ≠ y) :
    Nonempty (Square (disc k X)) ∧
    (∀ S : Square (disc k X), ¬ Universal (disc k X) S.space) := by
  refine ⟨⟨square k X⟩,fun S all => hne ?_⟩
  exact collapse (disc k X) all S.sum (U := fun t => x = t) trivial x rfl y

#print axioms collapse
#print axioms reg
#print axioms square
#print axioms strict
end ThetaSections.PairTest
