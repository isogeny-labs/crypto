import CurveConstants
import DescentMap

/-! Rigidity on the product with the proper curve. The point rule need
only be regular on the indicated fibers of the scheme product. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open KPoints
attribute [local instance] fieldTopology
attribute [local instance] jo_proper jo_integral
attribute [local instance] co_smooth co_proper co_integral co_geo smooth_product
  integral_product proper_prod
attribute [local instance] proper_snd finite_prod
variable {T A : OverK K} [LocallyOfFiniteType T.hom] [LocallyOfFiniteType A.hom]
    [IsSeparated A.hom]

theorem constant_near (F : FieldPoint (CObj c ⊗ T) → FieldPoint A)
    (t : FieldPoint T) (r : FieldPoint A)
    (h : ∀ p : FieldPoint (CObj c), MapAt F (lift p t))
    (e : ∀ p : FieldPoint (CObj c), F (lift p t) = r) :
    ∀ᶠ y in 𝓝 t, ∀ p q : FieldPoint (CObj c), F (lift p y) = F (lift q y) := by
  obtain ⟨V,v,i⟩ := affine_neighborhood r
  have u : ∀ᶠ y in 𝓝 t, ∀ z : FieldPoint (CObj c ⊗ T), z ≫ snd _ _ = y →
      MapAt F z ∧ KPoints.atPoint (F z) ∈ V := by
    apply tube (snd (CObj c) T)
    intro z b
    have j := pair_id z
    rw [b] at j
    have a : MapAt F z := j ▸ h _
    have w : KPoints.atPoint (F z) ∈ V := by rw [← j,e]; exact i
    exact a.near.and (a.tendsto.eventually (mem_near w))
  filter_upwards [u] with y b
  have k (p : FieldPoint (CObj c)) : MapAt (fun x => F (lift x y)) p :=
    (b (lift p y) (lift_snd _ _)).1.comp (F := fun x => lift x y) ((map_id p).pair (map_const _ _))
  obtain ⟨f,a⟩ := KPoints.realize k
  intro p q
  rw [← a p,← a q]
  apply affine_constant c f v
  intro x
  rw [a]
  exact (b (lift x y) (lift_snd _ _)).2

theorem curve_rigidity [GrpObj A] [IrreducibleSpace T.left]
    (F : FieldPoint (CObj c ⊗ T) → FieldPoint A)
    (t : FieldPoint T) (r : FieldPoint A)
    (h : ∀ p : FieldPoint (CObj c), MapAt F (lift p t))
    (e : ∀ p : FieldPoint (CObj c), F (lift p t) = r)
    {y : FieldPoint T} (p q : FieldPoint (CObj c))
    (i : MapAt F (lift p y)) (j : MapAt F (lift q y)) :
    F (lift p y) = F (lift q y) := by
  have a : MapAt (fun z => F (lift p z)) y := i.comp ((map_const _ _).pair (map_id _))
  have b : MapAt (fun z => F (lift q z)) y := j.comp ((map_const _ _).pair (map_id _))
  exact a.identical b (((constant_near c F t r h e).filter_mono (KPoints.gen_le t)).mono
    fun _ k => k p q)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.curve_rigidity
