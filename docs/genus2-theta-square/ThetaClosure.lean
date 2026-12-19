import BackPoints

/-! The finite Abel image is dense in the closed theta curve. -/
noncomputable section
open Filter Polynomial Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology

omit [CharZero K] in
theorem punctured_near_W {S : Set (Back c)} (h : S ∈ around (backRing c) (origin c)) :
    ∃ p ∈ S, p.t ≠ 0 := by
  obtain ⟨f,hf,m,e⟩ := h
  obtain ⟨a,b,j⟩ := back_polynomial c hf
  let r := a^2 - b^2*reflect 6 c.f
  have n : r ≠ 0 := by
    rw [j,origin] at m
    simp only [mul_zero,add_zero] at m
    intro v
    have k := congrArg (Polynomial.eval 0) v
    simp [r,reciprocal_zero,m] at k
  obtain ⟨t,ht⟩ := ((finite_setOfPred_isRoot n).insert 0).exists_notMem
  obtain ⟨s,k⟩ := IsAlgClosed.exists_pow_nat_eq ((reflect 6 c.f).eval t) zero_lt_two
  obtain ⟨p,rfl,rfl⟩ := back_point_exists c t s k
  refine ⟨p,e p ?_,fun z => ht (.inl z)⟩
  intro v
  apply ht
  right
  rw [j] at v
  change r.eval p.t = 0
  simp [r,← back_equation,eq_neg_of_add_eq_zero_left v,mul_pow]

theorem theta_subset_closure : thetaSet c ⊆ closure (Set.range (addr c)) := by
  rintro _ ⟨p,rfl⟩
  cases p with
  | some p => exact subset_closure ⟨p,rfl⟩
  | none =>
    rw [mem_closure_iff]
    intro U hu hp
    have h := (abel_regular c (back_family c (origin c))).tendsto c
    obtain ⟨p,hp,ne⟩ := punctured_near_W c (S := {p | abel c p.point ∈ U})
      (h.eventually (hu.eventually_mem hp))
    rcases p.valid with ⟨_,w,_⟩|⟨a,e,_,_⟩
    · exact (ne w).elim
    · exact ⟨_,hp,a,by rw [e]⟩

theorem theta_closure : closure (Set.range (addr c)) = thetaSet c :=
  Set.Subset.antisymm (closure_minimal (finite_image_sub c) (theta_closed c))
    (theta_subset_closure c)

theorem theta_irreducible : IsIrreducible (thetaSet c) := by
  rw [← theta_closure]
  exact (show IsIrreducible (Set.range (addr c)) from
    ⟨⟨_,(affine_at c 0).choose,rfl⟩,affine_image c⟩).closure

theorem translated_theta_irreducible (a : Pic c) :
    IsIrreducible ((fun z => z+a) ⁻¹' thetaSet c) := by
  have h : (fun z => z+a) ⁻¹' thetaSet c = (fun z => z + -a) '' thetaSet c := by
    ext z
    exact ⟨fun e => ⟨z+a,e,add_neg_cancel_right z a⟩,
      by rintro ⟨u,hu,rfl⟩; exact (show u + -a + a ∈ thetaSet c by rwa [neg_add_cancel_right])⟩
  rw [h]
  exact (theta_irreducible c).image _ (translation_continuous c _).continuousOn

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.theta_closure
#print axioms ThetaSquare.Quintic.theta_irreducible
