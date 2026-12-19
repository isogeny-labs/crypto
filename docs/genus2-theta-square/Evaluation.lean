import FieldPoints
import LocalQuotient

/-! The coordinate algebra obtained by evaluating global sections at K-points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))

def value (p : Point k) : Γ(X, ⊤) →+* K :=
  (p.val.appTop ≫ (Scheme.ΓSpecIso (CommRingCat.of K)).hom).hom

def scalar : K →+* Γ(X, ⊤) :=
  ((Scheme.ΓSpecIso (CommRingCat.of K)).inv ≫ k.appTop).hom

theorem value_scalar (p : Point k) (r : K) : value k p (scalar k r) = r := by
  have e : ((Scheme.ΓSpecIso (CommRingCat.of K)).inv ≫ k.appTop) ≫
      p.val.appTop ≫ (Scheme.ΓSpecIso (CommRingCat.of K)).hom = 𝟙 _ := by
    rw [Category.assoc,← Category.assoc k.appTop,← Scheme.Hom.comp_appTop,
      p.property,Scheme.Hom.id_appTop,Category.id_comp,Iso.inv_hom_id]
  exact congrArg (fun a : CommRingCat.of K ⟶ CommRingCat.of K => a r) e

theorem value_post (m : X ⟶ Y) (e : m ≫ l = k) (p : Point k) (s : Γ(Y, ⊤)) :
    value k p (m.appTop s) = value l (post k l m e p) s := by
  unfold value post
  dsimp only
  rw [Scheme.Hom.comp_appTop]
  rfl

def functions : Affine.Coord K (Point k) where
  carrier := {f | ∃ s : Γ(X, ⊤), ∀ p, value k p s = f p}
  algebraMap_mem' r := ⟨scalar k r,fun p => value_scalar k p r⟩
  add_mem' := by
    rintro f g ⟨a,h⟩ ⟨b,e⟩
    exact ⟨a+b,fun p => by rw [map_add,h,e]; rfl⟩
  mul_mem' := by
    rintro f g ⟨a,h⟩ ⟨b,e⟩
    exact ⟨a*b,fun p => by rw [map_mul,h,e]; rfl⟩

theorem value_ne (p : Point k) (s : Γ(X, ⊤)) :
    place k p ∈ X.basicOpen s ↔ value k p s ≠ 0 := by
  change IsLocalRing.closedPoint K ∈ p.val ⁻¹ᵁ X.basicOpen s ↔ _
  rw [Scheme.preimage_basicOpen_top,basicOpen_eq_of_affine']
  change value k p s ∉ IsLocalRing.maximalIdeal K ↔ _
  rw [IsLocalRing.maximalIdeal_eq_bot,Ideal.mem_bot]

theorem value_ext [IsAlgClosed K] [LocallyOfFiniteType k] [AlgebraicGeometry.IsReduced X]
    {a b : Γ(X, ⊤)} (h : ∀ p, value k p a = value k p b) : a = b := by
  have := LocallyOfFiniteType.jacobsonSpace k
  by_contra n
  have ne := (basicOpen_eq_bot_iff (a-b)).not.mpr (sub_ne_zero.mpr n)
  obtain ⟨x,m,u⟩ := nonempty_inter_closedPoints (not_not.mp ((Opens.not_nonempty_iff_eq_bot _).not.mpr ne))
    (X.basicOpen (a-b)).isOpen.isLocallyClosed
  obtain ⟨p,e⟩ := (pointEquivClosedPoint k).surjective ⟨x,u⟩
  have t : place k p = x := congrArg Subtype.val e
  exact (value_ne k p (a-b)).mp (t.symm ▸ m) (by rw [map_sub,h,sub_self])

end ThetaSquare.Geometric
