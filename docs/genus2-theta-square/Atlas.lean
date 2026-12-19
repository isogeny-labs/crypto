import Joint

/-! Neighborhoods in the translated quadratic atlas. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]

def chart (b : Pic c) (d : Datum c) := datumClass c d - b

theorem chart_inj (b : Pic c) : Function.Injective (chart c b) :=
  fun _ _ h => datum_injective c (sub_left_inj.mp h)

theorem chart_out (b : Pic c) (d : Datum c) : Outside c (chart c b d + b) := by
  rw [chart,sub_add_cancel]
  exact outside_datum c d

theorem chart_read {z b : Pic c} (h : Outside c (z+b)) :
    chart c b (readChart c (z+b)) = z := by
  rw [chart,read_value c h,add_sub_cancel_right]

theorem chart_image (b : Pic c) :
    Set.range (chart c b) = {z | Outside c (z+b)} :=
  Set.ext fun _ => ⟨by rintro ⟨d,rfl⟩; exact chart_out c b d,fun hz => ⟨_,chart_read c hz⟩⟩

theorem chart_regular (b : Pic c) (d : Datum c) :
    RegularJ c (datumRing c) d (chart c b) := by
  refine ⟨b,id,(datum_regular c).mp (regular_id _ _),?_⟩
  exact Eventually.of_forall fun _ => (sub_add_cancel _ _).symm

theorem choose_chart (z : Pic c) : ∃ b, Outside c (z+b) := by
  obtain ⟨t,h⟩ := outside_some c
  exact ⟨t-z,by rwa [add_sub_cancel]⟩

def aroundChart (b z : Pic c) : Filter (Pic c) :=
  Filter.map (chart c b) (around (datumRing c) (readChart c (z+b)))

theorem regular_into_chart {A : Coord K T} {x : T} {F : T → Pic c}
    (h : RegularJ c A x F) (b : Pic c) (e : Outside c (F x+b)) :
    Tendsto F (around A x) (aroundChart c b (F x)) := by
  have k := h.chart c b e
  have a := ((datum_regular c).mpr (k.reg c)).tendsto
  have eq : F =ᶠ[around A x] (chart c b) ∘ (fun y => readChart c (F y+b)) :=
    (k.near c).mono fun _ j => (chart_read c (j.out c)).symm
  change Filter.map F _ ≤ _
  rw [Filter.map_congr eq,← Filter.map_map]
  exact Filter.map_mono a

theorem chart_le {z a b : Pic c} (h : Outside c (z+a)) (g : Outside c (z+b)) :
    aroundChart c a z ≤ aroundChart c b z := by
  have t := regular_into_chart c (chart_regular c a (readChart c (z+a))) b
    (by rw [chart_read c h]; exact g)
  rw [chart_read c h] at t
  exact t

def jacNear (z : Pic c) : Filter (Pic c) := aroundChart c (choose_chart c z).choose z

theorem jacNear_eq {z b : Pic c} (h : Outside c (z+b)) :
    jacNear c z = aroundChart c b z :=
  le_antisymm (chart_le c (choose_chart c z).choose_spec h)
    (chart_le c h (choose_chart c z).choose_spec)

theorem jacNear_chart (b : Pic c) (d : Datum c) :
    jacNear c (chart c b d) = Filter.map (chart c b) (around (datumRing c) d) := by
  rw [jacNear_eq c (chart_out c b d),aroundChart,chart,sub_add_cancel,read_datum]

end ThetaSquare.Quintic
