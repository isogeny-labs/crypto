import FamilyGlue
import Mathlib.AlgebraicGeometry.AlgClosed.Basic

/-! Testing a morphism over an algebraically closed field on field-valued points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))

abbrev Point := {p : Spec (CommRingCat.of K) ⟶ X // p ≫ k = 𝟙 _}

def place (p : Point k) : X := p.val (IsLocalRing.closedPoint K)

def post (m : X ⟶ Y) (e : m ≫ l = k) (p : Point k) : Point l :=
  ⟨p.val ≫ m,by rw [Category.assoc,e,p.property]⟩

def includePoint (i : Z ⟶ X) (p : Point (i ≫ k)) : Point k := post (i ≫ k) k i rfl p

def Realizes (F : Point k → Point l) (f : X ⟶ Y) : Prop :=
  f ≫ l = k ∧ ∀ p, p.val ≫ f = (F p).val

def Regular (F : Point k → Point l) : Prop := ∃ f, Realizes k l F f

theorem lift_point (i : Z ⟶ X) [IsOpenImmersion i] (p : Point k)
    (h : place k p ∈ Set.range i) :
    ∃ q : Point (i ≫ k), includePoint k i q = p := by
  have a : Set.range p.val ⊆ Set.range i := by
    rintro _ ⟨x,rfl⟩
    rw [Subsingleton.elim x (IsLocalRing.closedPoint K)]
    exact h
  exact ⟨⟨IsOpenImmersion.lift i p.val a,by
    rw [← Category.assoc,IsOpenImmersion.lift_fac,p.property]⟩,
    Subtype.ext (IsOpenImmersion.lift_fac i p.val a)⟩

variable [IsAlgClosed K] [LocallyOfFiniteType k]

theorem cover_points (U : X.Opens) (h : ∀ p, place k p ∈ U) : U = ⊤ := by
  have := LocallyOfFiniteType.jacobsonSpace k
  apply top_unique
  intro z _
  by_contra n
  obtain ⟨x,m,a⟩ := nonempty_inter_closedPoints
    (show (U : Set X)ᶜ.Nonempty from ⟨z,n⟩) U.isOpen.isClosed_compl.isLocallyClosed
  obtain ⟨p,e⟩ := (pointEquivClosedPoint k).surjective ⟨x,a⟩
  have t : place k p = x := congrArg Subtype.val e
  exact m (t ▸ h p)

variable [AlgebraicGeometry.IsReduced X] [LocallyOfFiniteType l] [IsSeparated l]

theorem separate {f g : X ⟶ Y} (e : f ≫ l = k) (a : g ≫ l = k)
    (h : ∀ p : Point k, p.val ≫ f = p.val ≫ g) : f = g := by
  have : LocallyOfFiniteType (f ≫ l) := e.symm ▸ (inferInstance : LocallyOfFiniteType k)
  apply ext_of_apply_eq l Set.univ isOpen_univ.isLocallyClosed dense_univ _ (e.trans a.symm)
  intro x _ hx
  obtain ⟨p,w⟩ := (pointEquivClosedPoint k).surjective ⟨x,hx⟩
  have t : place k p = x := congrArg Subtype.val w
  rw [← t]
  exact congrArg (fun m => (m : Spec (CommRingCat.of K) ⟶ Y) (IsLocalRing.closedPoint K)) (h p)

end ThetaSquare.Geometric
