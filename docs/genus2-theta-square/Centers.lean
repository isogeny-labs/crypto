import AffineFunctions

/-!
A local subring of the function field determines a center in an affine
spectrum. It equals the local ring there exactly when each of its
elements admits a presentation with a denominator invertible in the subring.
-/
noncomputable section
namespace ThetaSquare.Chart
variable {R : Type} [CommRing R] [IsDomain R]
variable {F : Type} [Field F]

def UnitAt (L : Subring F) (x : F) : Prop := x ≠ 0 ∧ x⁻¹ ∈ L

theorem unit_iff (L : Subring F) (x : L) : IsUnit x ↔ UnitAt L x.val := by
  rw [isUnit_iff_exists_inv]
  constructor
  · rintro ⟨y,h⟩
    have t : x.val*y.val = 1 := congrArg Subtype.val h
    exact ⟨left_ne_zero_of_mul_eq_one t,by rw [inv_eq_of_mul_eq_one_right t]; exact y.property⟩
  · rintro ⟨n,h⟩
    exact ⟨⟨_,h⟩,Subtype.ext (mul_inv_cancel₀ n)⟩

theorem UnitAt.pow {L : Subring F} {x : F} (h : UnitAt L x) (n : ℕ) :
    UnitAt L (x^n) := ⟨pow_ne_zero n h.1,by rw [← inv_pow]; exact L.pow_mem h.2 _⟩

theorem UnitAt.mul {L : Subring F} {x y : F} (h : UnitAt L x) (k : UnitAt L y) :
    UnitAt L (x*y) :=
  ⟨mul_ne_zero h.1 k.1,by rw [mul_inv]; exact L.mul_mem h.2 k.2⟩

variable (F) [Algebra R F] [IsFractionRing R F]

theorem isLocal (P : PrimeSpectrum R) : IsLocalRing (localRing F P) := by
  let : IsLocalRing (Localization P.asIdeal.primeCompl) :=
    inferInstanceAs (IsLocalRing (Localization.AtPrime P.asIdeal))
  exact IsLocalRing.of_surjective' (embed F P).rangeRestrict (embed F P).rangeRestrict_surjective

theorem base_mem (P : PrimeSpectrum R) (a : R) : algebraMap R F a ∈ localRing F P :=
  (regular_iff F P _).mpr ⟨a,1,P.isPrime.one_notMem,by rw [map_one,div_one]⟩

theorem avoids (P : PrimeSpectrum R) (a : R) :
    a ∉ P.asIdeal ↔ UnitAt (localRing F P) (algebraMap R F a) := by
  constructor
  · intro h
    exact ⟨denom_ne F P ⟨a,h⟩,(regular_iff F P _).mpr
      ⟨1,a,h,by rw [map_one,one_div]⟩⟩
  · rintro ⟨n,h⟩ e
    obtain ⟨b,d,hd,t⟩ := (regular_iff F P _).mp h
    have eq : d = a*b := by
      apply IsFractionRing.injective R F
      rw [map_mul,← (eq_div_iff (denom_ne F P ⟨d,hd⟩)).mp t,mul_inv_cancel_left₀ n]
    exact hd (eq.symm ▸ Ideal.mul_mem_right _ _ e)

theorem determines : Function.Injective (localRing (R := R) F) := by
  intro P Q e
  apply PrimeSpectrum.ext
  ext a
  exact not_iff_not.mp ((avoids F P a).trans (by rw [e]; exact (avoids F Q a).symm))

variable {F}
def center (R : Type) [CommRing R] [Algebra R F] (L : Subring F)
    [IsLocalRing L] (h : ∀ a, algebraMap R F a ∈ L) : PrimeSpectrum R :=
  PrimeSpectrum.comap ((algebraMap R F).codRestrict L h) (IsLocalRing.closedPoint L)

omit [IsDomain R] [IsFractionRing R F] in
theorem center_avoids (L : Subring F) [IsLocalRing L] (h : ∀ a, algebraMap R F a ∈ L)
    (a : R) : a ∉ (center R L h).asIdeal ↔ UnitAt L (algebraMap R F a) := by
  change (⟨algebraMap R F a,h a⟩ : L) ∉ IsLocalRing.maximalIdeal L ↔ _
  rw [IsLocalRing.notMem_maximalIdeal,unit_iff]

theorem realizes (L : Subring F) [IsLocalRing L]
    (h : ∀ a, algebraMap R F a ∈ L)
    (clear : ∀ f ∈ L, ∃ a b : R, UnitAt L (algebraMap R F b) ∧
      f = algebraMap R F a / algebraMap R F b) :
    localRing F (center R L h) = L := by
  ext f
  rw [regular_iff]
  constructor
  · rintro ⟨a,b,hb,rfl⟩
    rw [div_eq_mul_inv]
    exact L.mul_mem (h a) ((center_avoids L h b).mp hb).2
  · intro hf
    obtain ⟨a,b,hb,t⟩ := clear f hf
    exact ⟨a,b,(center_avoids L h b).mpr hb,t⟩

/-- Clearing elements of R one at a time suffices to identify the entire
localization as a local ring of S. -/
theorem changes (S : Type) [CommRing S] [IsDomain S] [Algebra S F] [IsFractionRing S F]
    (P : PrimeSpectrum R)
    (h : ∀ b, algebraMap S F b ∈ localRing F P)
    (clear : ∀ a, ∃ b d : S, UnitAt (localRing F P) (algebraMap S F b) ∧
      algebraMap R F a * algebraMap S F b = algebraMap S F d) :
    ∃ Q : PrimeSpectrum S, localRing F Q = localRing F P := by
  let := isLocal F P
  refine ⟨center S (localRing F P) h,realizes _ h ?_⟩
  intro f hf
  obtain ⟨r,s,hs,rfl⟩ := (regular_iff F P f).mp hf
  obtain ⟨a,b,ha,ea⟩ := clear r
  obtain ⟨d,e,hd,ed⟩ := clear s
  have hk := (avoids F P s).mp hs
  refine ⟨b*d,e*a,?_,?_⟩
  · rw [map_mul,← ed]
    exact (hk.mul hd).mul ha
  · rw [map_mul,map_mul,← ea,← ed]
    apply (div_eq_div_iff hk.1 ((hk.mul hd).mul ha).1).mpr
    ring

end ThetaSquare.Chart
#print axioms ThetaSquare.Chart.realizes
#print axioms ThetaSquare.Chart.changes
