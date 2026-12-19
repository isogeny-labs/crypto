import OpenValues

/-! Over an algebraically closed field a section on a reduced scheme locally
of finite type is determined by its values on field points of the open. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))
variable {U : X.Opens} {V : Y.Opens}

theorem openValue_ext [IsAlgClosed K] [LocallyOfFiniteType k] [AlgebraicGeometry.IsReduced X]
    {a b : Γ(X, U)} (h : ∀ p (hp : place k p ∈ U), openValue k p hp a = openValue k p hp b) :
    a = b := by
  have := LocallyOfFiniteType.jacobsonSpace k
  by_contra n
  have ne := (basicOpen_eq_bot_iff (a-b)).not.mpr (sub_ne_zero.mpr n)
  obtain ⟨x,m,u⟩ := nonempty_inter_closedPoints
    (not_not.mp ((Opens.not_nonempty_iff_eq_bot _).not.mpr ne))
    (X.basicOpen (a-b)).isOpen.isLocallyClosed
  obtain ⟨p,e⟩ := (pointEquivClosedPoint k).surjective ⟨x,u⟩
  have t : place k p = x := congrArg Subtype.val e
  have r : place k p ∈ X.basicOpen (a-b) := t.symm ▸ m
  exact (openValue_ne k p (X.basicOpen_le (a-b) r) (a-b)).mp r (by rw [map_sub,h,sub_self])

theorem ker_open_iff [IsAlgClosed K] [LocallyOfFiniteType k] [AlgebraicGeometry.IsReduced X]
    (m : X ⟶ Y) (e : m ≫ l = k) (s : Γ(Y, V)) :
    s ∈ RingHom.ker (m.app V).hom ↔
      ∀ p (hp : place l (post k l m e p) ∈ V), openValue l (post k l m e p) hp s = 0 := by
  rw [RingHom.mem_ker]
  have h (p : Point k) (hp : place k p ∈ m ⁻¹ᵁ V) :
      openValue k p hp (m.app V s) = openValue l (post k l m e p) hp s := by
    simpa only [m.appLE_eq_app] using openValue_app k l m e (V := m ⁻¹ᵁ V) le_rfl p hp s
  constructor
  · intro a p hp
    refine (h p hp).symm.trans ?_
    change m.app V s = 0 at a
    rw [a,map_zero]
  intro a
  exact openValue_ext k fun p hp => (h p hp).trans ((a p hp).trans (map_zero _).symm)

end ThetaSquare.Geometric
#print axioms ThetaSquare.Geometric.ker_open_iff
