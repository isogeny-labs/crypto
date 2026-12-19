import ClassicalTopology
import Mathlib.AlgebraicGeometry.Morphisms.UniversallyClosed

/-! The topology of field points detects closed proper images and
preserves irreducibility over an algebraically closed field. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S} {F : FieldPoint S → FieldPoint T} {G : FieldPoint S → FieldPoint A}
variable [IsAlgClosed K] [LocallyOfFiniteType S.hom] [LocallyOfFiniteType T.hom]

theorem exists_point {V : Set S.left} (v : IsLocallyClosed V) (h : V.Nonempty) :
    ∃ p : FieldPoint S, atPoint p ∈ V := by
  have := LocallyOfFiniteType.jacobsonSpace S.hom
  obtain ⟨x,m,a⟩ := nonempty_inter_closedPoints h v
  obtain ⟨q,e⟩ := (pointEquivClosedPoint S.hom).surjective ⟨x,a⟩
  have l : place S.hom q = x := congrArg Subtype.val e
  exact ⟨(toPoint S).symm q,(show place S.hom q ∈ V by rw [l]; exact m)⟩

theorem at_injective (S : OverK K) [LocallyOfFiniteType S.hom] :
    Function.Injective (atPoint (S := S)) := by
  intro p q e
  exact (toPoint S).injective ((pointEquivClosedPoint S.hom).injective (Subtype.ext e))

theorem at_closed (p : FieldPoint S) : IsClosed ({atPoint p} : Set S.left) :=
  (pointEquivClosedPoint S.hom (toPoint S p)).property

theorem point_closed (p : FieldPoint S) : IsClosed ({p} : Set (FieldPoint S)) := by
  rw [show ({p} : Set (FieldPoint S)) = atPoint ⁻¹' ({atPoint p} : Set S.left) from
    Set.ext fun _ => (at_injective S).eq_iff.symm]
  exact (at_closed p).preimage (at_continuous _)

theorem closed_map (f : S ⟶ T) [UniversallyClosed f.left] :
    IsClosedMap (fun p : FieldPoint S => p ≫ f) := by
  intro E e
  obtain ⟨V,v,rfl⟩ := isClosed_induced_iff.mp e
  refine isClosed_induced_iff.mpr ⟨_,f.left.isClosedMap V v,?_⟩
  ext q
  constructor
  · rintro ⟨x,m,l⟩
    obtain ⟨p,a,b⟩ := exists_point (S := S)
      (v.inter ((at_closed q).preimage f.left.continuous)).isLocallyClosed ⟨x,m,l⟩
    exact ⟨p,a,at_injective T b⟩
  · rintro ⟨p,a,rfl⟩
    exact ⟨_,a,rfl⟩

theorem tube (f : S ⟶ T) [UniversallyClosed f.left] (q : FieldPoint T)
    {P : FieldPoint S → Prop} (h : ∀ p, p ≫ f = q → ∀ᶠ t in 𝓝 p, P t) :
    ∀ᶠ y in 𝓝 q, ∀ t, t ≫ f = y → P t := by
  let E := (interior {t | P t})ᶜ
  have n : q ∉ (fun p : FieldPoint S => p ≫ f) '' E := by
    rintro ⟨p,m,e⟩
    exact m (mem_interior_iff_mem_nhds.mpr (h p e))
  have v := (closed_map f _ isOpen_interior.isClosed_compl).isOpen_compl.eventually_mem n
  exact v.mono fun _ w p e => interior_subset (by_contra fun t => w ⟨_,t,e⟩)

theorem irreducible (S : OverK K) [LocallyOfFiniteType S.hom] [IrreducibleSpace S.left] :
    IrreducibleSpace (FieldPoint S) := by
  obtain ⟨p,_⟩ := exists_point (S := S) isOpen_univ.isLocallyClosed Set.univ_nonempty
  apply (irreducibleSpace_def _).mpr
  refine ⟨⟨p,True.intro⟩,?_⟩
  rintro E F e f ⟨x,_,m⟩ ⟨y,_,n⟩
  obtain ⟨V,v,rfl⟩ := isOpen_induced_iff.mp e
  obtain ⟨W,w,rfl⟩ := isOpen_induced_iff.mp f
  obtain ⟨z,_,b⟩ := (IrreducibleSpace.isIrreducible_univ S.left).2 V W v w
    ⟨_,True.intro,m⟩ ⟨_,True.intro,n⟩
  obtain ⟨t,j⟩ := exists_point (S := S) (v.inter w).isLocallyClosed ⟨z,b⟩
  exact ⟨_,True.intro,j⟩

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.tube
