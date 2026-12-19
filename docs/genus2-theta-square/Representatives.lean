import Pairs
import Mathlib.FieldTheory.IsAlgClosed.Basic

/-!
Two-point representatives for the entire affine ideal class group.
Strip the common polynomial content, write the remaining ideal as
(a, Y+v), and replace v by its remainder modulo a. The other factor
of v² − f has smaller degree once deg a exceeds two. Smoothness gives
the product formula even when the two factors have a common root.
-/

noncomputable section
open Polynomial QuadraticAlgebra Submodule.IsPrincipal
namespace ThetaSquare.Quintic

variable {K : Type} [Field K] (c : Model K)

def graph (a v : K[X]) := Ideal.span ({i c a, Y c + i c v} : Set (R c))

def content (A : Ideal (R c)) : Ideal K[X] where
  carrier := {b | ∃ z ∈ A, z.im = b}
  zero_mem' := ⟨0,A.zero_mem,rfl⟩
  add_mem' := by
    rintro _ _ ⟨z,hz,rfl⟩ ⟨w,hw,rfl⟩
    exact ⟨_, A.add_mem hz hw, rfl⟩
  smul_mem' := by
    rintro a _ ⟨z,hz,rfl⟩
    exact ⟨_, A.mul_mem_left (i c a) hz, by simp [i]⟩

def strip (A : Ideal (R c)) (d : K[X]) : Ideal (R c) where
  carrier := {z | i c d * z ∈ A}
  zero_mem' := by simp
  add_mem' := by
    intro x y h k
    change i c d * (x+y) ∈ A
    exact (mul_add (i c d) x y).symm ▸ A.add_mem h k
  smul_mem' := by
    intro a x hx
    change i c d * (a*x) ∈ A
    rw [mul_left_comm]
    exact A.mul_mem_left a hx

theorem primitive (A : Ideal (R c)) (ha : A ≠ 0) :
    ∃ (d : K[X]) (B : Ideal (R c)) (v : K[X]),
      d ≠ 0 ∧ A = Ideal.span {i c d} * B ∧ Y c + i c v ∈ B := by
  let d := generator (content c A)
  have dvd (z : R c) (hz : z ∈ A) : i c d ∣ z := by
    apply algebraMap_dvd_iff.mpr
    constructor
    · exact (mem_iff_generator_dvd _).mp ⟨_, A.mul_mem_left (Y c) hz, by simp [Y]⟩
    · exact (mem_iff_generator_dvd _).mp ⟨z,hz,rfl⟩
  have hd : d ≠ 0 := by
    intro h
    apply ha
    apply le_antisymm _ bot_le
    intro z hz
    have he := dvd z hz
    rw [h,map_zero,zero_dvd_iff] at he
    exact he
  obtain ⟨z,hz,hzi⟩ := (show ∃ z ∈ A, z.im = d from generator_mem (content c A))
  obtain ⟨r,hr⟩ := dvd z hz
  have hi : r.im = 1 := by
    rw [hr] at hzi
    simp [i] at hzi
    exact mul_left_cancel₀ hd (hzi.trans (mul_one d).symm)
  refine ⟨d,strip c A d,r.re,hd,?_,?_⟩
  · ext z
    rw [Ideal.mem_span_singleton_mul]
    constructor
    · intro h
      obtain ⟨t,ht⟩ := dvd z h
      exact ⟨t,show i c d * t ∈ A by rwa [← ht],ht.symm⟩
    · rintro ⟨t,ht,rfl⟩
      exact ht
  · rw [show Y c + i c r.re = r by ext <;> simp [Y,i,hi]]
    change i c d * r ∈ A
    rwa [← hr]

theorem normal (A : Ideal (R c)) (ha : A ≠ 0) :
    ∃ d a v : K[X], d ≠ 0 ∧ a ≠ 0 ∧ a ∣ v^2 - c.f ∧
      A = Ideal.span {i c d} * graph c a v := by
  obtain ⟨d,B,v,hd,eq,hv⟩ := primitive c A ha
  let a := generator (Ideal.comap (i c) B)
  have test (r : K[X]) : i c r ∈ B ↔ a ∣ r :=
    mem_iff_generator_dvd (Ideal.comap (i c) B)
  have e : B = graph c a v := by
    apply le_antisymm
    · intro z hz
      have he : z - i c z.im * (Y c + i c v) = i c (z.re - z.im*v) := by
        ext <;> simp [Y,i]
      have t := B.sub_mem hz (B.mul_mem_left (i c z.im) hv)
      rw [he] at t
      obtain ⟨b,hb⟩ := (test _).mp t
      have hx : i c a ∈ graph c a v := Ideal.subset_span (by simp)
      have hy : Y c + i c v ∈ graph c a v := Ideal.subset_span (by simp)
      rw [hb,map_mul] at he
      rw [eq_add_of_sub_eq he]
      exact (graph c a v).add_mem ((graph c a v).mul_mem_right _ hx)
        ((graph c a v).mul_mem_left _ hy)
    · apply Ideal.span_le.mpr
      exact Set.insert_subset ((test a).mpr dvd_rfl) (Set.singleton_subset_iff.mpr hv)
  have dv : a ∣ v^2 - c.f := by
    apply (test _).mp
    rw [show i c (v^2 - c.f) = (i c v - Y c) * (Y c + i c v) by
      ext1 <;> simp [Y,i,pow_two]; ring]
    exact B.mul_mem_left _ hv
  refine ⟨d,a,v,hd,?_,dv,by rw [eq,e]⟩
  intro h
  rw [h,zero_dvd_iff,sub_eq_zero] at dv
  have hn := c.quintic
  rw [← dv,natDegree_pow] at hn
  omega

theorem leftMem (a v : K[X]) : i c a ∈ graph c a v := Ideal.subset_span (by simp)
theorem rightMem (a v : K[X]) : Y c + i c v ∈ graph c a v := Ideal.subset_span (by simp)

theorem graph_le (a v : K[X]) (M : Ideal (R c)) (h : i c a ∈ M)
    (k : Y c + i c v ∈ M) : graph c a v ≤ M :=
  Ideal.span_le.mpr (Set.insert_subset h (Set.singleton_subset_iff.mpr k))

theorem graph_change (a v t : K[X]) (h : a ∣ v-t) : graph c a v = graph c a t := by
  have aux (x y : K[X]) (hxy : a ∣ x-y) : graph c a x ≤ graph c a y := by
    obtain ⟨k,hk⟩ := hxy
    apply graph_le _ _ _ _ (leftMem _ _ _)
    rw [eq_add_of_sub_eq hk,map_add,map_mul,add_left_comm]
    exact (graph c a y).add_mem ((graph c a y).mul_mem_right _ (leftMem _ _ _)) (rightMem _ _ _)
  exact le_antisymm (aux v t h) (aux t v (by rwa [← dvd_neg, neg_sub]))

variable [IsAlgClosed K]

theorem noBase (M : Ideal K[X]) (a b v : K[X]) (ha : a ∈ M) (hb : b ∈ M)
    (hv : v ∈ M) (dv : a*b ∣ v^2-c.f) : (1 : K[X]) ∈ M := by
  by_contra h
  have hn : (generator M).degree ≠ 0 := by
    intro e
    have he := Polynomial.isUnit_iff_degree_eq_zero.mpr e
    exact h ((mem_iff_generator_dvd M).mpr (he.dvd))
  obtain ⟨x,hx⟩ := IsAlgClosed.exists_root (generator M) hn
  have van (w : K[X]) (hw : w ∈ M) : w.eval x = 0 := by
    obtain ⟨k,hk⟩ := (mem_iff_generator_dvd M).mp hw
    rw [hk, eval_mul, show (generator M).eval x = 0 from hx,zero_mul]
  obtain ⟨d,hd⟩ := dv
  have eq : c.f = v^2 - a*b*d := by linear_combination -hd
  have zz := c.simple x (by rw [eq]; simp [van a ha,van v hv])
  rw [eq,pow_two] at zz
  simp [derivative_mul,van a ha,van b hb,van v hv] at zz

variable [CharZero K]

theorem graph_mul (a b v : K[X]) (dv : a*b ∣ v^2 - c.f) :
    graph c a v * graph c b v = graph c (a*b) v := by
  let w := Y c + i c v
  let M := graph c a v * graph c b v
  have ab : i c (a*b) ∈ M := by
    rw [map_mul]
    exact Ideal.mul_mem_mul (leftMem _ _ _) (leftMem _ _ _)
  have aw : i c a * w ∈ M := Ideal.mul_mem_mul (leftMem _ _ _) (rightMem _ _ _)
  have bw : i c b * w ∈ M := by
    rw [mul_comm]
    exact Ideal.mul_mem_mul (rightMem _ _ _) (leftMem _ _ _)
  have ww : w*w ∈ M := Ideal.mul_mem_mul (rightMem _ _ _) (rightMem _ _ _)
  have vw : i c v * w ∈ M := by
    have ht : i c (v^2-c.f) ∈ M := by
      obtain ⟨k,hk⟩ := dv
      rw [hk,map_mul]
      exact M.mul_mem_right _ ab
    have he : w*w + i c (v^2-c.f) = i c (C 2) * (i c v * w) := by
      unfold w
      have yy : Y c * Y c = i c c.f := by simp [Y,omega_mul_omega_eq_algebraMap,i]
      rw [map_ofNat,map_ofNat,map_sub,map_pow]
      linear_combination yy
    have hg := M.add_mem ww ht
    rw [he] at hg
    have hl := M.mul_mem_left (i c (C (2:K)⁻¹)) hg
    rw [← mul_assoc,← map_mul,← map_mul,inv_mul_cancel₀ (by norm_num),map_one,map_one,one_mul] at hl
    exact hl
  let T : Ideal K[X] :=
    { carrier := {r | i c r * w ∈ M}
      zero_mem' := by simp
      add_mem' := by
        intro x y hx hy
        change i c (x+y)*w ∈ M
        rw [map_add,add_mul]
        exact M.add_mem hx hy
      smul_mem' := by
        intro x y hy
        change i c (x*y)*w ∈ M
        rw [map_mul,mul_assoc]
        exact M.mul_mem_left _ hy }
  have hw : i c 1 * w ∈ M := noBase c T a b v aw bw vw dv
  rw [map_one,one_mul] at hw
  apply le_antisymm _ (graph_le c _ _ M ab hw)
  unfold M graph
  rw [Ideal.span_pair_mul_span_pair]
  apply Ideal.span_le.mpr
  intro z hz
  have x := leftMem c (a*b) v
  have y := rightMem c (a*b) v
  simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at hz
  rcases hz with rfl|rfl|rfl|rfl
  · rw [map_mul] at x; exact x
  · exact (graph c (a*b) v).mul_mem_left _ y
  · exact (graph c (a*b) v).mul_mem_right _ y
  · exact (graph c (a*b) v).mul_mem_left _ y

omit [IsAlgClosed K] [CharZero K] in
theorem unitGraph (a v : K[X]) (ha : a ≠ 0) (hd : a.natDegree = 0) :
    graph c a v = 1 := by
  have hu := Polynomial.isUnit_iff_degree_eq_zero.mpr (by rw [degree_eq_natDegree ha,hd]; simp)
  rw [Ideal.one_eq_top, Ideal.eq_top_iff_one]
  exact ((Ideal.span_singleton_le_iff_mem _).mpr (leftMem c a v))
    (Ideal.mem_span_singleton.mpr (hu.map (i c)).dvd)

omit [IsAlgClosed K] [CharZero K] in
theorem rootGraph (a : K) (v : K[X]) (hd : X - C a ∣ v^2-c.f) :
    ∃ p : Points c, graph c (X-C a) v = I c p := by
  have e := dvd_iff_isRoot.mp hd
  simp [IsRoot,sub_eq_zero] at e
  refine ⟨some ⟨(a,-v.eval a),by simpa using e⟩,?_⟩
  rw [graph_change c (X-C a) v (C (v.eval a)) (dvd_iff_isRoot.mpr (by simp [IsRoot]))]
  simp [graph, I,pointIdeal]

omit [CharZero K] in
theorem splitRoot (a : K[X]) (ha : a ≠ 0) (hd : a.natDegree ≠ 0) :
    ∃ (x : K) (b : K[X]), a = (X - C x)*b ∧ b ≠ 0 ∧ a.natDegree = 1+b.natDegree := by
  obtain ⟨x,hx⟩ := IsAlgClosed.exists_root a (by rw [degree_eq_natDegree ha]; simpa using hd)
  obtain ⟨b,e⟩ := dvd_iff_isRoot.mpr hx
  have hb : b ≠ 0 := by intro h; rw [h,mul_zero] at e; exact ha e
  exact ⟨x,b,e,hb,by rw [e,natDegree_mul (X_sub_C_ne_zero _) hb,natDegree_X_sub_C]⟩

theorem oneGraph (a v : K[X]) (ha : a ≠ 0) (hd : a.natDegree ≤ 1)
    (dv : a ∣ v^2 - c.f) : ∃ p : Points c, graph c a v = I c p := by
  by_cases h : a.natDegree = 0
  · exact ⟨none, unitGraph c a v ha h⟩
  obtain ⟨x,b,eq,hb,ed⟩ := splitRoot a ha h
  rw [eq] at dv ⊢
  rw [← graph_mul c _ _ _ dv, unitGraph c b v hb (by omega),mul_one]
  exact rootGraph c x v (dvd_of_mul_right_dvd dv)

def PairRep (A : Ideal (R c)) :=
  ∃ (p q : Points c) (z w : R c), z ≠ 0 ∧ w ≠ 0 ∧
    Ideal.span {z} * A = Ideal.span {w} * (I c p * I c q)

omit [IsAlgClosed K] [CharZero K] in
theorem pairRep (p q : Points c) : PairRep c (I c p * I c q) :=
  ⟨p,q,1,1,one_ne_zero,one_ne_zero,rfl⟩

theorem twoGraph (a v : K[X]) (ha : a ≠ 0) (hd : a.natDegree ≤ 2)
    (dv : a ∣ v^2 - c.f) : PairRep c (graph c a v) := by
  by_cases h : a.natDegree ≤ 1
  · obtain ⟨p,e⟩ := oneGraph c a v ha h dv
    simpa only [e,I,mul_one] using pairRep c p none
  obtain ⟨x,b,eq,hb,ed⟩ := splitRoot a ha (by omega)
  rw [eq] at dv ⊢
  obtain ⟨p,hp⟩ := rootGraph c x v (dvd_of_mul_right_dvd dv)
  obtain ⟨q,hq⟩ := oneGraph c b v hb (by omega) (dvd_of_mul_left_dvd dv)
  rw [← graph_mul c _ _ _ dv,hp,hq]
  exact pairRep c p q

omit [IsAlgClosed K] [CharZero K] in
theorem i_ne {a : K[X]} (ha : a ≠ 0) : i c a ≠ 0 :=
  fun h => ha (congrArg QuadraticAlgebra.re h)

omit [IsAlgClosed K] in
theorem complement {A B : Ideal (R c)} {y : R c}
    (hy : y ≠ 0) (e : A * B = Ideal.span {y}) (rep : PairRep c B) : PairRep c A := by
  obtain ⟨p,q,z,w,hz,hw,eq⟩ := rep
  let m := i c (base c p * base c q)
  have hm : m ≠ 0 := i_ne c (mul_ne_zero (base_ne c p) (base_ne c q))
  have he : Ideal.span {m} = I c p * I c q * (I c (bar c p) * I c (bar c q)) := by
    rw [mul_mul_mul_comm,pair_prod,pair_prod,Ideal.span_singleton_mul_span_singleton]
    unfold m
    rw [map_mul]
  refine ⟨bar c p,bar c q,w*m,z*y,mul_ne_zero hw hm,mul_ne_zero hz hy,?_⟩
  rw [← Ideal.span_singleton_mul_span_singleton, ← Ideal.span_singleton_mul_span_singleton,
    he, ← e]
  calc
    _ = (Ideal.span {w} * (I c p * I c q)) * A * (I c (bar c p)*I c (bar c q)) := by ac_rfl
    _ = _ := by rw [← eq]; ac_rfl

omit [IsAlgClosed K] [CharZero K] in
theorem normGraph (v : K[X]) :
    graph c (v^2-c.f) v = Ideal.span {Y c + i c v} := by
  apply le_antisymm
  · apply graph_le
    · apply Ideal.mem_span_singleton.mpr
      exact ⟨i c v - Y c, by ext1 <;> simp [i,Y,pow_two]; ring⟩
    · exact Ideal.subset_span (by simp)
  · exact (Ideal.span_singleton_le_iff_mem _).mpr (rightMem _ _ _)

theorem reduceGraph (a v : K[X]) (ha : a ≠ 0) (dv : a ∣ v^2-c.f) :
    PairRep c (graph c a v) := by
  by_cases small : a.natDegree ≤ 2
  · exact twoGraph c a v ha small dv
  let r := v % a
  have hr : r.natDegree < a.natDegree := natDegree_mod_lt _ (by omega)
  have dif : a ∣ v - r := ⟨v/a, by
    have e := EuclideanDomain.mod_add_div v a
    exact sub_eq_of_eq_add (e.symm.trans (add_comm _ _))⟩
  have dr : a ∣ r^2-c.f := by
    convert dvd_sub dv (dvd_mul_of_dvd_left dif (v+r)) using 1
    ring
  obtain ⟨b,eq⟩ := dr
  have hb : b ≠ 0 := by
    intro h
    rw [h,mul_zero,sub_eq_zero] at eq
    have hn := c.quintic
    rw [← eq,natDegree_pow] at hn
    omega
  have smaller : b.natDegree < a.natDegree := by
    have he := natDegree_sub_le (r^2) c.f
    rw [eq,natDegree_mul ha hb,natDegree_pow,c.quintic] at he
    omega
  have e : graph c a r * graph c b r = Ideal.span {Y c + i c r} := by
    rw [graph_mul c a b r (dvd_of_eq eq.symm), ← eq,normGraph]
  have hy : Y c + i c r ≠ 0 := by
    intro h
    have h' := congrArg QuadraticAlgebra.im h
    simp [i,Y] at h'
  rw [graph_change c a v r dif]
  exact complement c hy e (reduceGraph b r hb (dvd_of_mul_left_dvd (dvd_of_eq eq.symm)))
termination_by a.natDegree

theorem integralPair (A : Ideal (R c)) (h : A ≠ 0) : PairRep c A := by
  obtain ⟨d,a,v,hd,ha,dv,e⟩ := normal c A h
  obtain ⟨p,q,z,w,hz,hw,eq⟩ := reduceGraph c a v ha dv
  refine ⟨p,q,z,i c d*w,hz,mul_ne_zero (i_ne c hd) hw,?_⟩
  rw [e, ← Ideal.span_singleton_mul_span_singleton, mul_left_comm,eq,mul_assoc]

open scoped nonZeroDivisors
open FractionalIdeal

private theorem integralUnit {S : Type} [CommRing S] [IsDomain S]
    (F : (FractionalIdeal S⁰ (FractionRing S))ˣ) :
    ∃ G : (FractionalIdeal S⁰ (FractionRing S))ˣ, G.val = ↑F.val.num ∧
      ClassGroup.mk (FractionRing S) G = ClassGroup.mk (FractionRing S) F := by
  obtain ⟨G,hG⟩ := FractionalIdeal.isUnit_num.mpr F.isUnit
  refine ⟨G,hG,?_⟩
  rw [eq_comm,ClassGroup.mk_eq_mk]
  have ne : algebraMap S (FractionRing S) F.val.den ≠ 0 :=
    IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors (SetLike.coe_mem _)
  refine ⟨Units.mk0 (algebraMap S _ F.val.den) ne, ?_⟩
  apply Units.ext
  rw [mul_comm,Units.val_mul,coe_toPrincipalIdeal,hG]
  exact FractionalIdeal.den_mul_self_eq_num' S⁰ (FractionRing S) F

theorem covers (x : Pic c) : ∃ p q, abel c p + abel c q = x := by
  suffices h : ∀ t : ClassGroup (R c), ∃ p q, ClassGroup.mk (FractionRing (R c))
      (U c p * U c q) = t by
    obtain ⟨p,q,hpq⟩ := h (-x).toMul
    refine ⟨p,q,?_⟩
    rw [abel_U,abel_U,← neg_add,← neg_neg x]
    exact congrArg Neg.neg (show Additive.ofMul _ + Additive.ofMul _ = -x by
      rw [map_mul] at hpq
      exact congrArg Additive.ofMul hpq)
  refine ClassGroup.induction (R := R c) (K := FractionRing (R c)) (P := fun t =>
    ∃ p q, ClassGroup.mk (FractionRing (R c)) (U c p * U c q) = t) ?_
  intro F
  let A := F.val.num
  have hA : A ≠ 0 := by
    exact mem_nonZeroDivisors_iff_ne_zero.mp (ClassGroup.integralRep_mem_nonZeroDivisors F.ne_zero)
  obtain ⟨p,q,z,w,hz,hw,eq⟩ := integralPair c A hA
  obtain ⟨G,hG,eg⟩ := integralUnit F
  refine ⟨p,q,?_⟩
  rw [← eg]
  have hu : (U c p * U c q).val = (↑(I c p * I c q) :
      FractionalIdeal (R c)⁰ (FractionRing (R c))) := by
    rw [Units.val_mul,val_U,val_U,coeIdeal_mul]
  exact (ClassGroup.mk_eq_mk_of_coe_ideal hu hG).mpr ⟨w,z,hw,hz,eq.symm⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.covers
