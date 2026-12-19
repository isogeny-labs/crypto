import ChartIdeal

/-! Equations for theta in charts shifted by one point or by a pair. -/
noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def residueAt (p : Aff c) (d : Datum c) := p.val.2 - valueAt c p.val.1 d
def doubleCut (p q : Aff c) (d : Datum c) :=
  residueAt c q d * rootAt c p.val.1 d - residueAt c p d * rootAt c q.val.1 d

theorem residue_mem (p : Aff c) : residueAt c p ∈ datumRing c :=
  (datumRing c).sub_mem ((datumRing c).algebraMap_mem p.val.2) (value_mem c _)

theorem double_mem (p q : Aff c) : doubleCut c p q ∈ datumRing c :=
  (datumRing c).sub_mem
    ((datumRing c).mul_mem (residue_mem c q) (root_mem c _))
    ((datumRing c).mul_mem (residue_mem c p) (root_mem c _))

variable [CharZero K] [IsAlgClosed K]

theorem single_zeros (q : Aff c) (d : Datum c) (h : d ∈ chartTheta c (addr c q)) :
    rootAt c q.val.1 d = 0 := by
  by_contra n
  have k := (usable_iff c d (conjugate c q)).mp (Or.inl n)
  change Outside c (datumClass c d + addr c (conjugate c q)) at k
  rw [addr_bar,← sub_eq_add_neg] at k
  exact k h

theorem single_cut {p q : Aff c} {d : Datum c} (h : Presents c d p q)
    (n : p.val.1 ≠ q.val.1) (u : q.val.2 ≠ 0) :
    Cuts (datumRing c) (chartTheta c (addr c q)) d (rootAt c q.val.1) := by
  refine chart_cut c ?_ (root_mem c _) (other_mem c p) (pair_parameters c h n u)
    (single_zeros c q) (other_zero c h)
  refine ⟨some p,?_⟩
  rw [chart,h.value c,pairSum,addr,add_sub_cancel_right]

theorem subtract_one {d : Datum c} {p : Aff c} (h : Outside c (datumClass c d - addr c p)) :
    Usable c d (conjugate c p) := by
  rw [usable_iff]
  change Outside c (datumClass c d + addr c (conjugate c p))
  rwa [addr_bar,← sub_eq_add_neg]

omit [IsAlgClosed K] [CharZero K] in
theorem residue_slope {d : Datum c} {p : Aff c} {k : K} (g : Slope c d (conjugate c p) k) :
    residueAt c p d = k*rootAt c p.val.1 d := by
  have e : valueAt c p.val.1 d + k*rootAt c p.val.1 d = - -p.val.2 := g.1
  unfold residueAt
  linear_combination -e

theorem double_zero_general {d : Datum c} {p q : Aff c}
    (n : p.val.1 ≠ q.val.1) (w : d ∈ chartTheta c (pairSum c p q))
    (a : Outside c (datumClass c d - addr c p))
    (b : Outside c (datumClass c d - addr c q)) : doubleCut c p q d = 0 := by
  obtain ⟨k,g⟩ := slope_exists c _ _ (subtract_one c a)
  obtain ⟨l,h⟩ := slope_exists c _ _ (subtract_one c b)
  obtain ⟨e,s⟩ := step_exists c g
  have eq : l = k := by
    by_contra ne
    have r := (s.crossing c h n (subtract_one c b)).mpr ne
    have t := (usable_iff c _ _).mp r
    apply t
    change datumClass c e + addr c (conjugate c q) ∈ thetaSet c
    rw [s.value c]
    change datumClass c d + addr c (conjugate c p) + _ ∈ thetaSet c
    rw [addr_bar,addr_bar,← sub_eq_add_neg,← sub_eq_add_neg,sub_sub]
    exact w
  rw [doubleCut,residue_slope c g,residue_slope c h,eq]
  ring

end ThetaSquare.Quintic
