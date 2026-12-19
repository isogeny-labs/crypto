import ClearOpens
import OpenValues
import RecoverPlane
import Mathlib.AlgebraicGeometry.ZariskisMainTheorem

/-! A criterion for a proper morphism to be a closed immersion above a target open. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))
variable {A : Type} [CommRing A] [Algebra K A]

theorem same_value {p q : Point k} {U : X.Opens} {a : place k p ∈ U} {b : place k q ∈ U}
    (e : p.val = q.val) (s : Γ(X, U)) : openValue k p a s = openValue k q b s := by
  have := Subtype.ext e
  subst q
  rfl

theorem window_range [IsAlgClosed K] [LocallyOfFiniteType k]
    (V : X.Opens) (i : Z ⟶ X) [IsOpenImmersion i]
    (h : ∀ p : Point k, place k p ∈ V → place k p ∈ Set.range i) :
    Set.range V.ι ⊆ Set.range i := by
  have t : V.ι ⁻¹ᵁ i.opensRange = ⊤ :=
    cover_points (V.ι ≫ k) _ fun p => h (includePoint k V.ι p) (place_inside k V p)
  rintro _ ⟨x,rfl⟩
  exact (show x ∈ V.ι ⁻¹ᵁ i.opensRange by rw [t]; exact True.intro)

theorem closed_window [IsAlgClosed K] [LocallyOfFiniteType k] [AlgebraicGeometry.IsReduced X]
    (f : X ⟶ Y) [IsProper f] (d : f ≫ l = k) (U : Y.Opens)
    (i : Spec (CommRingCat.of A) ⟶ X) [IsOpenImmersion i] (a : i ≫ k = toField K A)
    {x y : A} (gen : PlaneGenerators K x y) (s t : Γ(Y, U))
    (h : ∀ (p : Point k) (m : place l (post k l f d p) ∈ U),
      ∃ q : Point (toField K A), q.val ≫ i = p.val ∧
        openValue l (post k l f d p) m s = asHom q x ∧
        openValue l (post k l f d p) m t = asHom q y) : IsClosedImmersion (f ∣_ U) := by
  let V := f ⁻¹ᵁ U
  have e := window_range k V i (by
    intro p m
    obtain ⟨q,r,_⟩ := h p m
    exact ⟨place _ q,congrArg (fun b : Spec (CommRingCat.of K) ⟶ X =>
      b (IsLocalRing.closedPoint K)) r⟩)
  let g := IsOpenImmersion.lift i V.ι e
  have b : g ≫ i = V.ι := IsOpenImmersion.lift_fac i V.ι e
  have : Mono g := mono_of_mono_fac b
  have u : g ≫ toField K A = V.ι ≫ k := by rw [← a,← Category.assoc,b]
  have v : (f ∣_ U) ≫ (U.ι ≫ l) = V.ι ≫ k := by
    rw [← Category.assoc,morphismRestrict_ι,Category.assoc,d]
  have top : ⊤ ≤ U.ι ⁻¹ᵁ U := U.ι_preimage_self.ge
  refine (IsClosedImmersion.iff_isProper_and_mono _).mpr ⟨inferInstance,
    mono_from_plane _ _ _ v g u gen (U.ι.appLE U ⊤ top s) (U.ι.appLE U ⊤ top t) ?_⟩
  intro p
  let P := includePoint k V.ι p
  have m : place l (post k l f d P) ∈ U := place_inside k V p
  obtain ⟨q,r,j,o'⟩ := h P m
  have w : post _ _ g u p = q := by
    apply Subtype.ext
    apply (cancel_mono i).mp
    change (p.val ≫ g) ≫ i = _
    rw [r,Category.assoc,b]
    rfl
  have z (s : Γ(Y, U)) :
      value _ (post _ _ (f ∣_ U) v p) (U.ι.appLE U ⊤ top s) =
        openValue l (post k l f d P) m s := by
    rw [openValue_app_top _ l U.ι rfl top]
    apply same_value
    change (p.val ≫ (f ∣_ U)) ≫ U.ι = (p.val ≫ V.ι) ≫ f
    rw [Category.assoc,morphismRestrict_ι,Category.assoc]
  rw [w,z,z]
  exact ⟨j,o'⟩

end ThetaSquare.Geometric
#print axioms ThetaSquare.Geometric.closed_window
