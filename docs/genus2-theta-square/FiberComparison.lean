import FiberMaps

/-! Comparing classes by a pointwise factor in local coordinates. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open ThetaSquare.Sections Opposite
namespace Fiber
variable {M N : S.left.Modules} {U V W : S.left.Opens}
variable (m : RankOne M) (n : RankOne N)

theorem by_factor {L D : PLine S} {a : FieldPoint S → K}
    (nz : ∀ p, a p ≠ 0)
    (h : ∀ p, ∃ v w, D.RegularAt v p ∧ v p ≠ 0 ∧ L.RegularAt w p ∧
      ∀ᶠ q in 𝓝 p, w q = a q * v q) : L.cl = D.cl := by
  apply PLine.class_equal.mpr
  refine ⟨a,fun p => ?_,nz⟩
  obtain ⟨v,w,r,i,t,d⟩ := h p
  apply (t.div r i).congr
  filter_upwards [r.ne i,d] with q k e
  rw [e,mul_div_cancel_right₀ _ k]

theorem expand (s : Sections.Sec M U) (i : atPoint p ∈ U) (j : atPoint p ∈ W) :
    ∃ V : S.left.Opens, ∃ k : V ≤ U, ∃ l : V ≤ (center m p).patch,
      V ≤ W ∧ ∃ b : atPoint p ∈ V, ∃ r : Sections.Ring V,
        res M k s = r • res M l (center m p).vec ∧
        openValue S.hom (toPoint S p) b r = read m s p := by
  let V := (U ⊓ (center m p).patch) ⊓ W
  let k : V ≤ U := inf_le_left.trans inf_le_left
  let l : V ≤ (center m p).patch := inf_le_left.trans inf_le_right
  have b : atPoint p ∈ V := ⟨⟨i,(center m p).mem⟩,j⟩
  obtain ⟨r,e⟩ := ((center m p).basis V l).surjective (res M k s)
  refine ⟨V,k,l,inf_le_right,b,r,e.symm,?_⟩
  have a : read m (r • res M l (center m p).vec) p = read m (res M k s) p :=
    congrArg (fun t => read m t p) e
  rw [read_smul m _ _ b,read_res m _ b l,read_res m _ b k,center_read,mul_one] at a
  exact a

def slope (f : M ⟶ N) (q : FieldPoint S) : K :=
  read n (evalHom f _ (center m q).vec) q

theorem read_map (f : M ⟶ N) (s : Sections.Sec M U) (i : atPoint p ∈ U) :
    read n (evalHom f U s) p = slope m n f p * read m s p := by
  obtain ⟨V,k,l,_,b,r,e,g⟩ := expand m s i i
  rw [← read_res n _ b k,res_map,e,map_smul,read_smul n _ _ b,← res_map,
    read_res n _ b l,g,mul_comm]
  rfl

theorem class_of_iso (f : M ≅ N) : cls m = cls n := by
  symm
  apply by_factor (a := slope m n f.hom)
  · intro q
    let C := center m q
    have e : evalHom f.inv C.patch (evalHom f.hom C.patch C.vec) = C.vec :=
      congrArg (fun g => evalHom g C.patch C.vec) f.hom_inv_id
    have b := read_map n m f.inv (evalHom f.hom _ C.vec) C.mem
    rw [e,center_read] at b
    exact fun h => one_ne_zero (b.trans (mul_eq_zero_of_right _ h))
  intro q
  let C := center m q
  exact ⟨_,_,read_regular m C.vec C.mem,basis_ne m C.basis C.mem,
    read_regular n (evalHom f.hom _ C.vec) C.mem,
    (mem_near C.mem).mono fun _ h => read_map m n f.hom C.vec h⟩

end Fiber
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.Fiber.class_of_iso
