import Evaluation
import AffinePoints

/-! Recover affine coordinates of a scheme map, with the same K-algebra structure. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))
open ThetaSquare.Affine
variable {R : Type} [CommRing R] [Algebra K R]

abbrev toField (K R : Type) [Field K] [CommRing R] [Algebra K R] :=
  Spec.map (CommRingCat.ofHom (algebraMap K R))

def asHom (p : Point (toField K R)) : R →ₐ[K] K where
  toRingHom := (Spec.preimage p.val).hom
  commutes' r := by
    have e : CommRingCat.ofHom (algebraMap K R) ≫ Spec.preimage p.val = 𝟙 _ := by
      apply Spec.map_injective
      rw [Spec.map_comp,Spec.map_preimage,Spec.map_id]
      exact p.property
    exact congrArg (fun a : CommRingCat.of K ⟶ CommRingCat.of K => a r) e

def fromHom (a : R →ₐ[K] K) : Point (toField K R) :=
  ⟨Spec.map (CommRingCat.ofHom a.toRingHom),by
    have h : CommRingCat.ofHom (algebraMap K R) ≫ CommRingCat.ofHom a.toRingHom = 𝟙 _ :=
      CommRingCat.hom_ext (RingHom.ext fun r => a.commutes r)
    unfold toField
    rw [← Spec.map_comp,h,Spec.map_id]⟩

theorem from_as (p : Point (toField K R)) : fromHom (asHom p) = p :=
  Subtype.ext (Spec.map_preimage p.val)

theorem spec_value (p : Point (toField K R)) (r : R) :
    value _ p ((Scheme.ΓSpecIso (CommRingCat.of R)).inv r) = asHom p r := by
  have e : (Scheme.ΓSpecIso (CommRingCat.of R)).inv ≫ p.val.appTop ≫
      (Scheme.ΓSpecIso (CommRingCat.of K)).hom = Spec.preimage p.val := by
    have t := Scheme.ΓSpecIso_inv_naturality_assoc (Spec.preimage p.val)
      (Scheme.ΓSpecIso (CommRingCat.of K)).hom
    rw [Spec.map_preimage,Iso.inv_hom_id,Category.comp_id] at t
    exact t.symm
  exact congrArg (fun a : CommRingCat.of R ⟶ CommRingCat.of K => a r) e

theorem coordinate (m : X ⟶ Spec (CommRingCat.of R)) (e : m ≫ toField K R = k) (r : R) :
    (fun p => asHom (post k _ m e p) r) ∈ functions k :=
  ⟨m.appTop ((Scheme.ΓSpecIso (CommRingCat.of R)).inv r),
    fun p => (value_post k _ m e p _).trans (spec_value _ r)⟩

variable {T : Type} (A : Coord K T)

def evaluated (t : T) : Point (toField K A) := fromHom (atPoint A t)

theorem coords (h : EnoughPoints A) (m : X ⟶ Spec (CommRingCat.of A))
    (e : m ≫ toField K A = k) :
    ∃ F : Point k → T, (∀ p, post k _ m e p = evaluated A (F p)) ∧
      ∀ a : A, (fun p => a.val (F p)) ∈ functions k := by
  choose F t using fun p => h (asHom (post k _ m e p))
  refine ⟨F,fun p => ?_,fun a => ?_⟩
  · unfold evaluated
    rw [t,from_as]
  have w : (fun p => a.val (F p)) = (fun p => asHom (post k _ m e p) a) :=
    funext fun p => congrArg (fun f => (f : A →ₐ[K] K) a) (t p)
  rw [w]
  exact coordinate k m e a

end ThetaSquare.Geometric
