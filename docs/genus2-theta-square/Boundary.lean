import Generators

/-! The reciprocal chart contains exactly one additional prime. Its local
ring in the common fraction field is the valuation ring at infinity. -/
noncomputable section
open Polynomial QuadraticAlgebra WithZero ThetaSquare.Chart
open scoped nonZeroDivisors
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

abbrev SecondPlace := PrimeSpectrum (second c)

theorem overZero (P : SecondPlace c) (h : uChart c ∈ P.asIdeal) :
    vChart c ∈ P.asIdeal := by
  have e : X ∣ reflect 6 c.f := by
    rw [X_dvd_iff,coeff_reflect,revAt_le (by decide : 0 ≤ 6)]
    exact coeff_eq_zero_of_natDegree_lt (by rw [c.quintic]; decide)
  obtain ⟨a,ha⟩ := e
  apply P.isPrime.mem_of_pow_mem 2
  rw [chart_square,ha,map_mul,polyChart_X]
  exact Ideal.mul_mem_right _ _ h

theorem residue (P : SecondPlace c) (h : uChart c ∈ P.asIdeal) (a b : K[X]) :
    polyChart c a + polyChart c b * vChart c ∈ P.asIdeal ↔ a.coeff 0 = 0 := by
  have hb : polyChart c b * vChart c ∈ P.asIdeal := Ideal.mul_mem_left _ _ (overZero c P h)
  have hd : polyChart c a.divX * uChart c ∈ P.asIdeal := Ideal.mul_mem_left _ _ h
  have t := congrArg (polyChart c) (divX_mul_X_add a)
  rw [map_add,map_mul,polyChart_X,polyChart_C] at t
  rw [← t]
  constructor
  · intro e
    have ha : scalarChart c (a.coeff 0) ∈ P.asIdeal := by
      have k := P.asIdeal.sub_mem (P.asIdeal.sub_mem e hb) hd
      simpa using k
    by_contra hn
    have u := (isUnit_iff_ne_zero.mpr hn).map (scalarChart c)
    obtain ⟨v,hv⟩ := u.exists_right_inv
    exact P.isPrime.one_notMem (hv ▸ Ideal.mul_mem_right v _ ha)
  · intro h0
    rw [h0,map_zero,add_zero]
    exact P.asIdeal.add_mem hd hb

theorem uniqueBoundary (P Q : SecondPlace c) (hp : uChart c ∈ P.asIdeal)
    (hq : uChart c ∈ Q.asIdeal) : P = Q := by
  apply PrimeSpectrum.ext
  ext f
  obtain ⟨a,b,rfl⟩ := normalForm c f
  rw [residue c P hp,residue c Q hq]

abbrev atWring := (atInfinity c).valuationSubring.toSubring

theorem atWmem (f : second c) : algebraMap (second c) (FF c) f ∈ atWring c :=
  f.property.2

noncomputable instance atWlocal : IsLocalRing (atWring c) :=
  (atInfinity c).valuationSubring.isLocalRing

def infinityPrime : SecondPlace c := center (second c) (atWring c) (atWmem c)

theorem infinity_overZero : uChart c ∈ (infinityPrime c).asIdeal := by
  by_contra h
  have t := ((center_avoids (atWring c) (atWmem c) _).mp h).2
  change atInfinity c (recip c)⁻¹ ≤ 1 at t
  rw [recip,inv_inv,xcoord,x_size,← exp_zero,exp_le_exp] at t
  exact (by decide : ¬ (2:ℤ) ≤ 0) t

theorem normalize (b : R c) (hb : b ≠ 0) :
    atInfinity c (inc c (b*b) * recip c ^ b.norm.natDegree) = 1 := by
  rw [map_mul (inc c),map_mul,map_mul,atInfinity_inc,size,ite_eq_right hb,
    map_pow,recip_size,← exp_nsmul,← exp_add,← exp_add,← exp_zero]
  congr 1
  rw [nsmul_eq_mul]
  ring

theorem infinity_ring : localRing (FF c) (infinityPrime c) = atWring c := by
  apply realizes (atWring c) (atWmem c)
  intro z hz
  obtain ⟨a,b,hb,h⟩ := IsFractionRing.div_surjective (R c) z
  have nb : inc c b ≠ 0 := IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors hb
  let n := b.norm.natDegree
  let d := inc c (b*b) * recip c ^ n
  have nd : atInfinity c d = 1 := normalize c b (mem_nonZeroDivisors_iff_ne_zero.mp hb)
  have d0 : d ≠ 0 := ((atInfinity c).ne_zero_iff).mp (by rw [nd]; exact one_ne_zero)
  have dm : d ∈ second c := (second_iff c _).mpr ⟨⟨n,b*b,rfl⟩,nd.le⟩
  have zm : z*d ∈ second c := by
    apply (second_iff c _).mpr
    constructor
    · refine ⟨n,a*b,?_⟩
      change inc c a / inc c b = z at h
      unfold d
      rw [← h,map_mul,map_mul,← mul_assoc,← mul_assoc,div_mul_cancel₀ _ nb]
    · rw [map_mul,nd,mul_one]; exact hz
  refine ⟨⟨_,zm⟩,⟨_,dm⟩,⟨d0,?_⟩,(mul_div_cancel_right₀ _ d0).symm⟩
  change atInfinity c d⁻¹ ≤ 1
  rw [map_inv₀,nd,inv_one]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.uniqueBoundary
#print axioms ThetaSquare.Quintic.infinity_ring
