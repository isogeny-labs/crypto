import Glue
import Mathlib.Topology.Sheaves.SheafCondition.UniqueGluing

noncomputable section
open CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] {c : Model K}
variable (S : TopCat.Sheaf (Type) (curve c))
abbrev Sec (U : Opens (curve c)) := S.obj.obj (op U)

def resTo {V U : Opens (curve c)} (e : V ≤ U) (s : Sec S U) : Sec S V :=
  S.obj.map (homOfLE e).op s

theorem twice {V U W : Opens (curve c)} (e : V ≤ U) (d : W ≤ V) (s : Sec S U) :
    resTo S d (resTo S e s) = resTo S (d.trans e) s := by
  unfold resTo
  rw [← ConcreteCategory.comp_apply,← S.obj.map_comp]
  rfl

structure Presentation (A : Atlas c) where
  coord : ∀ i U, U ≤ A.chart i → Sec S U ≃ sectionsOn c 0 U
  restrict : ∀ i U V (a : U ≤ A.chart i) (b : V ≤ U) (s : Sec S U),
    coord i V (b.trans a) (resTo S b s) = narrow c 0 b (coord i U a s)
  change : ∀ i j U (a : U ≤ A.chart i) (b : U ≤ A.chart j) (s : Sec S U) (p : U),
    (coord i U a s).val p * A.g i j = (coord j U b s).val p

namespace Presentation
variable {S} {A : Atlas c} (T : Presentation S A)

def pieces (U : Opens (curve c)) (s : Sec S U) : A.Data U :=
  fun i => T.coord i _ inf_le_right (resTo S inf_le_left s)

theorem value (U : Opens (curve c)) (s : Sec S U) (i : curve c)
    (W : Opens (curve c)) (a : W ≤ U) (b : W ≤ A.chart i) (p : W) :
    (T.coord i W b (resTo S a s)).val p =
      (T.pieces U s i).val ⟨p.val,a p.property,b p.property⟩ := by
  have r := T.restrict i (U ⊓ A.chart i) W inf_le_right (le_inf a b)
    (resTo S inf_le_left s)
  rw [twice] at r
  exact congrArg (fun t => t.val p) r

def toCharts (U : Opens (curve c)) (s : Sec S U) : A.Glued U := by
  refine ⟨T.pieces U s,?_⟩
  intro i j p h a b
  let V := U ⊓ (A.chart i ⊓ A.chart j)
  have l : V ≤ U := inf_le_left
  have m : V ≤ A.chart i := inf_le_right.trans inf_le_left
  have n : V ≤ A.chart j := inf_le_right.trans inf_le_right
  let q : V := ⟨p,h,a,b⟩
  have t := T.change i j V m n (resTo S l s) q
  rw [T.value,T.value] at t
  exact t

def back (U : Opens (curve c)) (s : A.Glued U) (i : curve c) : Sec S (U ⊓ A.chart i) :=
  (T.coord i _ inf_le_right).symm (s.val i)

theorem recoverCoord (U : Opens (curve c)) (s : A.Glued U) (i : curve c)
    (V : Opens (curve c)) (e : V ≤ U ⊓ A.chart i) :
    T.coord i V (e.trans inf_le_right) (resTo S e (T.back U s i)) =
      narrow c 0 e (s.val i) := by
  rw [T.restrict i _ _ inf_le_right e,back,Equiv.apply_symm_apply]

theorem unique (U : Opens (curve c)) (s : A.Glued U) :
    ∃! t : Sec S U, T.toCharts U t = s := by
  let V := fun i => U ⊓ A.chart i
  have cover : U ≤ iSup V := by
    intro p hp
    exact (le_iSup V p : V p ≤ _) (show p ∈ V p from ⟨hp,A.center p⟩)
  have ok : TopCat.Presheaf.IsCompatible S.obj V (T.back U s) := by
    intro i j
    let W := V i ⊓ V j
    have a : W ≤ U ⊓ A.chart i := inf_le_left
    have b : W ≤ U ⊓ A.chart j := inf_le_right
    change resTo S a (T.back U s i) = resTo S b (T.back U s j)
    apply (T.coord j W (b.trans inf_le_right)).injective
    apply Subtype.ext
    funext p
    rw [← T.change i j W (a.trans inf_le_right),T.recoverCoord,T.recoverCoord]
    exact s.property i j p.val p.property.1.1 p.property.1.2 p.property.2.2
  obtain ⟨t,ht,hu⟩ := S.existsUnique_gluing' V U (fun i => homOfLE inf_le_left) cover
    (T.back U s) ok
  refine ⟨t,?_,?_⟩
  · apply Subtype.ext
    funext i
    change T.coord i (V i) inf_le_right (resTo S inf_le_left t) = s.val i
    have e : resTo S (show V i ≤ U from inf_le_left) t = T.back U s i := ht i
    rw [e,back,Equiv.apply_symm_apply]
  · intro z hz
    apply hu
    intro i
    apply (T.coord i (V i) inf_le_right).injective
    rw [back,Equiv.apply_symm_apply]
    exact congrArg (fun r => r.val i) hz


def chartEquiv (U : Opens (curve c)) : Sec S U ≃ A.Glued U :=
  Equiv.ofBijective (T.toCharts U) (by
    constructor
    · intro x y e
      obtain ⟨z,_,hz⟩ := T.unique U (T.toCharts U y)
      exact (hz x e).trans (hz y rfl).symm
    · exact fun s => (T.unique U s).exists)

theorem natural {V U : Opens (curve c)} (e : V ≤ U) (s : Sec S U) :
    T.chartEquiv V (resTo S e s) = A.restrict e (T.chartEquiv U s) := by
  apply Subtype.ext
  funext i
  change T.coord i (V ⊓ A.chart i) inf_le_right (resTo S inf_le_left (resTo S e s)) =
    narrow c 0 (inf_le_inf e le_rfl) (T.coord i (U ⊓ A.chart i) inf_le_right
      (resTo S inf_le_left s))
  rw [← T.restrict,twice,twice]

def comparison (U : Opens (curve c)) : Sec S U ≃ sectionsOn c A.line U :=
  (T.chartEquiv U).trans (A.comparison U).symm

def iso : S.obj ≅ (divisorSheaf c A.line.1.toMul.val A.line.2).obj :=
  NatIso.ofComponents (fun U => (T.comparison U.unop).toIso) (by
    intro U V i
    apply ConcreteCategory.hom_ext
    intro s
    change T.comparison V.unop (resTo S i.unop.le s) =
      narrow c A.line i.unop.le (T.comparison U.unop s)
    apply (A.comparison V.unop).injective
    rw [A.natural]
    simp only [comparison,Equiv.trans_apply,Equiv.apply_symm_apply,T.natural])

end Presentation
end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.Presentation.iso
