import SlopeProduct
import SimplePole

/-! Clearing the denominator of a slope at a point of the pole curve. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z : Pic c} {p q : Aff c} {d : Datum c}

def rootMer (p : Aff c) : Mer c := embedAt c 0 ⟨_,root_mem c p.val.1⟩
def valueMer (p : Aff c) : Mer c := embedAt c 0 ⟨_,value_mem c p.val.1⟩

theorem rep_base (a : datumRing c) (h : Outside c z) :
    JRep c z (embedAt c 0 a) (fun y => a.val (readChart c y)) := by
  have t := rep_embed c 0 (readChart c z) a
  rw [base_chart,read_value c h] at t
  exact t.congr c (Eventually.of_forall fun y => by rw [inCoords,add_zero])

theorem rep_root (p : Aff c) (h : Outside c z) :
    JRep c z (rootMer c p) (fun y => rootAt c p.val.1 (readChart c y)) :=
  rep_base c ⟨_,root_mem c p.val.1⟩ h

theorem rep_value (p : Aff c) (h : Outside c z) :
    JRep c z (valueMer c p) (fun y => valueAt c p.val.1 (readChart c y)) :=
  rep_base c ⟨_,value_mem c p.val.1⟩ h

theorem clear_slope (p : Aff c) :
    valueMer c p + kFunction c p * rootMer c p = constantJ c (-p.val.2) := by
  have g := (gen_base c).and (gen_out c (addr c p))
  obtain ⟨z,h,j⟩ := g.exists
  apply (((rep_value c p h).add c ((kFunction_rep c h j).mul c (rep_root c p h))).iff_eq c
    (rep_const c z _)).mpr
  exact g.mono fun _ t => (kPoint_spec c t.1 t.2).1

theorem cleared_rep (p : Aff c) (h : Outside c z) (j : Outside c (z + addr c q)) :
    JRep c z (difference c p q * rootMer c p) (fun y =>
      kPoint c q y * rootAt c p.val.1 (readChart c y) -
      (-p.val.2 - valueAt c p.val.1 (readChart c y))) := by
  have eq : kFunction c p * rootMer c p = constantJ c (-p.val.2) - valueMer c p := by
    rw [← clear_slope,add_sub_cancel_left]
  rw [difference,sub_mul,eq]
  exact ((kFunction_rep c h j).mul c (rep_root c p h)).sub c
    ((rep_const c z _).sub c (rep_value c p h))

theorem pole_coefficient {t : Aff c} (w : Presents c d t (conjugate c p))
    (j : Outside c (datumClass c d + addr c q)) :
    jval c (datumClass c d) (difference c p q * rootMer c p) = 2 * p.val.2 := by
  rw [(cleared_rep c p (outside_datum c d) j).value c,read_datum]
  have v : valueAt c p.val.1 d = p.val.2 := by
    have a := (w.swap c).eval c
    change d.v.eval p.val.1 = - -p.val.2 at a
    rwa [neg_neg] at a
  have a : rootAt c p.val.1 d = 0 := by
    simp [rootAt,w.1,u,base,conjugate]
  rw [a,v]
  ring

theorem pole_frame {t : Aff c} (w : Presents c d t (conjugate c p))
    (n : t.val.1 ≠ p.val.1) (o : p.val.2 ≠ 0) :
    ThetaFrame c (addr c p) (datumClass c d) (rootMer c p) := by
  have f : Cuts (datumRing c) (chart c 0 ⁻¹' thetaAt c (addr c p)) d (rootAt c p.val.1) := by
    have e : chart c 0 ⁻¹' thetaAt c (addr c p) = chartTheta c (addr c (conjugate c p)) := by
      ext u
      change chart c 0 u + addr c p ∈ thetaSet c ↔ chart c (addr c (conjugate c p)) u ∈ thetaSet c
      rw [base_chart,chart,addr_bar,sub_neg_eq_add]
    rw [e]
    exact single_cut c w n (neg_ne_zero.mpr o)
  rw [← base_chart]
  refine ⟨_,?_,rep_embed c 0 d ⟨_,root_mem c p.val.1⟩⟩
  rw [Equation,chart_near]
  exact f.near.mono fun _ u => cuts_equation c u

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.pole_coefficient
