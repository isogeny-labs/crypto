import Evaluation

/-! Values of sections on arbitrary opens and compatibility with pullback. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))
open Opposite
variable {U V : X.Opens}

def openValue (p : Point k) (h : place k p ∈ U) : Γ(X, U) →+* K :=
  (p.val.appLE U ⊤ (by
    intro x _
    rw [Subsingleton.elim x (IsLocalRing.closedPoint K)]
    exact h) ≫ (Scheme.ΓSpecIso (CommRingCat.of K)).hom).hom

theorem openValue_top (p : Point k) (h : place k p ∈ (⊤ : X.Opens)) :
    openValue k p h = value k p := by
  unfold openValue value
  rw [show p.val.appLE ⊤ ⊤ _ = p.val.appTop from p.val.appLE_eq_app]

theorem openValue_ne (p : Point k) (h : place k p ∈ U) (s : Γ(X, U)) :
    place k p ∈ X.basicOpen s ↔ openValue k p h s ≠ 0 := by
  change IsLocalRing.closedPoint K ∈ p.val ⁻¹ᵁ X.basicOpen s ↔ _
  have e : ⊤ ≤ p.val ⁻¹ᵁ U := by
    intro x _
    rw [Subsingleton.elim x (IsLocalRing.closedPoint K)]
    exact h
  rw [← top_inf_eq (p.val ⁻¹ᵁ X.basicOpen s),← Scheme.basicOpen_appLE p.val ⊤ U e,
    basicOpen_eq_of_affine']
  change openValue k p h s ∉ IsLocalRing.maximalIdeal K ↔ _
  rw [IsLocalRing.maximalIdeal_eq_bot,Ideal.mem_bot]

theorem openValue_restrict (p : Point k) (h : place k p ∈ V) (i : V ≤ U) (s : Γ(X, U)) :
    openValue k p h (X.presheaf.map (homOfLE i).op s) = openValue k p (i h) s := by
  unfold openValue
  exact ConcreteCategory.congr_hom (p.val.map_appLE_assoc _ _ _) s

theorem openValue_app (m : X ⟶ Y) (e : m ≫ l = k) {W : Y.Opens} (i : V ≤ m ⁻¹ᵁ W)
    (p : Point k) (h : place k p ∈ V) (s : Γ(Y, W)) :
    openValue k p h (m.appLE W V i s) = openValue l (post k l m e p)
      (show place l (post k l m e p) ∈ W from i h) s := by
  unfold openValue
  exact ConcreteCategory.congr_hom (p.val.appLE_comp_appLE_assoc m W V ⊤ i _ _) s

theorem openValue_app_top (m : X ⟶ Y) (e : m ≫ l = k) {W : Y.Opens} (i : ⊤ ≤ m ⁻¹ᵁ W)
    (p : Point k) (s : Γ(Y, W)) :
    value k p (m.appLE W ⊤ i s) = openValue l (post k l m e p)
      (show place l (post k l m e p) ∈ W from i (show place k p ∈ ⊤ from True.intro)) s := by
  rw [← openValue_top k p True.intro]
  exact openValue_app _ _ _ _ i _ _ _

end ThetaSquare.Geometric
