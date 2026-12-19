import ChartFamily

/-! Arbitrary fixed translations give regular transitions on common chart domains. -/
noncomputable section
open Filter ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
variable {A : Coord K T} {x : T} {F : T → Pic c}

omit [IsAlgClosed K] in
theorem Outside.add_ne {z : Pic c} (h : Outside c z) (p : Points c) :
    z + abel c p ≠ 0 := by
  intro g
  exact h ⟨bar c p,by rw [neg_bar,eq_neg_of_add_eq_zero_left g]⟩

theorem InChart.move (h : InChart c A x F) (p : Points c)
    (e : Outside c (F x + abel c p)) : InChart c A x (fun z => F z + abel c p) := by
  cases p with
  | none => simpa only [show abel c none = 0 from rfl,add_zero] using h
  | some p =>
    exact InChart.add_point c (p := fun _ => p) h
      ⟨Affine.const _ _ _,Affine.const _ _ _⟩ e

theorem InChart.shift (h : InChart c A x F) (b : Pic c)
    (out : Outside c (F x + b)) : InChart c A x (fun y => F y + b) := by
  obtain ⟨p,q,rfl⟩ := covers c b
  rw [← add_assoc] at out
  let S : Set (Pic c) := {F x,F x + abel c p,F x + abel c p + abel c q}
  have hs : S.Finite := ((Set.finite_singleton _).insert _).insert _
  have ne : 0 ∉ S := by
    simp only [S,Set.mem_insert_iff,Set.mem_singleton_iff,not_or]
    exact ⟨(Outside.ne_zero c (h.out c)).symm,
      (Outside.add_ne c (h.out c) p).symm,(Outside.ne_zero c out).symm⟩
  obtain ⟨r,_,j⟩ := move_by_point c hs ne Set.finite_empty
  have hr := h.move c (some r) (j _ (by simp [S]))
  have hp := hr.move c p (by rw [add_right_comm]; exact j _ (by simp [S]))
  have hq := hp.move c q (by
    rw [add_right_comm (F x) (abel c (some r)),add_right_comm (F x + _)]
    exact j _ (by simp [S]))
  have endpt := hq.move c (bar c (some r)) (by
    rw [neg_bar]
    convert out using 1
    abel)
  apply endpt.change c
  exact Eventually.of_forall fun _ => by rw [neg_bar]; abel

def RegularJ (A : Coord K T) (x : T) (F : T → Pic c) : Prop :=
  ∃ b, InChart c A x (fun y => F y + b)

theorem RegularJ.chart (h : RegularJ c A x F) (b : Pic c)
    (out : Outside c (F x+b)) : InChart c A x (fun y => F y+b) := by
  obtain ⟨a,ha⟩ := h
  have g := ha.shift c (b-a) (by rwa [add_assoc,add_sub_cancel])
  exact g.change c (Eventually.of_forall fun _ => by abel)

theorem RegularJ.at_zero (h : RegularJ c A x F) (out : Outside c (F x)) :
    InChart c A x F := by
  simpa using h.chart c 0 (by simpa using out)

theorem InChart.regular (h : InChart c A x F) : RegularJ c A x F :=
  ⟨0,by simpa using h⟩

theorem RegularJ.translate (h : RegularJ c A x F) (a : Pic c) :
    RegularJ c A x (fun y => F y + a) := by
  obtain ⟨b,hb⟩ := h
  exact ⟨b-a,hb.change c (Eventually.of_forall fun y => by change F y + b = (F y + a) + (b-a); rw [add_assoc,add_sub_cancel])⟩

theorem RegularJ.near (h : RegularJ c A x F) : ∀ᶠ y in around A x, RegularJ c A y F := by
  obtain ⟨b,hb⟩ := h
  exact (hb.near c).mono fun _ g => ⟨b,g⟩

theorem RegularJ.change {G : T → Pic c} (h : RegularJ c A x F)
    (e : ∀ᶠ y in around A x, F y = G y) : RegularJ c A x G := by
  obtain ⟨b,hb⟩ := h
  exact ⟨b,hb.change c (e.mono fun _ g => congrArg (· + b) g)⟩

theorem RegularJ.comp {U : Type} {B : Coord K U} {t : U → T} {y : U}
    (h : RegularJ c A (t y) F) (r : RegularAt B A t y) :
    RegularJ c B y (fun z => F (t z)) := by
  obtain ⟨b,hb⟩ := h
  exact ⟨b,hb.comp c r⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.InChart.shift
