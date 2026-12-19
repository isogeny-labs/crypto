import Overlap

/-! The two spectra form an open affine cover of the completed curve. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory PrimeSpectrum
open Polynomial QuadraticAlgebra WithZero
namespace ThetaSquare.Chart
variable {R : Type} [CommRing R] [IsDomain R]
variable (F : Type) [Field F] [Algebra R F] [IsFractionRing R F]

theorem domain_open (f : F) : IsOpen {P : PrimeSpectrum R | f ∈ localRing F P} := by
  apply isOpen_iff_forall_mem_open.mpr
  intro P hp
  obtain ⟨a,b,hb,h⟩ := (regular_iff F P f).mp hp
  exact ⟨basicOpen b,fun Q hq => (regular_iff F Q f).mpr ⟨a,b,hq,h⟩,
    (basicOpen b).isOpen,hb⟩

omit [IsDomain R] in
theorem avoid_open (V : Set (PrimeSpectrum R)) (hV : IsOpen V) (P : PrimeSpectrum R)
    (hp : P ∈ V) : ∃ a : R, a ∉ P.asIdeal ∧ ∀ Q : PrimeSpectrum R, a ∉ Q.asIdeal → Q ∈ V := by
  obtain ⟨_,⟨a,rfl⟩,ha,e⟩ := isTopologicalBasis_basic_opens.isOpen_iff.mp hV P hp
  exact ⟨a,ha,fun _ h => e h⟩

end ThetaSquare.Chart

namespace ThetaSquare.Quintic
open ThetaSquare.Chart
variable {K : Type} [Field K] (c : Model K)

theorem regular_open (f : FF c) : IsOpen {p : curve c | f ∈ stalkRing c p} := by
  have e : {p : curve c | f ∈ stalkRing c p} = {p : curve c | germ c 0 p f} :=
    Set.ext fun p => structure_test c p f
  rw [e]
  exact locus c 0 f

theorem inverse_atW (a : R c) (ha : a ≠ 0) : (inc c a)⁻¹ ∈ stalkRing c none := by
  change atInfinity c (inc c a)⁻¹ ≤ 1
  rw [map_inv₀,atInfinity_inc,size,ite_eq_right ha,← exp_neg,← exp_zero,exp_le_exp]
  omega

theorem toCurve_continuous : Continuous (toCurve c) := by
  apply continuous_def.mpr
  intro V hV
  apply isOpen_iff_forall_mem_open.mpr
  intro Q hQ
  change toCurve c Q ∈ V at hQ
  have h : IsOpen (some ⁻¹' V : Set (FinitePlace c)) := hV.1
  rcases e : toCurve c Q with _|P
  · have hv : (⊥ : FinitePlace c) ∈ some ⁻¹' V := hV.2 ⟨_,hQ⟩
    obtain ⟨a,ha,t⟩ := avoid_open _ h _ hv
    have na := (avoids (FF c) _ _).mp ha
    refine ⟨_,?_,domain_open (R := second c) (FF c) (inc c a)⁻¹,?_⟩
    · intro T hT
      change (inc c a)⁻¹ ∈ localRing (FF c) T at hT
      rw [← toCurve_ring] at hT
      change toCurve c T ∈ V
      cases k : toCurve c T with
      | none => exact e ▸ hQ
      | some P =>
        rw [k] at hT
        exact t P ((avoids (FF c) _ _).mpr ⟨na.1,hT⟩)
    · change (inc c a)⁻¹ ∈ localRing (FF c) Q
      rw [← toCurve_ring,e]
      exact inverse_atW c a ha
  · have hv : P ∈ some ⁻¹' V := (show some P ∈ V by rw [← e]; exact hQ)
    obtain ⟨a,ha,t⟩ := avoid_open _ h _ hv
    have na := (avoids (FF c) _ _).mp ha
    refine ⟨_,?_,(domain_open (R := second c) (FF c) (inc c a)⁻¹).inter
      (domain_open (R := second c) (FF c) (xcoord c)),?_⟩
    · intro T hT
      change (inc c a)⁻¹ ∈ localRing (FF c) T ∧ xcoord c ∈ localRing (FF c) T at hT
      rw [← toCurve_ring] at hT
      change toCurve c T ∈ V
      cases k : toCurve c T with
      | none =>
        rw [k] at hT
        exact (x_not_regular c hT.2).elim
      | some p =>
        rw [k] at hT
        exact t p ((avoids (FF c) _ _).mpr ⟨na.1,hT.1⟩)
    · change (inc c a)⁻¹ ∈ localRing (FF c) Q ∧ xcoord c ∈ localRing (FF c) Q
      rw [← toCurve_ring,e]
      exact ⟨na.2,Chart.base_mem _ _ _⟩


theorem toCurve_open : IsOpenMap (toCurve c) := by
  intro V hV
  apply isOpen_iff_forall_mem_open.mpr
  rintro _ ⟨Q,hQ,rfl⟩
  obtain ⟨b,hb,t⟩ := avoid_open V hV Q hQ
  have h := (avoids (FF c) _ _).mp hb
  have op : IsOpen (Set.range (toCurve c)) := by
    rw [toCurve_range]
    exact regular_open c _
  refine ⟨_,?_,op.inter (regular_open c b.val⁻¹),⟨⟨Q,rfl⟩,?_⟩⟩
  · rintro _ ⟨⟨P,rfl⟩,hp⟩
    change b.val⁻¹ ∈ stalkRing c (toCurve c P) at hp
    rw [toCurve_ring] at hp
    exact ⟨P,t P ((avoids (FF c) _ _).mpr ⟨h.1,hp⟩),rfl⟩
  · change b.val⁻¹ ∈ stalkRing c (toCurve c Q)
    rw [toCurve_ring]
    exact h.2

theorem second_embedding : Topology.IsOpenEmbedding (toCurve c) :=
  .of_continuous_injective_isOpenMap (toCurve_continuous c) (toCurve_injective c) (toCurve_open c)

theorem cover : AffineCover (curveSpace c) := by
  intro x
  cases x with
  | some P =>
    obtain ⟨U,h⟩ := affine_chart c P
    exact ⟨U,CommRingCat.of (R c),h⟩
  | none =>
    obtain ⟨U,h⟩ := Functions.affine_open (stalkRing c) (genericPoint c) (toCurve c)
      (second_embedding c) (toCurve_ring c) none ⟨_,toCurve_infinity c⟩
    exact ⟨U,CommRingCat.of (second c),h⟩

def scheme : Scheme := asScheme (curveSpace c) (cover c)

def scheme_structure : (scheme c).presheaf ⋙ forget CommRingCat ≅ (divisorSheaf c 1 0).obj :=
  structureIso c

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.cover
#print axioms ThetaSquare.Quintic.scheme_structure
