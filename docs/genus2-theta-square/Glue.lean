import LocalLines
import Rigidity

/-! Gluing lines given by transition functions on the completed curve. -/
noncomputable section
open TopologicalSpace
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

abbrev eta : curve c := some (⊥ : FinitePlace c)

/-- A cover indexed by its centers. Transition functions take coordinates
from chart i to chart j. The reverse transition is part of the same data. -/
structure Atlas where
  chart : curve c → Opens (curve c)
  center : ∀ i, i ∈ chart i
  transition : ∀ i j, sectionsOn c 0 (chart i ⊓ chart j)
  identity : ∀ i p, (transition i i).val p = 1
  cocycle : ∀ i j k (p : curve c) (a : p ∈ chart i) (b : p ∈ chart j) (d : p ∈ chart k),
    (transition i j).val ⟨p,a,b⟩ * (transition j k).val ⟨p,b,d⟩ =
      (transition i k).val ⟨p,a,d⟩

namespace Atlas
variable {c} (A : Atlas c)

theorem common (i : curve c) : eta c ∈ A.chart i :=
  (A.chart i).isOpen.2 ⟨i,A.center i⟩

def g (i j : curve c) := (A.transition i j).val ⟨eta c,A.common i,A.common j⟩

theorem comp (i j k : curve c) : A.g i j * A.g j k = A.g i k :=
  A.cocycle i j k _ (A.common i) (A.common j) (A.common k)

theorem diag (i : curve c) : A.g i i = 1 := A.identity _ _

def unit (i j : curve c) : (FF c)ˣ :=
  Units.mkOfMulEqOne (A.g i j) (A.g j i) ((A.comp i j i).trans (A.diag i))

theorem regular {i j p : curve c} (a : p ∈ A.chart i) (b : p ∈ A.chart j) :
    germ c 0 p (A.g i j) := by
  unfold g
  rw [(A.transition i j).property.1 _ ⟨p,a,b⟩]
  exact (A.transition i j).property.2 ⟨p,a,b⟩

def fiber : Fibers c := fun p f =>
  ∀ i, p ∈ A.chart i → germ c 0 p (f * A.g (eta c) i)

theorem locallyFree : LocalLine c A.fiber := by
  intro i
  refine ⟨A.chart i,(A.chart i).isOpen,A.center i,(A.unit (eta c) i)⁻¹,?_⟩
  intro p hp f
  rw [Units.val_inv_eq_inv_val,div_inv_eq_mul]
  constructor
  · exact fun h => h i hp
  · intro h j hj
    have t := reg_product c h (A.regular hp hj)
    change germ c 0 p (f*A.g (eta c) i*A.g i j) at t
    rwa [mul_assoc,A.comp] at t

def line : Patch c := (recover A.locallyFree).choose

theorem spec : A.fiber = germ c A.line := (recover A.locallyFree).choose_spec

abbrev Data (U : Opens (curve c)) :=
  ∀ i, sectionsOn c 0 (U ⊓ A.chart i)

def Matching (U : Opens (curve c)) (s : A.Data U) : Prop :=
  ∀ i j (p : curve c) (h : p ∈ U) (a : p ∈ A.chart i) (b : p ∈ A.chart j),
    (s i).val ⟨p,h,a⟩ * A.g i j = (s j).val ⟨p,h,b⟩

abbrev Glued (U : Opens (curve c)) := {s : A.Data U // A.Matching U s}

def split (U : Opens (curve c)) (s : sectionsOn c A.line U) : A.Glued U := by
  refine ⟨fun i => ⟨fun p => s.val ⟨p.val,p.property.1⟩ * A.g (eta c) i,?_,?_⟩,?_⟩
  · intro p q
    exact congrArg (· * A.g (eta c) i) (s.property.1 _ _)
  · intro p
    have h : germ c A.line p.val _ := s.property.2 ⟨p.val,p.property.1⟩
    rw [← A.spec] at h
    exact h i p.property.2
  · intro i j p h a b
    change s.val ⟨p,h⟩ * A.g (eta c) i * A.g i j = s.val ⟨p,h⟩ * A.g (eta c) j
    rw [mul_assoc,A.comp]

def glue (U : Opens (curve c)) (s : A.Glued U) : sectionsOn c A.line U := by
  let val : U → FF c := fun p =>
    (s.val (eta c)).val ⟨eta c,U.isOpen.2 ⟨_,p.property⟩,A.common _⟩
  refine ⟨val,fun _ _ => rfl,?_⟩
  intro p
  change germ c A.line p.val (val p)
  rw [← A.spec]
  intro i hi
  let h : eta c ∈ U := U.isOpen.2 ⟨_,p.property⟩
  have e := s.property (eta c) i (eta c) h (A.common _) (A.common _)
  change val p * A.g (eta c) i = _ at e
  rw [e,(s.val i).property.1 _ ⟨p.val,p.property,hi⟩]
  exact (s.val i).property.2 ⟨p.val,p.property,hi⟩


def comparison (U : Opens (curve c)) : sectionsOn c A.line U ≃ A.Glued U where
  toFun := A.split U
  invFun := A.glue U
  left_inv s := by
    apply Subtype.ext
    funext p
    change s.val ⟨eta c,U.isOpen.2 ⟨_,p.property⟩⟩ * A.g (eta c) (eta c) = s.val p
    rw [A.diag,mul_one]
    exact s.property.1 _ _
  right_inv s := by
    apply Subtype.ext
    funext i
    apply Subtype.ext
    funext p
    have h : eta c ∈ U := U.isOpen.2 ⟨_,p.property.1⟩
    exact (s.property (eta c) i (eta c) h (A.common _) (A.common _)).trans
      ((s.val i).property.1 _ p)

def restrict {V U : Opens (curve c)} (e : V ≤ U) (s : A.Glued U) : A.Glued V :=
  ⟨fun i => narrow c 0 (inf_le_inf e le_rfl) (s.val i),
    fun i j p h a b => s.property i j p (e h) a b⟩

theorem natural {V U : Opens (curve c)} (e : V ≤ U) (s : sectionsOn c A.line U) :
    A.comparison V (narrow c A.line e s) = A.restrict e (A.comparison U s) := rfl

end Atlas
end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.Atlas.comparison
#print axioms ThetaSquare.Quintic.Atlas.natural
