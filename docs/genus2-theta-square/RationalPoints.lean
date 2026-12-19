import SurfaceSmooth
import Mathlib.AlgebraicGeometry.AlgClosed.Basic

/-! The closed and K-valued points are precisely the specified divisor classes. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem classical_injective : Function.Injective (classicalPoint c) := by
  intro x y h
  have e := congrArg ZPoint.locus h
  rw [classical_locus,classical_locus] at e
  exact Set.singleton_injective e

theorem classical_closed (z : Pic c) :
    IsClosed ({classicalPoint c z} : Set (Surface c)) := by
  have := closed_points c
  apply isOpen_compl_iff.mp
  apply ZPoint.open_iff.mpr
  refine ⟨{z}ᶜ,isClosed_singleton.isOpen_compl,?_⟩
  ext p
  constructor
  · rintro ⟨y,h,n⟩ e
    rw [Set.mem_singleton_iff.mp e,classical_locus] at h
    exact n h
  intro n
  by_contra a
  apply n
  apply ZPoint.ext
  rw [classical_locus]
  have b : ∀ y ∈ p.locus, y = z := fun y h => by_contra fun t => a ⟨y,h,t⟩
  obtain ⟨y,h⟩ := p.irr.nonempty
  exact Set.Subset.antisymm (fun y g => b y g) (Set.singleton_subset_iff.mpr (b y h ▸ h))

def classToClosed : Pic c ≃ closedPoints (jacScheme c) :=
  Equiv.ofBijective (fun z => ⟨classicalPoint c z,classical_closed c z⟩)
    ⟨fun _ _ e => classical_injective c (congrArg Subtype.val e),by
      rintro ⟨p,h⟩
      obtain ⟨z,e⟩ := ZPoint.closed_is_point (X := Pic c) (s := p) h
      exact ⟨z,Subtype.ext e⟩⟩

abbrev RationalPoint :=
  {p : Spec (CommRingCat.of K) ⟶ jacScheme c // p ≫ jacBase c = 𝟙 _}

def rationalPoint : Pic c ≃ RationalPoint c := by
  have := surface_finiteType c
  exact (classToClosed c).trans (pointEquivClosedPoint (jacBase c)).symm

theorem rational_apply (z : Pic c) :
    (rationalPoint c z).val (IsLocalRing.closedPoint K) = classicalPoint c z := by
  have := surface_finiteType c
  exact congrArg Subtype.val ((pointEquivClosedPoint (jacBase c)).apply_symm_apply (classToClosed c z))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.rationalPoint
