import ScalarGerms

/-! Germ arithmetic for evaluating sections on classical points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S} {F : FieldPoint S → FieldPoint T} {G : FieldPoint S → FieldPoint A}
variable {a b : FieldPoint S → K}

theorem ScalarAt.congr (h : ScalarAt a p) (e : a =ᶠ[𝓝 p] b) : ScalarAt b p := by
  obtain ⟨U,i,s,f⟩ := h
  obtain ⟨V,j,g⟩ := near_iff.mp e
  let m : U ⊓ V ≤ U := inf_le_left
  exact ⟨U ⊓ V,⟨i,j⟩,S.left.presheaf.map (homOfLE m).op s,fun q l =>
    (openValue_restrict S.hom (toPoint S q) l m s).trans ((f _ _).trans (g q l.2))⟩

theorem scalar_const (r : K) : ScalarAt (fun _ => r) p :=
  ⟨⊤,True.intro,scalar S.hom r,fun q l => by
    exact (DFunLike.congr_fun (openValue_top _ _ l) _).trans (value_scalar _ _ _)⟩

theorem ScalarAt.add (h : ScalarAt a p) (j : ScalarAt b p) :
    ScalarAt (fun q => a q + b q) p :=
  (h.sub ((scalar_const 0).sub j)).congr (Eventually.of_forall fun q => by simp)

theorem ScalarAt.pow (h : ScalarAt a p) (n : ℕ) : ScalarAt (fun q => a q ^ n) p := by
  induction n with
  | zero => simpa only [pow_zero] using (scalar_const (p := p) (1:K))
  | succ n ih => simp_rw [pow_succ]; exact ih.mul h

theorem ScalarAt.inv (h : ScalarAt a p) (e : a p ≠ 0) :
    ScalarAt (fun q => (a q)⁻¹) p := by
  obtain ⟨U,i,s,f⟩ := h
  let m := S.left.basicOpen_le s
  have u : IsUnit (S.left.presheaf.map (homOfLE m).op s) :=
    S.left.toRingedSpace.isUnit_res_basicOpen s
  obtain ⟨t,l⟩ := isUnit_iff_exists_inv.mp u
  refine ⟨_,(openValue_ne _ _ i s).mpr ((f _ i).trans_ne e),t,fun q j => ?_⟩
  have d := congrArg (openValue S.hom (toPoint S q) j) l
  rw [map_mul,map_one] at d
  have w := (openValue_restrict S.hom (toPoint S q) j m s).trans (f _ _)
  rw [w] at d
  exact (inv_eq_of_mul_eq_one_right d).symm

theorem ScalarAt.div (h : ScalarAt a p) (j : ScalarAt b p) (e : b p ≠ 0) :
    ScalarAt (fun q => a q / b q) p := by
  simp_rw [div_eq_mul_inv]
  exact h.mul (j.inv e)

theorem scalar_sum {ι₁ : Type} (I : Finset ι₁) (s : ι₁ → FieldPoint S → K)
    (h : ∀ i ∈ I, ScalarAt (s i) p) : ScalarAt (fun q => ∑ i ∈ I, s i q) p := by
  classical
  induction I using Finset.induction_on with
  | empty => simpa using (scalar_const (p := p) (0:K))
  | @insert i l n ih =>
    simp only [Finset.sum_insert n]
    exact (h _ (Finset.mem_insert_self _ _)).add (ih fun j u => h j (Finset.mem_insert_of_mem u))

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.ScalarAt.div
