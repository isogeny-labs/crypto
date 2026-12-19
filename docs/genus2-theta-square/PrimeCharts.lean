import PrimeLoci

/-! The open sets given by nonvanishing of a function agree on both sides. -/
noncomputable section
open Set Filter Topology TopologicalSpace
namespace ThetaSquare.Affine
variable {K X : Type} [Field K] (A : Coord K X)
variable [IsAlgClosed K] [Algebra.FiniteType K A] (h : EnoughPoints A)

theorem prime_touch (P : PrimeSpectrum A) (a : A) :
    letI := zariski A
    primeEquiv A h P ∈ ZPoint.touch {x | a.val x ≠ 0} ↔ P ∈ PrimeSpectrum.basicOpen a := by
  let := zariski A
  rw [PrimeSpectrum.mem_basicOpen]
  exact ⟨fun ⟨_,u,n⟩ v => n (u a v),locus_avoid A h P⟩

theorem prime_continuous : Continuous (primeEquiv A h) := by
  let := zariski A
  apply continuous_def.mpr
  rintro _ ⟨U,u,rfl⟩
  apply isOpen_iff_mem_nhds.mpr
  rintro P ⟨x,hx,k⟩
  obtain ⟨a,n,v⟩ := basic_inside A u k
  have m := (prime_touch A h P a).mp ⟨x,hx,n⟩
  apply mem_of_superset ((PrimeSpectrum.basicOpen a).isOpen.mem_nhds m)
  intro Q hq
  obtain ⟨y,s,g⟩ := (prime_touch A h Q a).mpr hq
  exact ⟨y,s,v y g⟩

theorem prime_open : IsOpenMap (primeEquiv A h) := by
  let := zariski A
  intro U u
  rw [isOpen_iff_mem_nhds]
  rintro _ ⟨P,m,rfl⟩
  obtain ⟨_,⟨a,rfl⟩,j,k⟩ := PrimeSpectrum.isTopologicalBasis_basic_opens.exists_subset_of_mem_open m u
  have v := (prime_touch A h P a).mpr j
  apply mem_of_superset ((ZPoint.open_touch (nonvanishing_open A a)).mem_nhds v)
  intro s
  obtain ⟨Q,rfl⟩ := (primeEquiv A h).surjective s
  exact fun e => ⟨Q,k ((prime_touch A h Q a).mp e),rfl⟩

def primeHomeo :
    letI := zariski A
    PrimeSpectrum A ≃ₜ ZPoint X :=
  let := zariski A
  (primeEquiv A h).toHomeomorphOfContinuousOpen (prime_continuous A h) (prime_open A h)

end ThetaSquare.Affine
#print axioms ThetaSquare.Affine.primeHomeo
