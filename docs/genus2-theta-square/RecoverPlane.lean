import ProjectiveGluing
import SpecValues

/-! Two recovered coordinates and the scalars suffice for monicity, even on nonreduced tests. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))
open ThetaSquare.Projective
variable {A : Type} [CommRing A] [Algebra K A]

def PlaneGenerators (K : Type) [Field K] {A : Type} [CommRing A] [Algebra K A]
    (x y : A) : Prop :=
  ∀ (B : Type) [CommRing B] (u v : A →+* B),
    (∀ a, u (algebraMap K A a) = v (algebraMap K A a)) →
    u x = v x → u y = v y → u = v

theorem pull_post (f : X ⟶ Spec (CommRingCat.of A)) (e : f ≫ toField K A = k)
    (p : Point k) (a : A) :
    value k p (pull f a) = asHom (post k _ f e p) a :=
  (value_post k _ f e p _).trans (spec_value _ _)

theorem equal_pull {a b : Z ⟶ X} (f : X ⟶ Y) (h : a ≫ f = b ≫ f)
    (g : X ⟶ Spec (CommRingCat.of A)) (z : A) (s : Γ(Y, ⊤))
    (e : pull g z = f.appTop s) : pull (a ≫ g) z = pull (b ≫ g) z := by
  have t : a.appTop (pull g z) = b.appTop (pull g z) := by
    rw [e]
    have u := congrArg Scheme.Hom.appTop h
    rw [Scheme.Hom.comp_appTop,Scheme.Hom.comp_appTop] at u
    exact ConcreteCategory.congr_hom u s
  unfold pull
  rw [Scheme.Hom.comp_appTop,Scheme.Hom.comp_appTop]
  exact t

theorem mono_from_plane [LocallyOfFiniteType k] [IsAlgClosed K] [AlgebraicGeometry.IsReduced X]
    (f : X ⟶ Y) (d : f ≫ l = k)
    (g : X ⟶ Spec (CommRingCat.of A)) [Mono g] (e : g ≫ toField K A = k)
    {x y : A} (gen : PlaneGenerators K x y) (s t : Γ(Y, ⊤))
    (h : ∀ p, value l (post k l f d p) s = asHom (post k _ g e p) x ∧
      value l (post k l f d p) t = asHom (post k _ g e p) y) :
    Mono f := by
  constructor
  intro Z a b w
  apply (cancel_mono g).mp
  have u : pull (a ≫ g) = pull (b ≫ g) := by
    apply gen
    · intro r
      apply equal_pull f w g _ (scalar l r)
      apply value_ext k
      intro p
      rw [pull_post k g e,value_post k l f d,value_scalar]
      exact (asHom _).commutes r
    · apply equal_pull f w g _ s
      exact value_ext k fun p =>
        (pull_post k g e p x).trans ((h p).1.symm.trans (value_post k l f d p s).symm)
    · apply equal_pull f w g _ t
      exact value_ext k fun p =>
        (pull_post k g e p y).trans ((h p).2.symm.trans (value_post k l f d p t).symm)
  exact (pull_correct _).symm.trans ((congrArg
    (fun m => Z.toSpecΓ ≫ Spec.map (CommRingCat.ofHom m)) u).trans (pull_correct _))

end ThetaSquare.Geometric
#print axioms ThetaSquare.Geometric.mono_from_plane
