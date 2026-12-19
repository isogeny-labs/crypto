import Degree

noncomputable section
open FractionalIdeal WithZero
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def germ (x : Patch c) := localSection c x.1.toMul.val x.2

theorem finite_frame (M : (FI c)ˣ) (P : FinitePlace c) :
    ∃ f : FF c, f ∈ M.val ∧ f ≠ 0 ∧ ¬ denom c (M⁻¹).val f⁻¹ ≤ P.asIdeal := by
  have h : ¬ M.val * (M⁻¹).val ≤ (↑P.asIdeal : FI c) := by
    rw [Units.mul_inv]
    intro e
    obtain ⟨a,ha,ea⟩ := (mem_coeIdeal _).mp (e (show inc c 1 ∈ (1 : FI c) from
      (mem_one_iff _).mpr ⟨1,rfl⟩))
    exact P.isPrime.one_notMem ((IsFractionRing.injective (R c) (FF c) ea : a = 1) ▸ ha)
  rw [mul_le] at h
  push Not at h
  obtain ⟨f,hf,g,hg,hfg⟩ := h
  have t := mul_mem_mul hf hg
  rw [Units.mul_inv] at t
  obtain ⟨a,ea⟩ := (mem_one_iff _).mp t
  have ha : a ∉ P.asIdeal := fun e => hfg ((mem_coeIdeal _).mpr ⟨a,e,ea⟩)
  have hn : f ≠ 0 := by
    intro h
    rw [h,zero_mul,← map_zero (inc c)] at ea
    exact ha ((IsFractionRing.injective (R c) (FF c) ea : a = 0).symm ▸ P.asIdeal.zero_mem)
  refine ⟨f,hf,hn,fun e => ha (e ?_)⟩
  change inc c a * f⁻¹ ∈ (M⁻¹).val
  rw [show inc c a = _ from ea,mul_comm f,mul_inv_cancel_right₀ hn]
  exact hg

theorem generic (x : Patch c) (f : FF c) : germ c x (some ⊥) f := by
  obtain ⟨g,hg,ng,_⟩ := finite_frame c x.1.toMul ⊥
  obtain ⟨a,b,hb,e⟩ := IsFractionRing.div_surjective (R c) (f/g)
  have nb : inc c b ≠ 0 := IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors hb
  have eq : inc c b * f = inc c a * g := by
    rw [mul_comm]
    exact ((div_eq_div_iff nb ng).mp e).symm
  intro h
  apply mem_nonZeroDivisors_iff_ne_zero.mp hb
  apply h
  change inc c b * f ∈ x.1.toMul.val
  rw [eq,← Algebra.smul_def]
  exact x.1.toMul.val.val.smul_mem a hg

theorem locus (x : Patch c) (f : FF c) : IsOpen {p : curve c | germ c x p f} :=
  ⟨(PrimeSpectrum.isClosed_zeroLocus (denom c x.1.toMul.val f : Set (R c))).isOpen_compl,
    fun _ => generic c x f⟩

theorem product (x y : Patch c) (p : Place c) {f g : FF c}
    (hf : germ c x p f) (hg : germ c y p g) : germ c (x+y) p (f*g) := by
  cases p with
  | none =>
    change parameter c ^ (x.2+y.2) * (f*g) ∈ (atInfinity c).valuationSubring
    rw [zpow_add₀ (parameter_ne c),mul_mul_mul_comm]
    exact (atInfinity c).valuationSubring.mul_mem _ _ hf hg
  | some P =>
    change ¬ denom c _ f ≤ P.asIdeal at hf
    change ¬ denom c _ g ≤ P.asIdeal at hg
    obtain ⟨a,ha,na⟩ := Set.not_subset.mp hf
    obtain ⟨b,hb,nb⟩ := Set.not_subset.mp hg
    intro h
    refine (P.isPrime.mem_or_mem (h (x := a*b) ?_)).elim na nb
    change inc c (a*b)*(f*g) ∈ x.1.toMul.val*y.1.toMul.val
    rw [map_mul,mul_mul_mul_comm]
    exact mul_mem_mul ha hb

theorem atW (x : Patch c) (f : FF c) :
    germ c x none f ↔ atInfinity c f ≤ exp x.2 := by
  change parameter c ^ x.2 * f ∈ (atInfinity c).valuationSubring ↔ _
  rw [Valuation.mem_valuationSubring_iff,map_mul,map_zpow₀,parameter_size,
    show exp (-1:ℤ) ^ x.2 = (exp x.2)⁻¹ by simp,
    inv_mul_le_iff₀ (show 0 < exp x.2 from pos_of_ne_zero exp_ne_zero),mul_one]

theorem basisAt (x : Patch c) (p : Place c) :
    ∃ u : (FF c)ˣ, germ c x p u ∧ germ c (-x) p (↑u⁻¹) := by
  cases p with
  | some P =>
    obtain ⟨f,hf,hn,h⟩ := finite_frame c x.1.toMul P
    exact ⟨Units.mk0 f hn,(allAffine c _ x.2 f).mpr hf P,h⟩
  | none =>
    refine ⟨Units.mk0 (parameter c ^ (-x.2)) (zpow_ne_zero _ (parameter_ne c)),?_⟩
    rw [atW,atW,Units.val_inv_eq_inv_val,Units.val_mk0,map_inv₀,map_zpow₀,parameter_size]
    simp

end ThetaSquare.Quintic
