import Reparameterize

/-! The graph of a curve-class map is closed in the topology on the
scheme product. Apply the zero-locus theorem to the difference with
the explicit family after removing the constant degree. -/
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
open KPoints.PLine
attribute [local instance] jo_geo jo_smooth
variable {T : OverK K}
variable [Smooth T.hom] [IsProper T.hom] [GeometricallyIntegral T.hom]
variable (a : Classes (CObj c ⊗ T))

omit [CharZero K] [IsProper T.hom] in
theorem geo_prod (S T : OverK K) [Smooth S.hom] [Smooth T.hom]
    [GeometricallyIntegral S.hom] [GeometricallyIntegral T.hom] :
    GeometricallyIntegral (S ⊗ T).hom := by
  have := base_integral S
  exact integral_geometric _

attribute [local instance] geo_prod

def classGraph := {q : FieldPoint (T ⊗ JObj c) |
  classMap c a (q ≫ fst _ _) = q ≫ snd _ _}

theorem graph_closed : IsClosed (classGraph c a) := by
  have := base_integral T
  have := KPoints.irreducible T
  let t := Classical.choice (inferInstance : Nonempty (FieldPoint T))
  let d := (fiberIndex c t a).2
  obtain ⟨b,h⟩ := index_full (T := T ⊗ JObj c) c (0,d)
  let u := along (reparam (CObj c) (fst T (JObj c))) a
  let v := along (reparam (CObj c) (snd T (JObj c))) (poincareClass c)
  have e : classGraph c a = {q | fiberIndex c q (u-v-b) = 0} := by
    ext q
    change classMap c a (q ≫ fst _ _) = q ≫ snd _ _ ↔ fiberIndex c q (u-v-b) = 0
    let F := fiberIndex c q
    have fu : F u = fiberIndex c (q ≫ fst _ _) a := fiber_reparam c _ _ _
    have fv : F v = (jClass c (q ≫ snd _ _),0) :=
      (fiber_reparam c (snd T (JObj c)) q (poincareClass c)).trans (poincare_index c _)
    have eq : F (u-v-b) = fiberIndex c (q ≫ fst _ _) a -
        (jClass c (q ≫ snd _ _),0) - (0,d) :=
      (map_sub F (u-v) b).trans (congrArg₂ (· - ·)
        ((map_sub F u v).trans (congrArg₂ (· - ·) fu fv)) (h q))
    rw [eq,sub_eq_zero,Prod.ext_iff,Prod.fst_sub,Prod.snd_sub,sub_zero,sub_eq_zero]
    have j : (fiberIndex c (q ≫ fst _ _) a).2 = d := degree_same c a _ t
    rw [and_iff_left j,← read_classMap]
    exact (jClass_injective c).eq_iff.symm
  rw [e]
  exact zero_locus c _

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.graph_closed
