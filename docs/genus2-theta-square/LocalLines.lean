import Descent

noncomputable section
open FractionalIdeal WithZero
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

abbrev Fibers := Place c → FF c → Prop

/-- Local generators in the constant sheaf of rational functions. -/
def LocalLine (F : Fibers c) : Prop :=
  ∀ p : curve c, ∃ U : Set (curve c), IsOpen U ∧ p ∈ U ∧ ∃ u : (FF c)ˣ,
    ∀ q ∈ U, ∀ f, F q f ↔ germ c 0 q (f/u.val)

def dual (F : Fibers c) : Fibers c :=
  fun p g => ∀ f, F p f → germ c 0 p (f*g)

theorem reg_one (p : Place c) : germ c 0 p 1 := by
  cases p with
  | none => rw [atW]; simp
  | some P => exact (allAffine c 1 0 _).mpr ((mem_one_iff _).mpr ⟨1,map_one _⟩) P

theorem reg_product {p : Place c} {f g : FF c} (hf : germ c 0 p f)
    (hg : germ c 0 p g) : germ c 0 p (f*g) := by
  simpa only [zero_add] using product c 0 0 p hf hg

theorem reg_add (P : FinitePlace c) {f g : FF c} (hf : Reg c P f)
    (hg : Reg c P g) : Reg c P (f+g) := by
  change ¬ denom c 1 f ≤ P.asIdeal at hf
  change ¬ denom c 1 g ≤ P.asIdeal at hg
  obtain ⟨a,ha,na⟩ := Set.not_subset.mp hf
  obtain ⟨b,hb,nb⟩ := Set.not_subset.mp hg
  intro e
  refine (P.isPrime.mem_or_mem (e (x := a*b) ?_)).elim na nb
  change inc c (a*b)*(f+g) ∈ (1 : FI c)
  rw [map_mul,mul_add,mul_assoc,mul_assoc,mul_left_comm (inc c a) (inc c b) f,
    ← Algebra.smul_def,← Algebra.smul_def (R := R c) a (inc c b*g)]
  exact (1 : FI c).val.add_mem ((1 : FI c).val.smul_mem b ha)
    ((1 : FI c).val.smul_mem a hb)

variable {c} {F : Fibers c}

theorem LocalLine.dualLine (h : LocalLine c F) : LocalLine c (dual c F) := by
  intro p
  obtain ⟨U,op,hp,u,e⟩ := h p
  refine ⟨U,op,hp,u⁻¹,fun q hq g => ?_⟩
  rw [Units.val_inv_eq_inv_val,div_inv_eq_mul,mul_comm]
  constructor
  · exact fun t => t u.val ((e q hq _).mpr (by rw [div_self u.ne_zero]; exact reg_one c q))
  · intro t f hf
    have a := reg_product c ((e q hq _).mp hf) t
    rwa [← mul_assoc,div_mul_cancel₀ _ u.ne_zero] at a

theorem LocalLine.openTest (h : LocalLine c F) (f : FF c) :
    IsOpen {p : curve c | F p f} := by
  apply isOpen_iff_forall_mem_open.mpr
  intro p hp
  obtain ⟨U,op,t,u,e⟩ := h p
  exact ⟨U ∩ {q : curve c | germ c 0 q (f/u.val)},fun q hq => (e q hq.1 f).mpr hq.2,op.inter (locus c 0 (f/u.val)),
    t,(e p t f).mp hp⟩

def onAffine (h : LocalLine c F) : Lattice c where
  fiber P := {
    carrier := {f | F (some P) f}
    zero_mem' := by
      obtain ⟨_,_,t,u,e⟩ := h (some P)
      apply (e _ t 0).mpr
      rw [zero_div]
      exact (allAffine c 1 0 0).mpr (1 : FI c).val.zero_mem P
    add_mem' := by
      intro a b ha hb
      obtain ⟨_,_,t,u,e⟩ := h (some P)
      apply (e _ t _).mpr
      rw [add_div]
      exact reg_add c P ((e _ t _).mp ha) ((e _ t _).mp hb)
    smul_mem' := by
      intro a f hf
      obtain ⟨_,_,t,u,e⟩ := h (some P)
      apply (e _ t _).mpr
      rw [Algebra.smul_def,mul_div_assoc]
      exact reg_product c ((allAffine c 1 0 _).mpr ((mem_one_iff _).mpr ⟨a,rfl⟩) P)
        ((e _ t _).mp hf) }
  locus f := (h.openTest f).1
  stable P a f ha hf := by
    obtain ⟨_,_,t,u,e⟩ := h (some P)
    apply (e _ t _).mpr
    rw [mul_div_assoc]
    exact reg_product c ha ((e _ t _).mp hf)

theorem framesOf (h : LocalLine c F) : DualFrames c (onAffine h) (onAffine h.dualLine) where
  pair _ f _ hf hg := hg f hf
  frame P := by
    obtain ⟨_,_,t,u,e⟩ := h (some P)
    refine ⟨u,(e _ t _).mpr ?_,?_⟩
    · rw [div_self u.ne_zero]; exact reg_one c _
    · intro f hf
      rw [Units.val_inv_eq_inv_val,← div_eq_mul_inv]
      exact (e _ t f).mp hf


theorem patch_local (x : Patch c) : LocalLine c (germ c x) := by
  intro p
  obtain ⟨U,hp,u,e⟩ := trivialize c x p
  refine ⟨U,U.isOpen,hp,u,fun q hq f => ?_⟩
  rw [e q hq,mul_div_cancel₀ _ u.ne_zero]

theorem recover (h : LocalLine c F) : ∃ x : Patch c, F = germ c x := by
  obtain ⟨_,_,hw,u,e⟩ := h none
  refine ⟨(Additive.ofMul (bundleIdeal (framesOf h)),log (atInfinity c u)),?_⟩
  funext p f
  apply propext
  cases p with
  | some P => exact (local_recovery (framesOf h) P f).symm
  | none =>
    have n : atInfinity c u ≠ 0 := by simp
    rw [e _ hw,atW,atW,Valuation.map_div]
    change atInfinity c f / atInfinity c u ≤ exp (0:ℤ) ↔
      atInfinity c f ≤ exp (log (atInfinity c u))
    rw [exp_log n,exp_zero,div_le_iff₀ (pos_of_ne_zero n),one_mul]

theorem germ_injective : Function.Injective (germ c) := by
  intro x y e
  apply Prod.ext
  · apply Additive.toMul.injective
    apply Units.ext
    ext f
    rw [← allAffine c _ x.2,← allAffine c _ y.2]
    change (∀ P, germ c x (some P) f) ↔ ∀ P, germ c y (some P) f
    rw [e]
  · have t (n : ℤ) : n ≤ x.2 ↔ n ≤ y.2 := by
      have a := congrFun (congrFun e none) (parameter c ^ (-n))
      rw [eq_iff_iff,atW,atW,parameterPower,exp_le_exp,exp_le_exp] at a
      exact a
    exact le_antisymm ((t _).mp le_rfl) ((t _).mpr le_rfl)

def allLines : Patch c ≃ {F : Fibers c // LocalLine c F} :=
  Equiv.ofBijective (fun x => ⟨germ c x,patch_local x⟩)
    ⟨fun _ _ e => germ_injective (congrArg Subtype.val e), by
      rintro ⟨F,h⟩
      obtain ⟨x,rfl⟩ := recover h
      exact ⟨x,rfl⟩⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.allLines
