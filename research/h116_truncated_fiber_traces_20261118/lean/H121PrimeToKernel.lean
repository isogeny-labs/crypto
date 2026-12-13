import H120HolonomySpectral

/-!
# H121 prime-to-characteristic kernel boundary

The exact elementary implication used by the H121 overlap closure.  If
multiplication by `r` is injective on a reduction kernel, that kernel contains
no nonzero element killed by `r`.  The geometric hypotheses establishing
injectivity for prime-to-characteristic torsion are outside this module.
-/

namespace H121PrimeToKernel

/-- An element killed by an injective scalar action must be zero. -/
theorem eq_zero_of_nsmul_eq_zero_of_injective
    {K : Type*} [AddCommGroup K] (r : ℕ)
    (hinjective : Function.Injective (fun x : K ↦ r • x))
    {x : K} (hx : r • x = 0) :
    x = 0 := by
  apply hinjective
  simpa using hx

/-- Two lifts whose difference lies in the kernel and is `r`-torsion agree
when `[r]` is injective on that kernel. -/
theorem unique_of_difference_torsion
    {K : Type*} [AddCommGroup K] (r : ℕ)
    (hinjective : Function.Injective (fun x : K ↦ r • x))
    {x y : K} (hxy : r • (x - y) = 0) :
    x = y := by
  have hzero : x - y = 0 :=
    eq_zero_of_nsmul_eq_zero_of_injective r hinjective hxy
  exact sub_eq_zero.mp hzero

end H121PrimeToKernel

#print axioms H121PrimeToKernel.eq_zero_of_nsmul_eq_zero_of_injective
#print axioms H121PrimeToKernel.unique_of_difference_torsion
