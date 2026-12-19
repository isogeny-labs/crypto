import Incidence

/-! The complement of the Abel image and reduced effective representatives. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] [CharZero K] (c : Model K)

def thetaSet : Set (Pic c) := Set.range (abel c)
def Outside (x : Pic c) : Prop := x ∉ thetaSet c

theorem Outside.ne_zero {x : Pic c} (h : Outside c x) : x ≠ 0 :=
  fun e => h ⟨none,e.symm⟩

theorem Outside.neg {x : Pic c} (h : Outside c x) : Outside c (-x) := by
  rintro ⟨p,hp⟩
  exact h ⟨bar c p,by rw [neg_bar,hp,neg_neg]⟩

theorem out_neg (x : Pic c) : Outside c (-x) ↔ Outside c x :=
  ⟨fun h => neg_neg x ▸ Outside.neg c h,Outside.neg c⟩


theorem abel_injective : Function.Injective (abel c) := by
  intro p q e
  by_cases h : abel c p = 0
  · exact ((zero_iff c p).mp h).trans ((zero_iff c q).mp (e.symm.trans h)).symm
  rcases uniquePair c p none q none (by simpa [abel] using h) (by rw [e]) with eq|eq
  · exact eq.symm
  · exact (h (e.trans ((zero_iff c q).mpr eq))).elim

theorem out_pair (p q : Aff c) :
    Outside c (abel c (some p) + abel c (some q)) ↔ conjugate c p ≠ q := by
  constructor
  · rintro h rfl
    apply Outside.ne_zero c h
    change abel c (some p) + abel c (bar c (some p)) = 0
    rw [neg_bar,add_neg_cancel]
  · intro ne
    have hn : abel c (some p) + abel c (some q) ≠ 0 := by
      intro h
      apply ne
      apply Option.some.inj
      apply abel_injective c
      change abel c (bar c (some p)) = _
      rw [neg_bar,← eq_neg_of_add_eq_zero_right h]
    rintro ⟨r,hr⟩
    have h := uniquePair c _ _ none r hn (by simpa only [show abel c none = 0 from rfl,
      zero_add] using hr)
    simp at h

theorem out_add (p q r : Aff c)
    (h : Outside c (abel c (some p) + abel c (some q))) :
    Outside c (abel c (some p) + abel c (some q) + abel c (some r)) ↔
      conjugate c p ≠ r ∧ conjugate c q ≠ r := by
  let x := abel c (some p) + abel c (some q)
  have eq := (incidence c x (Outside.ne_zero c h) (bar c (some p)) (bar c (some q))
    (by rw [neg_bar,neg_bar,← neg_add])).1 (some r)
  change (some r = some (conjugate c p) ∨ some r = some (conjugate c q)) ↔ _ at eq
  rw [add_comm _ (abel c (some r))]
  unfold Outside thetaSet
  rw [Set.mem_range]
  simpa only [Option.some.injEq,not_or,ne_eq,eq_comm] using not_congr eq.symm

variable [IsAlgClosed K]

theorem out_rep {x : Pic c} (h : Outside c x) :
    ∃ p q : Aff c, conjugate c p ≠ q ∧ abel c (some p) + abel c (some q) = x := by
  obtain ⟨p,q,rfl⟩ := covers c x
  cases p with
  | none => exact (h ⟨q,(zero_add _).symm⟩).elim
  | some p =>
    cases q with
    | none => exact (h ⟨some p,(add_zero _).symm⟩).elim
    | some q => exact ⟨p,q,(out_pair c p q).mp h,rfl⟩

end ThetaSquare.Quintic
