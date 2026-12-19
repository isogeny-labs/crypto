import SurfaceScheme
import Mathlib.AlgebraicGeometry.Properties

/-! Integrality and quasi-compactness. Three translated charts suffice. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem theta_inter_finite {a : Pic c} (n : a ≠ 0) :
    (thetaSet c ∩ thetaAt c a).Finite := by
  apply (((bad_finite c n).image (addr c)).insert 0).subset
  rintro z ⟨⟨p,rfl⟩,m⟩
  cases p with
  | none => exact Or.inl rfl
  | some p =>
    refine Or.inr ⟨p,?_,rfl⟩
    exact fun u => u (by rw [add_comm]; exact m)

theorem three_charts :
    ∃ a b, ∀ z, Outside c (z+0) ∨ Outside c (z+a) ∨ Outside c (z+b) := by
  obtain ⟨p,_⟩ := affine_at c 0
  obtain ⟨b,h⟩ := move_finite c (theta_inter_finite c (finite_ne c p))
  refine ⟨addr c p,b,fun z => ?_⟩
  rw [add_zero]
  by_cases u : z ∈ thetaSet c
  · by_cases v : z ∈ thetaAt c (addr c p)
    · exact Or.inr (Or.inr (h z ⟨u,v⟩))
    exact Or.inr (Or.inl v)
  exact Or.inl u

theorem compact_surface : CompactSpace (Surface c) := by
  obtain ⟨a,b,w⟩ := three_charts c
  have v : ∀ x, IsCompact (Set.range (surfaceChart c x)) :=
    fun x => isCompact_range (surface_embedding c x).continuous
  have e : Set.range (surfaceChart c 0) ∪
      (Set.range (surfaceChart c a) ∪ Set.range (surfaceChart c b)) = Set.univ := by
    rw [surface_range,surface_range,surface_range]
    apply Set.eq_univ_of_forall
    intro s
    obtain ⟨z,m⟩ := s.irr.nonempty
    rcases w z with h|h|h
    · exact Or.inl ⟨z,m,h⟩
    · exact Or.inr (Or.inl ⟨z,m,h⟩)
    · exact Or.inr (Or.inr ⟨z,m,h⟩)
  exact ⟨e ▸ (v 0).union ((v a).union (v b))⟩

def sectionEval (U : Opens (Surface c)) (p : U) :
    Functions.ringOn (surfaceRing c) U →+* Mer c where
  toFun f := f.val p
  map_zero' := rfl
  map_add' _ _ := rfl
  map_one' := rfl
  map_mul' _ _ := rfl

theorem sectionEval_injective (U : Opens (Surface c)) (p : U) :
    Function.Injective (sectionEval c U p) := by
  intro f g e
  apply Subtype.ext
  funext q
  exact (f.property.1 q p).trans (e.trans (g.property.1 p q))

theorem integral_surface : AlgebraicGeometry.IsIntegral (jacScheme c) := by
  refine ⟨⟨(genericJ c).pt⟩,fun U h => ?_⟩
  exact (sectionEval_injective c U h.some).isDomain (sectionEval c U h.some)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.integral_surface
#print axioms ThetaSquare.Quintic.compact_surface
