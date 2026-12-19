import GeneralPairs
import SurfaceDescent

/-! Unordered pairs give all rational scalar functions needed for the
mapping property. First descend at a distinct pair. Then remove the
possible poles using the full proper cover. -/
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

theorem rational_at_pair (a : Pic c → K) {s : presentation c}
    (n : disc c s.base ≠ 0)
    (u : ScalarAt (a ∘ project c (pairCover c)) (asPair c s)) :
    JLoc c (chart c 0 s.base) a := by
  obtain ⟨m,h⟩ := ordered_map c
  have e (t : presentation c) : evalPoint (presentationRing c) t ≫ m = asPair c t := h t
  rw [← e] at u
  have v := fraction_at (presentationRing c) (u.comp m)
  have i : Loc (presentationRing c) s (fun t => a (datumClass c t.base)) := by
    apply v.change
    exact Eventually.of_forall fun t => by rw [Function.comp_apply,e,Function.comp_apply,
      ordered_project]
  have g : RegDatum c (datumRing c) s.base id :=
    (datum_regular c).mp (regular_id _ _)
  have t := (ordered_split c g n).descend (y := s) (f := fun d => a (datumClass c d)) i
  apply local_chart
  simpa only [chart,sub_zero] using t

theorem pair_generic_descent : GenericDescent c (pairCover c) := by
  rintro a ⟨p,h⟩
  obtain ⟨q,w,s,rfl,n⟩ := (((h.near).filter_mono (KPoints.gen_le p)).and
    (general_presentations c)).exists
  have r := rational_at_pair c a n w
  refine ⟨r.rat c,?_⟩
  have a₀ : ∀ᶠ z in generalJ c, a z = jval c z (r.rat c) :=
    (((r.rep c).near c).filter_mono (gen_le c _)).mono fun _ e => (e.value c).symm
  exact (project_general c (pairCover c) (pair_surjective c)).eventually a₀

theorem pair_descend {T : OverK K} (f : pairSpace c ⟶ T) (F : Pic c → FieldPoint T)
    (e : ∀ p q, abel c p + abel c q ≠ 0 →
      pairPoint c p q ≫ f = F (abel c p + abel c q))
    (z : Pic c) (n : z ≠ 0) : MapAt (F ∘ jClass c) (namedPoint c z) := by
  have := pair_proper c
  have := closed_points c
  apply map_down c (pairCover c) (pair_surjective c) (pair_generic_descent c) f F z
  filter_upwards [(isClosed_singleton (x := (0 : Pic c))).isOpen_compl.eventually_mem n]
    with y a p j
  obtain ⟨r,s,rfl⟩ := pair_cases c p
  rw [pair_project_named] at j
  subst y
  exact e _ _ a

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.pair_generic_descent
#print axioms ThetaSquare.Quintic.pair_descend
