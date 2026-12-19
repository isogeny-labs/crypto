import Ordered

/-! Joint regularity of the group laws on the translated quadratic charts. -/
noncomputable section
open Filter ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
variable {A : Coord K T} {x : T} {F G : T → Pic c}

theorem regular_pair_chart (h : RegularJ c A x G) :
    ∃ b, ∃ d : T → Datum c, RegDatum c A x d ∧ disc c (d x) ≠ 0 ∧
      ∀ᶠ z in around A x, datumClass c (d z) = G z + b := by
  obtain ⟨p,hp⟩ := affine_at c 0
  obtain ⟨q,hq⟩ := affine_at c 1
  have ne : p.val.1 ≠ q.val.1 := by rw [hp,hq]; exact zero_ne_one
  obtain ⟨a,r⟩ := presents_exists c p q (fun e => ne (show (conjugate c p).val.1 = q.val.1 by rw [e]))
  let b := datumClass c a - G x
  have k : G x + b = datumClass c a := add_sub_cancel _ _
  obtain ⟨d,hd,e⟩ := h.chart c b (by rw [k]; exact outside_datum c _)
  refine ⟨b,d,hd,?_,e⟩
  rw [datum_injective c ((center e).trans k),r.disc c]
  exact pow_ne_zero _ (sub_ne_zero.mpr ne)

theorem add_chart (h : RegularJ c A x F) {d : T → Datum c} (r : RegDatum c A x d)
    (ne : disc c (d x) ≠ 0) :
    RegularJ c A x (fun z => F z + datumClass c (d z)) := by
  obtain ⟨p,q,u⟩ := find_pair c (d x)
  let s : Ordered c d := ⟨x,p,q,u⟩
  have t := ordered_split c r ne
  have k := ordered_reg c (s := s) r
  have a := ((h.comp c (ordered_base c s (A := A))).point c k.1).point c k.2
  apply RegularJ.descend c (y := s) t
  apply a.change c
  refine Eventually.of_forall fun z => ?_
  rw [z.showPair.value c,pairSum,add_assoc]

theorem RegularJ.add (h : RegularJ c A x F) (g : RegularJ c A x G) :
    RegularJ c A x (fun z => F z + G z) := by
  obtain ⟨b,d,r,ne,e⟩ := regular_pair_chart c g
  apply ((add_chart c h r ne).translate c (-b)).change c
  exact e.mono fun z a => by rw [a,← add_assoc,add_neg_cancel_right]

omit [CharZero K] [IsAlgClosed K] in
theorem RegFinite.bar {p : T → Aff c} (h : RegFinite c A x p) :
    RegFinite c A x (fun z => conjugate c (p z)) := ⟨h.fst,h.snd.neg⟩

theorem neg_chart {d : T → Datum c} (r : RegDatum c A x d) (ne : disc c (d x) ≠ 0) :
    RegularJ c A x (fun z => -datumClass c (d z)) := by
  obtain ⟨p,q,u⟩ := find_pair c (d x)
  let s : Ordered c d := ⟨x,p,q,u⟩
  have k := ordered_reg c (s := s) r
  have a := (regular_addr c (k.1.bar c)).point c (k.2.bar c)
  apply RegularJ.descend c (y := s) (ordered_split c r ne)
  apply a.change c
  refine Eventually.of_forall fun z => ?_
  rw [addr_bar,addr_bar,z.showPair.value c,pairSum,neg_add]

theorem RegularJ.neg (h : RegularJ c A x F) : RegularJ c A x (fun z => -F z) := by
  obtain ⟨b,d,r,ne,e⟩ := regular_pair_chart c h
  apply ((neg_chart c r ne).translate c b).change c
  exact e.mono fun z a => by rw [a,neg_add,neg_add_cancel_right]

theorem RegularJ.sub (h : RegularJ c A x F) (g : RegularJ c A x G) :
    RegularJ c A x (fun z => F z - G z) := by
  simpa only [sub_eq_add_neg] using h.add c (g.neg c)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.RegularJ.add
#print axioms ThetaSquare.Quintic.RegularJ.neg
