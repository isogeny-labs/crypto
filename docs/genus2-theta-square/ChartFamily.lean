import StepRegular
import Avoidance

/-! Families in the quadratic chart. Equalities are local at the base point. -/
noncomputable section
open Filter ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]

def readChart (z : Pic c) : Datum c := by
  classical
  by_cases h : Outside c z
  · exact (quadraticChart c).symm ⟨z,h⟩
  · exact (quadraticChart c).symm ⟨_,(outside_some c).choose_spec⟩

theorem read_value {z : Pic c} (h : Outside c z) : datumClass c (readChart c z) = z := by
  unfold readChart
  rw [dite_eq_left h]
  exact congrArg Subtype.val ((quadraticChart c).apply_symm_apply ⟨z,h⟩)

theorem read_datum (d : Datum c) : readChart c (datumClass c d) = d :=
  datum_injective c (read_value c (outside_datum c d))

def InChart (A : Coord K T) (x : T) (F : T → Pic c) : Prop :=
  ∃ d : T → Datum c, RegDatum c A x d ∧ ∀ᶠ y in around A x, datumClass c (d y) = F y

variable {A : Coord K T} {x : T} {F G : T → Pic c}

theorem InChart.change (h : InChart c A x F) (e : ∀ᶠ y in around A x, F y = G y) :
    InChart c A x G := by
  obtain ⟨d,hd,eq⟩ := h
  exact ⟨d,hd,(eq.and e).mono fun _ a => a.1.trans a.2⟩

theorem InChart.out (h : InChart c A x F) : Outside c (F x) := by
  obtain ⟨d,_,eq⟩ := h
  rw [← center eq]
  exact outside_datum c _

theorem InChart.reg (h : InChart c A x F) :
    RegDatum c A x (fun y => readChart c (F y)) := by
  obtain ⟨d,hd,eq⟩ := h
  exact RegDatum.change c hd (eq.mono fun y e => by rw [← e,read_datum])

theorem InChart.near (h : InChart c A x F) : ∀ᶠ y in around A x, InChart c A y F := by
  obtain ⟨d,hd,eq⟩ := h
  exact ((hd.near c).and (localize eq)).mono fun _ g => ⟨d,g.1,g.2⟩

theorem InChart.comp {U : Type} {B : Coord K U} {t : U → T} {y : U}
    (h : InChart c A (t y) F) (r : RegularAt B A t y) :
    InChart c B y (fun z => F (t z)) := by
  obtain ⟨d,hd,eq⟩ := h
  exact ⟨fun z => d (t z),(datum_regular c).mp (((datum_regular c).mpr hd).comp r),
    r.tendsto.eventually eq⟩

theorem InChart.add_point {p : T → Aff c} (h : InChart c A x F)
    (v : RegFinite c A x p) (out : Outside c (F x + addr c (p x))) :
    InChart c A x (fun z => F z + addr c (p z)) := by
  obtain ⟨d,u,eq⟩ := h
  rw [← center eq] at out
  obtain ⟨k,r,g⟩ := regular_slope c u v ((usable_iff c _ _).mpr out)
  let e := fun z => readChart c (F z + addr c (p z))
  have t : ∀ᶠ z in around A x, Step c (d z) (p z) (k z) (e z) ∧
      datumClass c (e z) = F z + addr c (p z) := by
    refine (g.and eq).mono ?_
    rintro z ⟨s,b⟩
    obtain ⟨a,m⟩ := step_exists c s
    have w : datumClass c a = F z + addr c (p z) := (m.value c).trans (by rw [b])
    have j : e z = a := by unfold e; rw [← w,read_datum]
    rw [j]
    exact ⟨m,w⟩
  exact ⟨e,step_regular c u v r (t.mono fun _ a => a.1),t.mono fun _ a => a.2⟩

end ThetaSquare.Quintic
