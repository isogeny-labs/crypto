import Sheaf
import Representatives

/-!
A fractional ideal is measured by clearing a denominator and multiplying
the resulting integral ideal by its conjugate. The polynomial generator
of this product determines its finite degree.
-/
noncomputable section
open Polynomial QuadraticAlgebra WithZero
open scoped nonZeroDivisors
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

abbrev sp (a : R c) := Ideal.span ({a} : Set (R c))

def NormData (A : Ideal (R c)) (f : K[X]) :=
  f ≠ 0 ∧ A * Ideal.map (sigma c) A = sp c (i c f)

theorem multiplyNorm {A B : Ideal (R c)} {f g : K[X]}
    (h : NormData c A f) (k : NormData c B g) :
    NormData c (A*B) (f*g) := by
  refine ⟨mul_ne_zero h.1 k.1,?_⟩
  rw [Ideal.map_mul,mul_mul_mul_comm,h.2,k.2,map_mul]
  exact Ideal.span_singleton_mul_span_singleton _ _

theorem principalNorm {a : R c} (h : a ≠ 0) :
    NormData c (sp c a) a.norm := by
  refine ⟨mt (norm_zero_iff c a).mp h,?_⟩
  rw [sp,Ideal.map_span,Set.image_singleton,Ideal.span_singleton_mul_span_singleton,
    i,algebraMap_norm_eq_mul_star]
  rfl

theorem normDegree {A : Ideal (R c)} {f g : K[X]} (h : NormData c A f)
    (k : NormData c A g) : f.natDegree = g.natDegree := by
  have e := h.2.symm.trans k.2
  have dv (a b : K[X]) (he : sp c (i c a) = sp c (i c b)) : a ∣ b := by
    apply (algebraMap_dvd_iff_dvd (a := c.f) (b := 0)).mp
    apply Ideal.mem_span_singleton.mp
    rw [show Ideal.span {algebraMap K[X] (R c) a} = sp c (i c b) from he]
    exact Ideal.subset_span (by simp)
  exact le_antisymm (natDegree_le_of_dvd (dv f g e) k.1)
    (natDegree_le_of_dvd (dv g f e.symm) h.1)

def Measured (M : FI c) (n : ℤ) : Prop :=
  ∃ (a : R c) (A : Ideal (R c)) (f : K[X]), a ≠ 0 ∧
    (↑(sp c a) : FI c) * M = ↑A ∧ NormData c A f ∧
    n = (f.natDegree : ℤ) - a.norm.natDegree

theorem integralMeasure {A : Ideal (R c)} {f : K[X]} (h : NormData c A f) :
    Measured c (↑A) f.natDegree :=
  ⟨1,A,f,one_ne_zero,by simp [sp],h,by simp⟩

theorem measureMul {M N : FI c} {n m : ℤ} (h : Measured c M n)
    (k : Measured c N m) : Measured c (M*N) (n+m) := by
  obtain ⟨a,A,f,ha,hA,hf,rfl⟩ := h
  obtain ⟨b,B,g,hb,hB,hg,rfl⟩ := k
  refine ⟨a*b,A*B,f*g,mul_ne_zero ha hb,?_,multiplyNorm c hf hg,?_⟩
  · rw [FractionalIdeal.coeIdeal_mul,← hA,← hB,mul_mul_mul_comm,
        ← FractionalIdeal.coeIdeal_mul,sp,sp,Ideal.span_singleton_mul_span_singleton]
  · rw [natDegree_mul hf.1 hg.1,map_mul,natDegree_mul (principalNorm c ha).1 (principalNorm c hb).1]
    omega

theorem measure_unique {M : FI c} {n m : ℤ} (h : Measured c M n)
    (k : Measured c M m) : n = m := by
  obtain ⟨a,A,f,ha,hA,hf,rfl⟩ := h
  obtain ⟨b,B,g,hb,hB,hg,rfl⟩ := k
  have eq : sp c b * A = sp c a * B := by
    apply (FractionalIdeal.coeIdeal_injective (K := FF c))
    dsimp only
    rw [FractionalIdeal.coeIdeal_mul,FractionalIdeal.coeIdeal_mul,← hA,← hB,mul_left_comm]
  have e := multiplyNorm c (principalNorm c hb) hf
  rw [eq] at e
  have d := normDegree c e (multiplyNorm c (principalNorm c ha) hg)
  rw [natDegree_mul (principalNorm c hb).1 hf.1,natDegree_mul (principalNorm c ha).1 hg.1] at d
  omega


open FractionalIdeal

theorem principal_measure (z : (FF c)ˣ) :
    ∃ d, Measured c (spanSingleton (R c)⁰ (z : FF c)) d ∧
      atInfinity c z = exp d := by
  obtain ⟨a,b,hb,e⟩ := IsFractionRing.div_surjective (R c) (z : FF c)
  replace e := e.symm
  have ha : a ≠ 0 := by
    intro h
    apply z.ne_zero
    rw [h,map_zero,zero_div] at e; exact e
  have hb' : b ≠ 0 := mem_nonZeroDivisors_iff_ne_zero.mp hb
  have hn : inc c b ≠ 0 := IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors hb
  refine ⟨(a.norm.natDegree : ℤ) - b.norm.natDegree,
    ⟨b,sp c a,a.norm,hb',?_,principalNorm c ha,rfl⟩,?_⟩
  · rw [sp,sp,coeIdeal_span_singleton,coeIdeal_span_singleton,← map_mul]
    exact congrArg _ ((mul_comm _ _).trans ((eq_div_iff hn).mp e))
  · rw [e,Valuation.map_div,exp_sub]
    change atInfinity c (inc c a) / atInfinity c (inc c b) = _
    rw [atInfinity_inc,atInfinity_inc,size,size,ite_eq_right ha,ite_eq_right hb']

variable [CharZero K]

theorem pointNorm (p : Points c) : NormData c (I c p) (base c p) :=
  ⟨base_ne c p,by rw [map_I,pair_prod]⟩

variable [IsAlgClosed K]

theorem measure_exists (M : (FI c)ˣ) : ∃ n, Measured c M.val n := by
  let d : R c := M.val.den
  have hd : d ≠ 0 := mem_nonZeroDivisors_iff_ne_zero.mp M.val.den.property
  have hn : M.val.num ≠ 0 := mem_nonZeroDivisors_iff_ne_zero.mp
    (ClassGroup.integralRep_mem_nonZeroDivisors M.ne_zero)
  obtain ⟨p,q,z,w,hz,hw,e⟩ := integralPair c _ hn
  have en : ↑(sp c d) * M.val = (M.val.num : FI c) := by
    rw [sp,coeIdeal_span_singleton]
    exact den_mul_self_eq_num' (R c)⁰ (FF c) M
  refine ⟨_,z*d,sp c w * (I c p * I c q),_,mul_ne_zero hz hd,?_,
    multiplyNorm c (principalNorm c hw) (multiplyNorm c (pointNorm c p) (pointNorm c q)),rfl⟩
  change (↑(sp c (z*d)) : FI c) * M.val = ↑(Ideal.span {w} * (I c p * I c q))
  rw [← e,coeIdeal_mul,← en,← mul_assoc,← coeIdeal_mul]
  rw [sp,sp,Ideal.span_singleton_mul_span_singleton]

def finiteDegree (M : (FI c)ˣ) : ℤ := (measure_exists c M).choose

theorem degree_spec (M : (FI c)ˣ) :
    Measured c M.val (finiteDegree c M) := (measure_exists c M).choose_spec

theorem degree_mul (M N : (FI c)ˣ) :
    finiteDegree c (M*N) = finiteDegree c M + finiteDegree c N :=
  measure_unique c (degree_spec c _) (measureMul c (degree_spec c M) (degree_spec c N))

theorem degree_principal (z : (FF c)ˣ) :
    atInfinity c z = exp (finiteDegree c (toPrincipalIdeal (R c) (FF c) z)) := by
  obtain ⟨d,hd,he⟩ := principal_measure c z
  have m := degree_spec c (toPrincipalIdeal (R c) (FF c) z)
  rw [coe_toPrincipalIdeal] at m
  rw [he,measure_unique c hd m]

/-- Line data on the affine open together with the allowed pole at W. -/
abbrev Patch := Additive (FI c)ˣ × ℤ

def classify : Patch c →+ Pic c × ℤ where
  toFun x := (Additive.ofMul (ClassGroup.mk (FF c) x.1.toMul),x.2 - finiteDegree c x.1.toMul)
  map_zero' := by
    have h := degree_mul c 1 1
    rw [one_mul] at h
    change (Additive.ofMul (ClassGroup.mk (FF c) 1), (0 : ℤ) - finiteDegree c 1) = (0,0)
    rw [map_one]
    exact Prod.ext rfl (by simp; omega)
  map_add' x y := by
    apply Prod.ext
    · exact congrArg Additive.ofMul (map_mul (ClassGroup.mk (FF c)) x.1.toMul y.1.toMul)
    · change x.2 + y.2 - finiteDegree c (x.1.toMul*y.1.toMul) =
        (x.2 - finiteDegree c x.1.toMul) + (y.2 - finiteDegree c y.1.toMul)
      rw [degree_mul]
      omega

theorem classify_surjective : Function.Surjective (classify c) := by
  rintro ⟨x,n⟩
  obtain ⟨p,q,h⟩ := covers c (-x)
  let M := U c p * U c q
  refine ⟨(Additive.ofMul M,n + finiteDegree c M),Prod.ext ?_ (add_sub_cancel_right _ _)⟩
  change Additive.ofMul (ClassGroup.mk (FF c) (U c p * U c q)) = x
  rw [map_mul]
  rw [abel_U,abel_U,← neg_add,neg_inj] at h
  exact h

def RationalChange (x y : Patch c) : Prop :=
  ∃ z : (FF c)ˣ, x.1.toMul * toPrincipalIdeal (R c) (FF c) z = y.1.toMul ∧
    atInfinity c z = exp (y.2-x.2)

theorem class_iff (x y : Patch c) : classify c x = classify c y ↔ RationalChange c x y := by
  rw [Prod.ext_iff]
  change ClassGroup.mk (FF c) x.1.toMul = ClassGroup.mk (FF c) y.1.toMul ∧
    x.2 - finiteDegree c x.1.toMul = y.2 - finiteDegree c y.1.toMul ↔ _
  rw [ClassGroup.mk_eq_mk]
  constructor
  · rintro ⟨⟨z,e⟩,d⟩
    refine ⟨z,e,?_⟩
    rw [degree_principal]
    rw [← e,degree_mul] at d
    change x.2 - finiteDegree c x.1.toMul = y.2 - (finiteDegree c x.1.toMul + finiteDegree c (toPrincipalIdeal (R c) (FF c) z)) at d
    congr 1
    omega
  · rintro ⟨z,e,h⟩
    refine ⟨⟨z,e⟩,?_⟩
    rw [degree_principal, exp_inj] at h
    rw [← e,degree_mul,h]
    omega

def completePic :=
  QuotientAddGroup.quotientKerEquivOfSurjective (classify c) (classify_surjective c)

theorem pointDegree (p : Points c) :
    finiteDegree c (U c p) = (base c p).natDegree := by
  have h := degree_spec c (U c p)
  rw [val_U] at h
  exact measure_unique c h (integralMeasure c (pointNorm c p))

end ThetaSquare.Quintic

#print axioms ThetaSquare.Quintic.class_iff
#print axioms ThetaSquare.Quintic.completePic
