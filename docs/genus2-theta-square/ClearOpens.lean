import Evaluation

/-! Clearing denominators of local functions on arbitrary scheme opens. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))
open ThetaSquare.Affine

theorem unit_on {U : X.Opens} {s : Γ(X, ⊤)} (a : U ≤ X.basicOpen s) :
    IsUnit (U.ι.appTop s) := by
  have b : IsUnit (X.presheaf.map (homOfLE (X.basicOpen_le s)).op s) :=
    X.toRingedSpace.isUnit_res_basicOpen s
  have w : U.ι ''ᵁ ⊤ ≤ X.basicOpen s := U.ι_image_top.le.trans a
  have e := b.map (X.presheaf.map (homOfLE w).op).hom
  rw [Scheme.Opens.ι_appTop]
  change IsUnit (((X.presheaf.map (homOfLE (X.basicOpen_le s)).op) ≫
    X.presheaf.map (homOfLE w).op) s) at e
  rw [← X.presheaf.map_comp] at e
  exact e

theorem restrict_value (U : X.Opens) (p : Point (U.ι ≫ k)) (s : Γ(X, ⊤)) :
    value (U.ι ≫ k) p (U.ι.appTop s) = value k (includePoint k U.ι p) s :=
  value_post _ _ U.ι rfl p s

theorem place_inside (U : X.Opens) (p : Point (U.ι ≫ k)) :
    place k (includePoint k U.ι p) ∈ U := (place (U.ι ≫ k) p).property

theorem eventually_open {p : Point k} {P : Point k → Prop}
    (h : ∀ᶠ q in around (functions k) p, P q) :
    ∃ U : X.Opens, place k p ∈ U ∧ ∀ q, place k q ∈ U → P q := by
  obtain ⟨b,⟨s,a⟩,n,e⟩ := h
  exact ⟨X.basicOpen s,(value_ne k p s).mpr (by rw [a]; exact n),
    fun q m => e q (by rw [← a]; exact (value_ne k q s).mp m)⟩

theorem loc_open {p : Point k} {f : Point k → K} (h : Loc (functions k) p f) :
    ∃ V : X.Opens, place k p ∈ V ∧ ∀ U : X.Opens, U ≤ V →
      (fun q => f (includePoint k U.ι q)) ∈ functions (U.ι ≫ k) := by
  obtain ⟨b,⟨s,a⟩,n,⟨t,e⟩⟩ := h
  refine ⟨X.basicOpen s,(value_ne k p s).mpr (by rw [a]; exact n),fun U m => ?_⟩
  have u := unit_on m
  refine ⟨↑u.unit⁻¹ * U.ι.appTop t,fun q => ?_⟩
  have w := congrArg (value (U.ι ≫ k) q) u.mul_val_inv
  rw [map_mul,restrict_value,a,map_one,mul_comm] at w
  rw [map_mul,restrict_value,e,Pi.mul_apply,← mul_assoc,w,one_mul]

end ThetaSquare.Geometric
