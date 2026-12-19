import Ringed
import Coordinates

/-! Ringed space of the completed quintic, compared with the rational lattices. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite FractionalIdeal
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def stalkRing : curve c → Subring (FF c)
  | none => (atInfinity c).valuationSubring.toSubring
  | some P => Chart.localRing (FF c) P

def genericPoint : Functions.Generic (curve c) where
  pt := some ⊥
  common U x := U.isOpen.2 ⟨x.val,x.property⟩

def curveSpace := Functions.space (stalkRing c) (genericPoint c)

theorem structure_test (p : Place c) (f : FF c) :
    f ∈ stalkRing c p ↔ germ c 0 p f := by
  cases p with
  | none =>
    rw [atW]
    change f ∈ (atInfinity c).valuationSubring ↔ atInfinity c f ≤ WithZero.exp (0:ℤ)
    rw [Valuation.mem_valuationSubring_iff,WithZero.exp_zero]
  | some P =>
    change f ∈ Chart.localRing (FF c) P ↔ ¬ denom c 1 f ≤ P.asIdeal
    rw [Chart.regular_iff]
    constructor
    · rintro ⟨a,b,hb,rfl⟩ h
      apply hb
      apply h
      change inc c b * (inc c a / inc c b) ∈ (1 : FI c)
      rw [mul_div_cancel₀ _ (Chart.denom_ne (FF c) P ⟨b,hb⟩)]
      exact (mem_one_iff _).mpr ⟨a,rfl⟩
    · intro h
      obtain ⟨b,t,hb⟩ := Set.not_subset.mp h
      obtain ⟨a,ha⟩ := (mem_one_iff _).mp (show inc c b * f ∈ (1 : FI c) from t)
      refine ⟨a,b,hb,(eq_div_iff (Chart.denom_ne (FF c) P ⟨b,hb⟩)).mpr ?_⟩
      exact (mul_comm _ _).trans ha.symm

def unitEquiv (U : Opens (curve c)) :
    Functions.ringOn (stalkRing c) U ≃ sectionsOn c 0 U where
  toFun s := ⟨s.val,s.property.1,fun p =>
    (structure_test c p.val (s.val p)).mp (s.property.2 p)⟩
  invFun s := ⟨s.val,s.property.1,fun p =>
    (structure_test c p.val (s.val p)).mpr (s.property.2 p)⟩
  left_inv _ := rfl
  right_inv _ := rfl

def structureIso : (curveSpace c).presheaf ⋙ forget CommRingCat ≅ (divisorSheaf c 1 0).obj :=
  NatIso.ofComponents (fun U => (unitEquiv c U.unop).toIso) (by intros; rfl)

theorem affine_chart (P : FinitePlace c) :
    ∃ U : OpenNhds (X := curve c) (some P), Nonempty
      ((curveSpace c).restrict U.isOpenEmbedding ≅ Spec.sheafedSpaceObj (CommRingCat.of (R c))) :=
  Functions.affine_open (stalkRing c) (genericPoint c) some (affineOpen c)
    (fun _ => rfl) (some P) ⟨P,rfl⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.structureIso
#print axioms ThetaSquare.Quintic.affine_chart
