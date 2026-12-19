import Frames

noncomputable section
open FractionalIdeal WithZero TopologicalSpace CategoryTheory
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def Compatible (x y : Patch c) (u : (FF c)ˣ) :=
  ∀ p f, germ c x p f ↔ germ c y p (u.val*f)

theorem finite_change (x y : Patch c) (u : (FF c)ˣ) :
    x.1.toMul * toPrincipalIdeal (R c) (FF c) u = y.1.toMul ↔
    ∀ f : FF c, f ∈ x.1.toMul.val ↔ u.val*f ∈ y.1.toMul.val := by
  rw [← Units.val_inj,Units.val_mul,coe_toPrincipalIdeal,mul_comm,eq_comm,eq_spanSingleton_mul]
  constructor
  · rintro ⟨h,k⟩ f
    refine ⟨k f,fun e => ?_⟩
    obtain ⟨g,hg,t⟩ := h _ e
    exact mul_left_cancel₀ u.ne_zero t ▸ hg
  · intro h
    refine ⟨fun g hg => ⟨↑u⁻¹*g,(h _).mpr ?_,by simp⟩,fun f => (h f).mp⟩
    simpa using hg

theorem parameterPower (n : ℤ) : atInfinity c (parameter c ^ (-n)) = exp n := by
  rw [map_zpow₀,parameter_size]
  simp

theorem compatible_iff (x y : Patch c) (u : (FF c)ˣ) :
    Compatible c x y u ↔
      x.1.toMul * toPrincipalIdeal (R c) (FF c) u = y.1.toMul ∧
      atInfinity c u = exp (y.2-x.2) := by
  rw [finite_change]
  constructor
  · intro h
    constructor
    · intro f
      rw [← allAffine c _ x.2,← allAffine c _ y.2]
      exact forall_congr' fun P => h (some P) f
    · have a := h none (parameter c ^ (-x.2))
      have b := h none (↑u⁻¹ * parameter c ^ (-y.2))
      rw [atW,atW,map_mul,parameterPower] at a
      rw [atW,atW,← mul_assoc,Units.mul_inv,one_mul,map_mul,Units.val_inv_eq_inv_val,
        map_inv₀,parameterPower] at b
      have hp : 0 < atInfinity c u := pos_of_ne_zero (by simp)
      rw [inv_mul_le_iff₀ hp] at b
      rw [exp_sub,eq_div_iff (show exp x.2 ≠ 0 from exp_ne_zero)]
      exact le_antisymm (a.mp le_rfl) (b.mpr le_rfl)
  · rintro ⟨e,t⟩ p f
    cases p with
    | some P =>
      have d : denom c x.1.toMul.val f = denom c y.1.toMul.val (u.val*f) := by
        ext r
        change inc c r * f ∈ x.1.toMul.val ↔ inc c r * (u.val*f) ∈ y.1.toMul.val
        rw [e,mul_left_comm]
      change (¬ denom c _ f ≤ P.asIdeal) ↔ ¬ denom c _ _ ≤ P.asIdeal
      rw [d]
    | none =>
      rw [atW,atW,map_mul,t,exp_sub,div_mul_eq_mul_div,
        div_le_iff₀ (show 0 < exp x.2 from pos_of_ne_zero exp_ne_zero),
        mul_le_mul_iff_right₀ (show 0 < exp y.2 from pos_of_ne_zero exp_ne_zero)]

abbrev sectionsOn (x : Patch c) (U : Opens (curve c)) :=
  (divisorSheaf c x.1.toMul.val x.2).obj.obj (.op U)

def transport (x y : Patch c) (u : (FF c)ˣ) (U : Opens (curve c))
    (h : ∀ p ∈ U, ∀ f, germ c x p f ↔ germ c y p (u.val*f)) :
    sectionsOn c x U ≃ sectionsOn c y U where
  toFun s := ⟨fun p => u.val*s.val p,
    fun p q => congrArg (u.val * ·) (s.property.1 p q),
    fun p => (h p p.property _).mp (s.property.2 p)⟩
  invFun s := ⟨fun p => ↑u⁻¹*s.val p,
    fun p q => congrArg ((↑u⁻¹ : FF c) * ·) (s.property.1 p q), by
      intro p
      apply (h p p.property _).mpr
      rw [← mul_assoc,Units.mul_inv,one_mul]
      exact s.property.2 p⟩
  left_inv s := Subtype.ext (funext fun p => by simp)
  right_inv s := Subtype.ext (funext fun p => by simp)

def sheafIso (x y : Patch c) (h : RationalChange c x y) :
    (divisorSheaf c x.1.toMul.val x.2).obj ≅ (divisorSheaf c y.1.toMul.val y.2).obj :=
  NatIso.ofComponents (fun U => (transport c x y h.choose U.unop
    (fun p _ => (compatible_iff c x y h.choose).mpr h.choose_spec p)).toIso)
    (by intros; rfl)


theorem trivialize (x : Patch c) (p : curve c) :
    ∃ U : Opens (curve c), p ∈ U ∧ ∃ u : (FF c)ˣ,
      ∀ q ∈ U, ∀ f, germ c 0 q f ↔ germ c x q (u.val*f) := by
  obtain ⟨u,h,k⟩ := basisAt c x p
  refine ⟨⟨_,(locus c x u).inter (locus c (-x) (↑u⁻¹))⟩,⟨h,k⟩,u,?_⟩
  intro q hq f
  constructor
  · intro hf
    simpa only [add_zero] using product c x 0 q hq.1 hf
  · intro hf
    have t := product c (-x) x q hq.2 hf
    rw [neg_add_cancel,← mul_assoc,Units.inv_mul,one_mul] at t
    exact t

variable [CharZero K] [IsAlgClosed K]

theorem classification (x y : Patch c) : classify c x = classify c y ↔
    ∃ u, Compatible c x y u := by
  rw [class_iff]
  exact exists_congr fun u => (compatible_iff c x y u).symm

end ThetaSquare.Quintic

#print axioms ThetaSquare.Quintic.trivialize
#print axioms ThetaSquare.Quintic.sheafIso
#print axioms ThetaSquare.Quintic.classification
