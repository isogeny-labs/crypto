import Step

/-! Compare interpolation with the existing group of ideal classes. -/
noncomputable section
open FractionalIdeal Polynomial QuadraticAlgebra
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]

def ClassOf (M : Ideal (R c)) (t : Pic c) : Prop :=
  ∃ z : (FI c)ˣ, z.val = (↑M : FI c) ∧
    -Additive.ofMul (ClassGroup.mk (FF c) z) = t

omit [IsAlgClosed K] in
theorem pointClass (p : Points c) : ClassOf c (I c p) (abel c p) :=
  ⟨U c p,val_U c p,(abel_U c p).symm⟩

omit [CharZero K] [IsAlgClosed K] in
theorem ClassOf.mul {M N : Ideal (R c)} {t u : Pic c} (a : ClassOf c M t)
    (b : ClassOf c N u) : ClassOf c (M*N) (t+u) := by
  obtain ⟨z,hz,rfl⟩ := a
  obtain ⟨w,hw,rfl⟩ := b
  exact ⟨z*w,by rw [Units.val_mul,hz,hw,coeIdeal_mul],by rw [map_mul,← neg_add]; rfl⟩

omit [CharZero K] [IsAlgClosed K] in
theorem ClassOf.principal {M : Ideal (R c)} {t : Pic c} (a : ClassOf c M t)
    {v : R c} (hv : v ≠ 0) (m : M = Ideal.span {v}) : t = 0 := by
  obtain ⟨z,hz,rfl⟩ := a
  rw [(ClassGroup.mk_eq_one_of_coe_ideal hz).mpr ⟨v,hv,m⟩]
  exact neg_zero

omit [CharZero K] [IsAlgClosed K] in
theorem sigma_graph (a v : K[X]) :
    Ideal.map (sigma c) (graph c a v) = graph c a (-v) := by
  have hs (r : K[X]) : sigma c (i c r) = i c r := by
    change star _ = _
    ext <;> simp [i]
  have hy : sigma c (Y c) = -Y c := by
    change star _ = _
    ext <;> simp [Y]
  simp only [graph,Ideal.map_span,Set.image_insert_eq,Set.image_singleton,map_add,hs,hy,map_neg]
  rw [show -Y c + i c v = -(Y c + -i c v) by abel]
  simp only [Ideal.span_insert,Ideal.span_singleton_neg]

theorem graphClass (d : Datum c) : ClassOf c (graph c d.a d.v) (datumClass c d) := by
  obtain ⟨p,q,h⟩ := find_pair c d
  rw [Presents.graph_eq c h,Presents.value c h]
  exact ClassOf.mul c (pointClass c _) (pointClass c _)

theorem graphOpp (d : Datum c) : ClassOf c (graph c d.a (-d.v)) (-datumClass c d) := by
  obtain ⟨p,q,h⟩ := find_pair c d
  rw [← sigma_graph,Presents.graph_eq c h,Ideal.map_mul,map_I,map_I,Presents.value c h,
    pairSum,neg_add,← neg_bar,← neg_bar]
  exact ClassOf.mul c (pointClass c _) (pointClass c _)

omit [CharZero K] [IsAlgClosed K] in
theorem ClassOf.graphChange {a v w : K[X]} {t : Pic c}
    (h : ClassOf c (graph c a v) t) (eq : a ∣ v - w) :
    ClassOf c (graph c a w) t := by rwa [← graph_change c a v w eq]

omit [CharZero K] [IsAlgClosed K] in
theorem norm_span {a v : K[X]} (k : K) (e : v^2 - c.f = a * C k) (hk : k ≠ 0) :
    graph c a v = Ideal.span {Y c + i c v} := by
  rw [← normGraph,e]
  apply le_antisymm
  · apply graph_le c _ _ _ _ (rightMem c _ _)
    have h := (graph c (a*C k) v).mul_mem_right (i c (C k⁻¹)) (leftMem c _ _)
    rwa [← map_mul,mul_assoc,← Polynomial.C_mul,mul_inv_cancel₀ hk,map_one,mul_one] at h
  · apply graph_le c _ _ _ _ (rightMem c _ _)
    rw [map_mul]
    exact Ideal.mul_mem_right _ _ (leftMem c _ _)

end ThetaSquare.Quintic
