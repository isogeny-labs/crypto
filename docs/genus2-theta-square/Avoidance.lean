import OffTheta

/-! Moving finite sets off the Abel curve using the two-point incidence bound. -/
noncomputable section
open Set
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]

abbrev addr (p : Aff c) := abel c (some p)

omit [IsAlgClosed K] in
theorem addr_bar (p : Aff c) : addr c (conjugate c p) = -addr c p :=
  neg_bar c (some p)

omit [IsAlgClosed K] in
theorem addr_inj : Function.Injective (addr c) :=
  fun _ _ h => Option.some.inj (abel_injective c h)

omit [CharZero K] in
theorem affine_at (t : K) : ∃ p : Aff c, p.val.1 = t := by
  obtain ⟨y,e⟩ := IsAlgClosed.exists_pow_nat_eq (c.f.eval t) zero_lt_two
  exact ⟨⟨(t,y),e⟩,rfl⟩

omit [CharZero K] in
theorem infinite_affine : Infinite (Aff c) :=
  Infinite.of_surjective (fun p : Aff c => p.val.1) (affine_at c)

theorem infinite_group : Infinite (Pic c) := by
  have := infinite_affine c
  exact Infinite.of_injective _ (addr_inj c)

theorem bad_finite {z : Pic c} (ne : z ≠ 0) :
    {p : Aff c | ¬ Outside c (z + addr c p)}.Finite := by
  obtain ⟨p,q,e⟩ := covers c (-z)
  have h := ((finite_singleton q).insert p).preimage
    (show Set.InjOn (@some (Aff c)) _ from fun _ _ _ _ e => Option.some.inj e)
  apply h.subset
  intro a ha
  apply (incidence c z ne p q e).1 (some a) |>.mpr
  obtain ⟨s,hs⟩ := not_not.mp (show ¬(z + addr c a ∉ thetaSet c) from ha)
  exact ⟨s,(add_comm _ _).trans hs.symm⟩

theorem move_by_point {S : Set (Pic c)} (hs : S.Finite) (h : 0 ∉ S)
    {F : Set K} (hf : F.Finite) :
    ∃ p : Aff c, p.val.1 ∉ F ∧ ∀ z ∈ S, Outside c (z + addr c p) := by
  let B := ⋃ z ∈ S, {p : Aff c | ¬ Outside c (z + addr c p)}
  have hb : B.Finite := hs.biUnion (fun z hz => bad_finite c (fun e => h (e ▸ hz)))
  obtain ⟨x,hx⟩ := (hf.union (hb.image (fun p => p.val.1))).exists_notMem
  obtain ⟨p,rfl⟩ := affine_at c x
  refine ⟨p,fun e => hx (.inl e),fun z hz => ?_⟩
  by_contra hn
  exact hx (.inr ⟨p,mem_biUnion hz hn,rfl⟩)

theorem move_finite {S : Set (Pic c)} (hs : S.Finite) :
    ∃ b : Pic c, ∀ z ∈ S, Outside c (z + b) := by
  have := infinite_group c
  obtain ⟨a,ha⟩ := (hs.image Neg.neg).exists_notMem
  have zero : (0 : Pic c) ∉ (fun z => z + a) '' S := by
    rintro ⟨z,hz,e⟩
    exact ha ⟨z,hz,(eq_neg_of_add_eq_zero_right e).symm⟩
  obtain ⟨p,_,h⟩ := move_by_point c (hs.image _) zero finite_empty
  exact ⟨a + addr c p,fun z hz => by rw [← add_assoc]; exact h _ ⟨z,hz,rfl⟩⟩

theorem outside_some : ∃ z, Outside c z := by
  obtain ⟨b,h⟩ := move_finite c (finite_singleton 0)
  exact ⟨0+b,h _ rfl⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.move_finite
