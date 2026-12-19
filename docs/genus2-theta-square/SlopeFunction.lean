import CommonField
import RationalPull

/-! The slope as a rational function on the whole surface. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z : Pic c} {p q : Aff c} {d : Datum c}

theorem gen_base : ∀ᶠ z in generalJ c, Outside c z := by
  simpa only [add_zero] using gen_out c 0

theorem base_near (h : Outside c z) : ∀ᶠ y in 𝓝 z, Outside c y :=
  (theta_closed c).isOpen_compl.eventually_mem h

theorem base_chart (d : Datum c) : chart c 0 d = datumClass c d := sub_zero _

theorem base_loc {f : Pic c → K} (h : Loc (datumRing c) d (fun u => f (datumClass c u))) :
    JLoc c (datumClass c d) f := by
  rw [← base_chart]
  apply local_chart
  simp only [base_chart]
  exact h

theorem usable_at (h : Outside c z) (j : Outside c (z + addr c p)) :
    Usable c (readChart c z) p := by
  rw [usable_iff,read_value c h]
  exact j

open Classical in
def kPoint (p : Aff c) (z : Pic c) : K :=
  if h : Usable c (readChart c z) p then (slope_exists c _ _ h).choose else 0

theorem kPoint_spec (h : Outside c z) (j : Outside c (z + addr c p)) :
    Slope c (readChart c z) p (kPoint c p z) := by
  rw [kPoint,dite_eq_left (usable_at c h j)]
  exact (slope_exists c _ _ (usable_at c h j)).choose_spec

theorem kPoint_loc (h : Outside c z) (j : Outside c (z + addr c p)) :
    JLoc c z (kPoint c p) := by
  let d := readChart c z
  have v : RegFinite c (datumRing c) d (fun _ => p) :=
    ⟨Affine.const _ _ _,Affine.const _ _ _⟩
  obtain ⟨u,r,w⟩ := regular_slope c ((datum_regular c).mp (regular_id _ d)) v (usable_at c h j)
  have b := ((chart_regular c 0 d).tendsto c).eventually
    ((outside_open c (addr c p)).eventually_mem (show Outside c (chart c 0 d + addr c p) by
      rw [base_chart,show datumClass c d = z from read_value c h]; exact j))
  rw [← read_value c h]
  apply base_loc
  apply r.change
  filter_upwards [w,b] with y t m
  have g : Outside c (datumClass c y + addr c p) := by rw [← base_chart]; exact m
  have a := kPoint_spec c (outside_datum c y) g
  rw [read_datum] at a
  exact slope_unique c ((usable_iff c y p).mpr g) t a

theorem kPoint_generic (p : Aff c) : ∃ z, JLoc c z (kPoint c p) :=
  (((gen_base c).and (gen_out c (addr c p))).mono fun _ t => kPoint_loc c t.1 t.2).exists

def kFunction (p : Aff c) : Mer c := (kPoint_generic c p).choose_spec.rat c

theorem kFunction_rep (h : Outside c z) (j : Outside c (z + addr c p)) :
    JRep c z (kFunction c p) (kPoint c p) :=
  JLoc.rep_at c (kPoint_generic c p).choose_spec (kPoint_loc c h j)

def difference (p q : Aff c) : Mer c := kFunction c q - kFunction c p

theorem difference_rep (h : Outside c z)
    (j : Outside c (z + addr c p)) (k : Outside c (z + addr c q)) :
    JRep c z (difference c p q) (fun y => kPoint c q y - kPoint c p y) :=
  (kFunction_rep c h k).sub c (kFunction_rep c h j)

end ThetaSquare.Quintic
