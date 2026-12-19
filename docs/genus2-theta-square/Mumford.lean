import OffTheta

/-! The affine quadratic chart outside theta. We use the ideal (a,Y+v). -/
noncomputable section
open Polynomial QuadraticAlgebra
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

@[ext] structure Datum where
  a : K[X]
  v : K[X]
  monic : a.Monic
  two : a.natDegree = 2
  small : v.natDegree ≤ 1
  dvd : a ∣ v^2 - c.f

def Presents (d : Datum c) (p q : Aff c) : Prop :=
  d.a = u c (some p) (some q) ∧
    (⟨d.v,1⟩ : R c) ∈ I c (some p) * I c (some q)

theorem plusY (v : K[X]) : Y c + i c v = (⟨v,1⟩ : R c) := by
  ext1 <;> simp [Y,i]

theorem linear_graph (p : Aff c) (v : K[X]) (e : v.eval p.val.1 = -p.val.2) :
    graph c (X - C p.val.1) v = I c (some p) := by
  rw [graph_change c _ v (C (v.eval p.val.1)) (dvd_iff_isRoot.mpr (by simp [IsRoot]))]
  simp [graph,I,pointIdeal,e,sub_eq_add_neg]

variable [CharZero K]

theorem Presents.ne {d : Datum c} {p q : Aff c} (h : Presents c d p q) :
    conjugate c p ≠ q := by
  rintro rfl
  have k := h.2
  change _ ∈ I c (some p) * I c (bar c (some p)) at k
  rw [pair_prod,Ideal.mem_span_singleton,i,algebraMap_dvd_iff] at k
  have g : X - C p.val.1 ∣ (1 : K[X]) := k.2
  have := natDegree_le_of_dvd g one_ne_zero
  simp at this


theorem Presents.graph_eq {d : Datum c} {p q : Aff c} (h : Presents c d p q) :
    graph c d.a d.v = I c (some p) * I c (some q) := by
  apply le_antisymm
  · exact graph_le c _ _ _ (h.1.symm ▸ u_mem c (some p) (some q)) (by rw [plusY]; exact h.2)
  rintro ⟨A,B⟩ hz
  obtain ⟨t,ht⟩ := (idealBasis c _ _ h.2 A B).mp hz
  have k := (graph c d.a d.v).add_mem
    ((graph c d.a d.v).mul_mem_left (i c t) (leftMem c _ _))
    ((graph c d.a d.v).mul_mem_left (i c B) (rightMem c _ _))
  rw [plusY] at k
  rw [← h.1] at ht
  convert k using 1
  ext1 <;> simp [i,mul_comm]
  linear_combination ht

theorem presents_exists (p q : Aff c) (ne : conjugate c p ≠ q) :
    ∃ d, Presents c d p q := by
  let a := u c (some p) (some q)
  let M := I c (some p) * I c (some q)
  have hm : a.Monic := (monic_X_sub_C _).mul (monic_X_sub_C _)
  have hd : a.natDegree = 2 := by
    simp [a,u,base,natDegree_mul (X_sub_C_ne_zero _) (X_sub_C_ne_zero _)]
  obtain ⟨z,hz,hi⟩ := im_one c (some p) (some q) (Or.inr (Or.inr
    (fun e => ne (Option.some.inj e))))
  let v := z.re % a
  have hv : (⟨v,1⟩ : R c) ∈ M := by
    have h := M.sub_mem hz (M.mul_mem_left (i c (z.re / a)) (u_mem c (some p) (some q)))
    convert h using 1
    ext1
    · change v = z.re - (i c (z.re / a) * i c a).re
      simp [i,v]
      exact eq_sub_of_add_eq (by rw [mul_comm]; exact EuclideanDomain.mod_add_div z.re a)
    · simp [i,hi]
  have dv : a ∣ v^2 - c.f := by
    have h : (⟨v^2 - c.f,0⟩ : R c) ∈ M := by
      convert M.mul_mem_left (i c v - Y c) hv using 1
      ext1 <;> simp [i,Y,pow_two]
      ring
    simpa only [mul_zero,sub_zero] using (idealBasis c _ _ hv _ _).mp h
  have hs := natDegree_mod_lt z.re (q := a) (by omega)
  exact ⟨⟨a,v,hm,hd,by unfold v; omega,dv⟩,rfl,hv⟩

end ThetaSquare.Quintic
