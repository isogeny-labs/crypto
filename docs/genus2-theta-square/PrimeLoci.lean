import GenericMaps
import AffinePoints
import Vanishing
import Mathlib.RingTheory.Spectrum.Prime.Topology

/-! Identification of irreducible closed point sets with prime ideals. -/
noncomputable section
open Set Filter Topology
namespace ThetaSquare.Affine
variable {K X : Type} [Field K] (A : Coord K X)

def locusOf (I : Ideal A) : Set X := {x | ∀ a ∈ I, a.val x = 0}

theorem locus_closed (I : Ideal A) : @IsClosed X (zariski A) (locusOf A I) := by
  let := zariski A
  rw [← isOpen_compl_iff,isOpen_iff_mem_nhds]
  intro x h
  change ¬∀ a ∈ I, a.val x = 0 at h
  push Not at h
  obtain ⟨a,g,n⟩ := h
  exact mem_of_superset ((nonvanishing_open A a).mem_nhds n) fun _ k p => k (p a g)

theorem locus_vanish {S : Set X} (h : @IsClosed X (zariski A) S) :
    locusOf A (vanish A S) = S := by
  ext x
  constructor
  · intro m
    by_contra v
    obtain ⟨a,u,n⟩ := affine_separate A h v
    exact n (m a u)
  exact fun m _ k => k x m

theorem basic_inside {S : Set X} (h : @IsOpen X (zariski A) S) {x : X} (hx : x ∈ S) :
    ∃ a : A, a.val x ≠ 0 ∧ ∀ y, a.val y ≠ 0 → y ∈ S := by
  let := zariski A
  have v := h.mem_nhds hx
  rw [zariski_nhds] at v
  obtain ⟨a,u,n,t⟩ := v
  exact ⟨⟨a,u⟩,n,t⟩

variable [IsAlgClosed K] [Algebra.FiniteType K A] (h : EnoughPoints A)

include h

theorem vanish_locus (P : PrimeSpectrum A) :
    vanish A (locusOf A P.asIdeal) = P.asIdeal := by
  apply le_antisymm
  · intro f hf
    obtain ⟨n,e⟩ := h.power P.asIdeal f (fun x m => hf x m)
    exact P.isPrime.mem_of_pow_mem n e
  exact fun a m _ t => t _ m

theorem locus_avoid (P : PrimeSpectrum A) {a : A} (n : a ∉ P.asIdeal) :
    ∃ x ∈ locusOf A P.asIdeal, a.val x ≠ 0 := by
  by_contra! m
  rw [← vanish_locus A h P] at n
  exact n m

theorem locus_irr (P : PrimeSpectrum A) :
    @IsIrreducible X (zariski A) (locusOf A P.asIdeal) := by
  let := zariski A
  obtain ⟨x,m,_⟩ := locus_avoid A h P P.isPrime.one_notMem
  refine ⟨⟨x,m⟩,?_⟩
  rintro U V u v ⟨y,a,b⟩ ⟨z,s,t⟩
  obtain ⟨f,n,j⟩ := basic_inside A u b
  obtain ⟨g,e,k⟩ := basic_inside A v t
  have l : f ∉ P.asIdeal := fun w => n (a f w)
  have r : g ∉ P.asIdeal := fun w => e (s g w)
  obtain ⟨d,w,q⟩ := locus_avoid A h P (P.isPrime.mul_notMem l r)
  exact ⟨d,w,j d (left_ne_zero_of_mul q),k d (right_ne_zero_of_mul q)⟩

def primeLocus (P : PrimeSpectrum A) : @ZPoint X (zariski A) :=
  let := zariski A
  ⟨_,locus_irr A h P,locus_closed A _⟩

def primeEquiv : PrimeSpectrum A ≃ @ZPoint X (zariski A) :=
  let := zariski A
  {
    toFun := primeLocus A h
    invFun s := ⟨vanish A s.locus,vanish_prime A s.irr⟩
    left_inv P := PrimeSpectrum.ext (vanish_locus A h P)
    right_inv s := ZPoint.ext (locus_vanish A s.closed) }

end ThetaSquare.Affine
