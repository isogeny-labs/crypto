import Presentation

noncomputable section
open CategoryTheory TopologicalSpace
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] {c : Model K}

def oneSection (U : Opens (curve c)) : sectionsOn c 0 U :=
  ⟨fun _ => 1,fun _ _ => rfl,fun _ => reg_one c _⟩

/-- A sheaf trivialized on a neighborhood of every point. Changes of
coordinates respect multiplication by regular functions. -/
structure Coordinates (S : TopCat.Sheaf (Type) (curve c)) where
  chart : curve c → Opens (curve c)
  center : ∀ i, i ∈ chart i
  coord : ∀ i U, U ≤ chart i → Sec S U ≃ sectionsOn c 0 U
  restrict : ∀ i U V (a : U ≤ chart i) (b : V ≤ U) (s : Sec S U),
    coord i V (b.trans a) (resTo S b s) = narrow c 0 b (coord i U a s)
  linear : ∀ i j U (a : U ≤ chart i) (b : U ≤ chart j)
    (s t : Sec S U) (r : sectionsOn c 0 U),
    (∀ p, (coord i U a t).val p = r.val p * (coord i U a s).val p) →
    ∀ p, (coord j U b t).val p = r.val p * (coord j U b s).val p

namespace Coordinates
variable {S : TopCat.Sheaf (Type) (curve c)} (T : Coordinates S)

def basis (i : curve c) (U : Opens (curve c)) (a : U ≤ T.chart i) : Sec S U :=
  (T.coord i U a).symm (oneSection U)

def transition (i j : curve c) : sectionsOn c 0 (T.chart i ⊓ T.chart j) :=
  T.coord j _ inf_le_right (T.basis i _ inf_le_left)

theorem change (i j : curve c) (U : Opens (curve c)) (a : U ≤ T.chart i)
    (b : U ≤ T.chart j) (s : Sec S U) (p : U) :
    (T.coord i U a s).val p * (T.transition i j).val ⟨p.val,a p.property,b p.property⟩ =
      (T.coord j U b s).val p := by
  let V := T.chart i ⊓ T.chart j
  let e : U ≤ V := le_inf a b
  let t := T.basis i V inf_le_left
  have h : T.coord i U a (resTo S e t) = oneSection U := by
    rw [T.restrict i V U inf_le_left e,show T.coord i V inf_le_left t = oneSection V from Equiv.apply_symm_apply _ _]
    rfl
  have r := T.linear i j U a b (resTo S e t) s (T.coord i U a s) (by
    intro q
    rw [h]
    exact (mul_one _).symm) p
  rw [T.restrict j V U inf_le_right e] at r
  exact r.symm

def atlas : Atlas c where
  chart := T.chart
  center := T.center
  transition := T.transition
  identity i p := by
    unfold transition basis
    rw [Equiv.apply_symm_apply]
    rfl
  cocycle i j k p a b d := by
    let U := (T.chart i ⊓ T.chart j) ⊓ T.chart k
    let x : U := ⟨p,⟨a,b⟩,d⟩
    have l : U ≤ T.chart i := inf_le_left.trans inf_le_left
    have m : U ≤ T.chart j := inf_le_left.trans inf_le_right
    have n : U ≤ T.chart k := inf_le_right
    let s := T.basis i U l
    have ht (v : curve c) (r : U ≤ T.chart v) :
        (T.transition i v).val ⟨p,a,r x.property⟩ = (T.coord v U r s).val x := by
      have w := T.change i v U l r s x
      have one : T.coord i U l s = oneSection U := Equiv.apply_symm_apply _ _
      rw [one] at w
      exact (one_mul _).symm.trans w
    exact (congrArg (· * (T.transition j k).val ⟨p,b,d⟩) (ht j m)).trans
      ((T.change j k U m n s x).trans (ht k n).symm)

def presentation : Presentation S T.atlas where
  coord := T.coord
  restrict := T.restrict
  change i j U a b s p := by
    have h := T.change i j U a b s p
    rw [(T.transition i j).property.1 _ ⟨eta c,T.atlas.common i,T.atlas.common j⟩] at h
    exact h

def comparison : S.obj ≅ (divisorSheaf c T.atlas.line.1.toMul.val T.atlas.line.2).obj :=
  T.presentation.iso

end Coordinates
end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.Coordinates.comparison
