import ScalarSections

/-! A power of a local equation clears denominators of a scalar
section on its complement. No bound on the initial pole is assumed. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open PLine
variable {a b : FieldPoint S → K} {U V : S.left.Opens}

theorem shrink_affine (h : atPoint p ∈ U) :
    ∃ V : S.left.Opens, IsAffineOpen V ∧ atPoint p ∈ V ∧ V ≤ U := by
  obtain ⟨_,⟨V,v,rfl⟩,m,i⟩ :=
    S.left.isBasis_affineOpens.exists_subset_of_mem_open h U.isOpen
  exact ⟨V,v,m,i⟩

theorem clear_scalar [IsAlgClosed K] [LocallyOfFiniteType S.hom]
    [AlgebraicGeometry.IsReduced S.left] (hb : ScalarAt b p)
    (h : ∀ᶠ q in 𝓝 p, b q ≠ 0 → ScalarAt a q) :
    ∃ n : ℕ, ScalarAt (fun q => b q ^ n * a q) p := by
  obtain ⟨W,j,s,e⟩ := hb
  obtain ⟨U,m,d⟩ := near_iff.mp h
  obtain ⟨V,v,i,l⟩ := shrink_affine (show atPoint p ∈ W ⊓ U from ⟨j,m⟩)
  let k := l.trans inf_le_left
  let r : Γ(S.left, V) := S.left.presheaf.map (homOfLE k).op s
  have t (q : FieldPoint S) (n : atPoint q ∈ V) :
      openValue S.hom (toPoint S q) n r = b q :=
    (openValue_restrict _ _ n k s).trans (e q (k n))
  let B := S.left.basicOpen r
  let u : B ≤ V := S.left.basicOpen_le _
  have hb (q : FieldPoint S) (n : atPoint q ∈ B) : ScalarAt a q :=
    d q (l (u n)).2 (by rw [← t q (u n)]; exact (openValue_ne _ _ _ _).mp n)
  obtain ⟨f,g⟩ := scalar_section a hb
  have := v.isLocalization_basicOpen r
  obtain ⟨n,w,y⟩ := IsLocalization.Away.surj r f
  refine ⟨n+1,V,i,w*r,fun q z => ?_⟩
  change _ = b q ^ (n+1) * a q
  rw [map_mul,t q z,pow_succ]
  by_cases nz : b q = 0
  · rw [nz,mul_zero,mul_zero,zero_mul]
  have o : atPoint q ∈ B := (openValue_ne _ _ z r).mpr ((t q z).trans_ne nz)
  have r' (x : Γ(S.left, V)) :
      openValue S.hom (toPoint S q) o (algebraMap Γ(S.left, V) Γ(S.left, B) x) =
        openValue S.hom (toPoint S q) z x := openValue_restrict _ _ o u x
  have c := congrArg (openValue S.hom (toPoint S q) o) y
  erw [map_mul,map_pow,r',r',g q o,t q z] at c
  rw [← c]
  ring

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.clear_scalar
