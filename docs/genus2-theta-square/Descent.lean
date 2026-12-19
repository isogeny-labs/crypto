import Comparison

/-! Recover the affine fractional ideal from local lattices of rational functions. -/
noncomputable section
open FractionalIdeal PrimeSpectrum
open scoped nonZeroDivisors
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

abbrev Reg (P : FinitePlace c) (f : FF c) := localSection c 1 0 (some P) f

structure Lattice where
  fiber : FinitePlace c → Submodule (R c) (FF c)
  locus : ∀ f, IsOpen {P | f ∈ fiber P}
  stable : ∀ P a f, Reg c P a → f ∈ fiber P → a*f ∈ fiber P

structure DualFrames (L D : Lattice c) : Prop where
  pair : ∀ P f g, f ∈ L.fiber P → g ∈ D.fiber P → Reg c P (f*g)
  frame : ∀ P, ∃ u : (FF c)ˣ, u.val ∈ L.fiber P ∧ (↑u⁻¹ : FF c) ∈ D.fiber P

variable {c} {L D : Lattice c}

theorem DualFrames.flip (h : DualFrames c L D) : DualFrames c D L where
  pair P f g hf hg := by rw [mul_comm]; exact h.pair P g f hg hf
  frame P := by
    obtain ⟨u,hf,hg⟩ := h.frame P
    exact ⟨u⁻¹,hg,by simpa using hf⟩

theorem neighborhood {V : Set (FinitePlace c)} (op : IsOpen V)
    {P : FinitePlace c} (hp : P ∈ V) :
    ∃ r : R c, r ∉ P.asIdeal ∧ ∀ Q : FinitePlace c, r ∉ Q.asIdeal → Q ∈ V := by
  obtain ⟨_,⟨r,rfl⟩,hr,e⟩ := isTopologicalBasis_basic_opens.isOpen_iff.mp op P hp
  exact ⟨r,hr,fun _ h => e h⟩

theorem clear_regular (s : R c) (f : FF c)
    (h : ∀ P : FinitePlace c, s ∉ P.asIdeal → Reg c P f) :
    ∃ n : ℕ, inc c (s^n)*f ∈ (1 : FI c) := by
  suffices s ∈ (denom c 1 f).radical from this
  rw [← vanishingIdeal_zeroLocus_eq_radical,mem_vanishingIdeal]
  intro P hp
  by_contra hn
  exact h P hn hp

theorem extend_at (h : DualFrames c L D) (s : R c) (f : FF c)
    (hs : ∀ P : FinitePlace c, s ∉ P.asIdeal → f ∈ L.fiber P)
    (P : FinitePlace c) : ∃ n : ℕ, inc c (s^n)*f ∈ L.fiber P := by
  obtain ⟨u,hu,hv⟩ := h.frame P
  obtain ⟨t,ht,e⟩ := neighborhood (D.locus ↑u⁻¹) hv
  obtain ⟨n,hn⟩ := clear_regular (s*t) (f*↑u⁻¹) (by
    intro Q hq
    exact h.pair Q _ _ (hs Q fun a => hq (Ideal.mul_mem_right _ _ a))
      (e Q fun b => hq (Ideal.mul_mem_left _ _ b)))
  refine ⟨n,?_⟩
  have hr : Reg c P (inc c (s^n)*f*↑u⁻¹) := by
    intro sub
    apply ht
    apply P.isPrime.mem_of_pow_mem n
    apply sub
    change inc c (t^n)*(inc c (s^n)*f*↑u⁻¹) ∈ (1 : FI c)
    rw [mul_comm s t,mul_pow,map_mul] at hn
    convert hn using 1
    ring
  have v := L.stable P _ _ hr hu
  rwa [mul_assoc _ (↑u⁻¹ : FF c),Units.inv_mul,mul_one] at v

theorem clear_affine (h : DualFrames c L D) (s : R c) (f : FF c)
    (hs : ∀ P : FinitePlace c, s ∉ P.asIdeal → f ∈ L.fiber P) :
    ∃ n : ℕ, ∀ P, inc c (s^n)*f ∈ L.fiber P := by
  let V : ℕ → Set (FinitePlace c) := fun n => {P | inc c (s^n)*f ∈ L.fiber P}
  have mono : Monotone V := by
    apply monotone_nat_of_le_succ
    intro n P hp
    change inc c (s^(n+1))*f ∈ L.fiber P
    rw [pow_succ',map_mul,mul_assoc,← Algebra.smul_def]
    exact (L.fiber P).smul_mem s hp
  obtain ⟨n,hn⟩ := isCompact_univ.elim_directed_cover V (fun _ => L.locus _)
    (fun P _ => Set.mem_iUnion.mpr (extend_at h s f hs P)) mono.directed_le
  exact ⟨n,fun P => hn (Set.mem_univ P)⟩


def affine (L : Lattice c) : Submodule (R c) (FF c) where
  carrier := {f | ∀ P, f ∈ L.fiber P}
  zero_mem' P := (L.fiber P).zero_mem
  add_mem' ha hb P := (L.fiber P).add_mem (ha P) (hb P)
  smul_mem' a _ hf P := (L.fiber P).smul_mem a (hf P)

theorem extend (h : DualFrames c L D) (P : FinitePlace c) {f : FF c}
    (hf : f ∈ L.fiber P) : ∃ a ∉ P.asIdeal, inc c a*f ∈ affine L := by
  obtain ⟨s,hs,e⟩ := neighborhood (L.locus f) hf
  obtain ⟨n,hn⟩ := clear_affine h s f e
  exact ⟨s^n,fun t => hs (P.isPrime.mem_of_pow_mem n t),hn⟩

theorem pair_affine (h : DualFrames c L D) {f g : FF c}
    (hf : f ∈ affine L) (hg : g ∈ affine D) : f*g ∈ (1 : FI c) :=
  (allAffine c 1 0 _).mp (fun P => h.pair P f g (hf P) (hg P))

def idealOf (h : DualFrames c L D) : FI c := by
  refine ⟨affine L,?_⟩
  obtain ⟨u,hu,_⟩ := h.flip.frame ⊥
  obtain ⟨s,hs,e⟩ := extend h.flip ⊥ hu
  have ns : s ≠ 0 := hs
  have ng : inc c s * u.val ≠ 0 := mul_ne_zero
    (IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors (mem_nonZeroDivisors_iff_ne_zero.mpr ns)) u.ne_zero
  obtain ⟨a,b,hb,t⟩ := IsFractionRing.div_surjective (R c) (inc c s*u.val)
  have nb : inc c b ≠ 0 := IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors hb
  have eq : inc c a = inc c s*u.val * inc c b := (div_eq_iff nb).mp t
  have na : a ≠ 0 := fun he => (mul_ne_zero ng nb) (eq.symm.trans (by rw [he,map_zero]))
  have ha : inc c a ∈ affine D := by
    rw [eq,mul_comm,← Algebra.smul_def]
    exact (affine D).smul_mem b e
  refine ⟨a,mem_nonZeroDivisors_iff_ne_zero.mpr na,fun f hf => ?_⟩
  rw [Algebra.smul_def]
  exact (mem_one_iff _).mp (pair_affine h.flip ha hf)

theorem local_recovery (h : DualFrames c L D) (P : FinitePlace c) (f : FF c) :
    localSection c (idealOf h) 0 (some P) f ↔ f ∈ L.fiber P := by
  constructor
  · intro e
    change ¬ denom c (idealOf h) f ≤ P.asIdeal at e
    obtain ⟨a,ha,na⟩ := Set.not_subset.mp e
    have n : inc c a ≠ 0 := by
      apply IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors
      exact mem_nonZeroDivisors_iff_ne_zero.mpr (fun z => na (z.symm ▸ P.asIdeal.zero_mem))
    have r : Reg c P (inc c a)⁻¹ := by
      intro sub
      apply na
      apply sub
      change inc c a * (inc c a)⁻¹ ∈ (1 : FI c)
      rw [mul_inv_cancel₀ n]
      exact (mem_one_iff _).mpr ⟨1,map_one _⟩
    have t := L.stable P _ _ r ((show inc c a*f ∈ affine L from ha) P)
    rwa [inv_mul_cancel_left₀ n] at t
  · intro hf e
    obtain ⟨a,na,ha⟩ := extend h P hf
    exact na (e ha)


theorem invertible (h : DualFrames c L D) : idealOf h * idealOf h.flip = 1 := by
  apply le_antisymm
  · exact mul_le.mpr fun _ hf _ hg => pair_affine h hf hg
  · intro f hf
    apply (allAffine c _ 0 f).mp
    intro P e
    obtain ⟨u,hu,hv⟩ := h.frame P
    obtain ⟨a,na,ha⟩ := extend h P hu
    obtain ⟨b,nb,hb⟩ := extend h.flip P hv
    obtain ⟨r,rfl⟩ := (mem_one_iff _).mp hf
    refine (P.isPrime.mem_or_mem (e (x := a*b) ?_)).elim na nb
    change inc c (a*b)*inc c r ∈ idealOf h * idealOf h.flip
    have t := mul_mem_mul (I := idealOf h) (J := idealOf h.flip)
      (show inc c a*u.val ∈ idealOf h from ha)
      (show inc c b*↑u⁻¹ ∈ idealOf h.flip from hb)
    rw [mul_mul_mul_comm,Units.mul_inv,mul_one,← map_mul] at t
    rw [mul_comm (inc c (a*b)),← Algebra.smul_def]
    exact (idealOf h * idealOf h.flip).val.smul_mem r t

def bundleIdeal (h : DualFrames c L D) : (FI c)ˣ :=
  Units.mkOfMulEqOne _ _ (invertible h)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.local_recovery
#print axioms ThetaSquare.Quintic.invertible
