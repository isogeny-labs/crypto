import RegularInverse

/-! Upper semicontinuity and local continuation where the rank is constant. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
variable {E : Type} [AddCommGroup E] [Module K E]
namespace Varying
variable (W : FieldPoint S → Submodule K E) (p : FieldPoint S)
variable [Module.Finite K E]

theorem variation (h : CutOut W p) :
    ∃ G : FieldPoint S → Module.End K E, G p = LinearMap.id ∧
      (∀ v, RegularVector (fun q => G q v) p) ∧
      ∀ᶠ q in 𝓝 p, Module.finrank K (W q) ≤ Module.finrank K (W p) ∧
        (Module.finrank K (W q) = Module.finrank K (W p) →
          ∀ v ∈ W p, G q v ∈ W q) := by
  obtain ⟨F,e,r,u⟩ := projection_family W p h
  obtain ⟨G,g,t,d⟩ := regular_inverse p F e r
  refine ⟨G,g,t,?_⟩
  filter_upwards [u,d] with q hq a
  have l : (W q).map (F q) ≤ W p := Submodule.map_le_iff_le_comap.mpr (fun {v} => hq v)
  have b := (Submodule.equivMapOfInjective (F q) a.injective (W q)).finrank_eq
  refine ⟨b.le.trans (Submodule.finrank_mono l),fun m v i => ?_⟩
  have z := Submodule.eq_of_le_of_finrank_le l (m.symm.trans b).le
  obtain ⟨x,k,rfl⟩ := Submodule.mem_map.mp (z.symm ▸ i : v ∈ (W q).map (F q))
  rwa [a x]

theorem upper (h : CutOut W p) :
    ∀ᶠ q in 𝓝 p, Module.finrank K (W q) ≤ Module.finrank K (W p) := by
  obtain ⟨_,_,_,t⟩ := variation W p h
  exact t.mono fun _ r => r.1

theorem extend (h : CutOut W p)
    (d : ∀ᶠ q in 𝓝 p, Module.finrank K (W q) = Module.finrank K (W p))
    (v : E) (i : v ∈ W p) :
    ∃ u : FieldPoint S → E, u p = v ∧ RegularVector u p ∧ ∀ᶠ q in 𝓝 p, u q ∈ W q := by
  obtain ⟨G,g,r,t⟩ := variation W p h
  exact ⟨_,LinearMap.congr_fun g v,r v,(t.and d).mono fun _ j => j.1.2 j.2 _ i⟩

end Varying
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Varying.variation
