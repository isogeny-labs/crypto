import OrderedFamilies
import UpperDimension

/-! Over the nonzero classes an unordered pair is unique. Over a dense
open the two abscissas are distinct and the ordered pair splits. -/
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

omit [IsAlgClosed K] in
theorem unique_order {p q r s : Points c} (h : abel c p + abel c q ≠ 0)
    (e : abel c r + abel c s = abel c p + abel c q) :
    (r = p ∧ s = q) ∨ (r = q ∧ s = p) := by
  rcases uniquePair c p q r s h e with w|w
  · subst r
    exact Or.inl ⟨rfl,abel_injective c (add_left_cancel e)⟩
  · subst r
    rw [add_comm (abel c p)] at e
    exact Or.inr ⟨rfl,abel_injective c (add_left_cancel e)⟩

theorem distinct_general :
    ∀ᶠ z in generalJ c, ∃ d, datumClass c d = z ∧ disc c d ≠ 0 := by
  obtain ⟨_,d,_,e⟩ := distinct_chart c 0
  apply (generalJ_iff c).mpr
  refine ⟨chart c 0 d,?_⟩
  rw [chart_near]
  have k := (datum_regular c).mp (regular_id (datumRing c) d)
  exact (open_disc c k e).mono fun u t => ⟨u,by rw [chart,sub_zero],t⟩

def asPair (s : presentation c) := pairPoint c (some s.p) (some s.q)

theorem ordered_project (s : presentation c) :
    project c (pairCover c) (asPair c s) = datumClass c s.base :=
  (pair_project_named c _ _).trans (s.showPair.value c).symm

theorem general_presentations :
    ∀ᶠ p in gen (pairSpace c), ∃ s : presentation c, asPair c s = p ∧ disc c s.base ≠ 0 := by
  apply ((project_general c (pairCover c) (pair_surjective c)).eventually
    (distinct_general c)).mono
  intro x
  obtain ⟨r,s,rfl⟩ := pair_cases c x
  rintro ⟨d,e,m⟩
  obtain ⟨p,q,a⟩ := find_pair c d
  rw [pair_project_named,a.value c] at e
  have h : pairSum c p q ≠ 0 := by
    rw [← a.value c]
    exact Outside.ne_zero c (outside_datum c d)
  rcases unique_order c (p := some p) (q := some q) h e.symm with
    ⟨rfl,rfl⟩|⟨rfl,rfl⟩
  · exact ⟨⟨d,p,q,a⟩,rfl,m⟩
  · exact ⟨⟨d,q,p,a.swap c⟩,rfl,m⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.general_presentations
