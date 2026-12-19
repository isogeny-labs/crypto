import ScalarDescent
import RealizeSections

/-! Descend maps through the projective surface. A scalar descent at
the generic point suffices. The regularity conclusion is on every
open where the prescribed point map pulls back to a morphism. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S} {F : FieldPoint S → FieldPoint T} {G : FieldPoint S → FieldPoint A}

theorem affine_neighborhood (p : FieldPoint S) :
    ∃ V : S.left.Opens, IsAffineOpen V ∧ atPoint p ∈ V := by
  obtain ⟨_,⟨V,v,rfl⟩,m,_⟩ :=
    S.left.isBasis_affineOpens.exists_subset_of_mem_open (Set.mem_univ (atPoint p)) isOpen_univ
  exact ⟨V,v,m⟩

theorem value_rule {V : T.left.Opens} (s : Γ(T.left, V)) (f : S ⟶ T)
    {a : FieldPoint S → K} (e : ∀ᶠ x in 𝓝 p,
      ∃ i : atPoint (x ≫ f) ∈ V, openValue T.hom (toPoint T (x ≫ f)) i s = a x) :
    ScalarAt a p := by
  obtain ⟨W,m,h⟩ := near_iff.mp e
  let U := W ⊓ f.left ⁻¹ᵁ V
  refine ⟨U,⟨m,(h p m).choose⟩,f.left.appLE V _ inf_le_right s,fun x i => ?_⟩
  exact (openValue_app S.hom T.hom f.left (Over.w f) (show U ≤ f.left ⁻¹ᵁ V from inf_le_right)
    (toPoint S x) i s).trans (h _ i.1).choose_spec

end ThetaSquare.Quintic.KPoints

namespace ThetaSquare.Quintic
open KPoints
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology fieldTopology jo_proper jo_integral
variable {S T : OverK K} [LocallyOfFiniteType S.hom] [IrreducibleSpace S.left]
    (π : S ⟶ JObj c)

def GenericDescent : Prop :=
  ∀ a : Pic c → K, (∃ p, ScalarAt (a ∘ project c π) p) →
    ∃ r, ∀ᶠ x in gen S, a (project c π x) = jval c (project c π x) r

theorem section_down (sur : Function.Surjective (project c π)) (d : GenericDescent c π)
    (f : S ⟶ T) (F : Pic c → FieldPoint T)
    {U : (JObj c).left.Opens} {V : T.left.Opens} (z : Pic c) (m : classicalPoint c z ∈ U)
    (i : ∀ y, classicalPoint c y ∈ U → KPoints.atPoint (F y) ∈ V)
    (e : ∀ p : FieldPoint S, classicalPoint c (project c π p) ∈ U → p ≫ f = F (project c π p))
    (s : Γ(T.left, V)) : ∃ t : Γ((JObj c).left, U), ∀ y (h : classicalPoint c y ∈ U),
      jEval c y h t = openValue T.hom (toPoint T (F y)) (i y h) s := by
  classical
  let W := {y | classicalPoint c y ∈ U}
  have o : IsOpen W := U.isOpen.preimage (show Continuous (classicalPoint c) from
    ZPoint.point_continuous)
  let a : Pic c → K := fun y => if h : y ∈ W then
    openValue T.hom (toPoint T (F y)) (i y h) s else 0
  have b (p : FieldPoint S) (u : project c π p ∈ W) : ScalarAt (a ∘ project c π) p := by
    apply value_rule s f
    filter_upwards [((project_continuous c π).continuousAt.eventually
      (o.eventually_mem u))] with x j
    rw [e x j,Function.comp_apply]
    exact ⟨i _ j,by unfold a; rw [dite_eq_left j]⟩
  obtain ⟨p,l⟩ := sur z
  obtain ⟨r,h⟩ := d a ⟨p,b p (by rw [l]; exact m)⟩
  obtain ⟨g,t⟩ := descend_regular c π (a := a ∘ project c π) sur o h b
  refine ⟨surfaceFunction c r g,fun y k => ?_⟩
  have j : a y = jval c y r := by
    obtain ⟨q,rfl⟩ := sur y
    exact t q k
  exact (jEval_rep c k _ ((g _ k).rep c)).trans (j.symm.trans (by unfold a; rw [dite_eq_left (show y ∈ W from k)]))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.section_down
