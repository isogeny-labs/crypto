import Denominators

/-! Every translate of the affine chart has exactly the same field of fractions. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

@[instance_reducible] def chartAlgebra (b : Pic c) : Algebra (datumRing c) (Mer c) :=
  (embedAt c b).toRingHom.toAlgebra

theorem chart_fraction_field (b : Pic c) :
    letI := chartAlgebra c b
    IsFractionRing (datumRing c) (Mer c) := by
  let := chartAlgebra c b
  have : FaithfulSMul (datumRing c) (Mer c) :=
    (faithfulSMul_iff_algebraMap_injective _ _).mpr (embed_injective c b)
  apply IsFractionRing.of_field
  intro r
  obtain ⟨a,p,n,e⟩ := chart_fraction c b r
  refine ⟨p,a,?_⟩
  change r = embedAt c b p / embedAt c b a
  rw [eq_div_iff ((map_ne_zero_iff _ (embed_injective c b)).mpr n),mul_comm,e]

theorem chart_all (b : Pic c) (r : Mer c) :
    (∀ d, JGood c (chart c b d) r) ↔ ∃ p, embedAt c b p = r := by
  constructor
  · intro h
    obtain ⟨n,p,e⟩ := clear_power c b r 1 fun d _ => h d
    rw [map_one,one_pow,one_mul] at e
    exact ⟨p,e.symm⟩
  rintro ⟨p,rfl⟩ d
  exact (rep_embed c b d p).good c

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.chart_fraction_field
