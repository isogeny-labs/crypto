import DescentValues

/-! A symmetric regular function on the preimage of an open descends
to the open, including the value on the entire fiber above zero. -/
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

theorem symmetric_scalar (a : FieldPoint (pairSpace c) → K)
    (h : ∀ q, a (q ≫ pairSwap c) = a q) {U : Set (Pic c)} (o : IsOpen U)
    (m : U.Nonempty) (u : ∀ q, project c (pairCover c) q ∈ U → ScalarAt a q) :
    (∀ p : FieldPoint (JObj c), jClass c p ∈ U →
      ScalarAt (fun y => a (selectPair c (jClass c y))) p) ∧
      ∀ q, project c (pairCover c) q ∈ U →
        a (selectPair c (project c (pairCover c) q)) = a q := by
  let f := project c (pairCover c)
  have b : ∀ᶠ q in gen (pairSpace c), a (selectPair c (f q)) = a q :=
    (pair_nonzero c).mono (selected_value c a h)
  obtain ⟨z,j⟩ := m
  have d : ∀ᶠ q in gen (pairSpace c), f q ∈ U :=
    (project_general c _ (pair_surjective c)).eventually
      ((o.eventually_mem j).filter_mono (gen_le c z))
  obtain ⟨p,k⟩ := KPoints.gen_iff.mp (b.and d)
  obtain ⟨r,e⟩ := pair_generic_descent c (fun y => a (selectPair c y))
    ⟨p,(u p k.self_of_nhds.2).congr (k.mono fun _ t => t.1.symm)⟩
  have w : ∀ᶠ q in gen (pairSpace c), a q = jval c (f q) r :=
    (b.and e).mono fun _ i => i.1.symm.trans i.2
  obtain ⟨g,t⟩ := descend_regular c _ (pair_surjective c) o w u
  have l (x : Pic c) (n : x ∈ U) : a (selectPair c x) = jval c x r := by
    have v := t (selectPair c x) (by rwa [select_project])
    rwa [select_project] at v
  constructor
  · intro x i
    apply (((g _ i).rep c).scalar c rfl).congr
    exact ((class_continuous c).continuousAt.eventually (o.eventually_mem i)).mono
      fun _ y => (l _ y).symm
  exact fun q i => (l _ i).trans (t q i).symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.symmetric_scalar
