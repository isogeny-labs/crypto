import ChartValues
import LocalRealization
import ShrinkAffine

/-! A locally regular family of degree-zero classes defines a map to the surface. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
variable {X : Scheme.{0}} (k : X ⟶ Spec (CommRingCat.of K))

theorem realize_regularJ [LocallyOfFiniteType k] [AlgebraicGeometry.IsReduced X]
    (F : Point k → Pic c) (h : ∀ p, RegularJ c (functions k) p F) :
    Geometric.Regular k (jacBase c) (rationalPoint c ∘ F) := by
  have := surface_finiteType c
  have := jac_proper c
  apply glue
  intro p
  obtain ⟨b,d,g,w⟩ := h p
  obtain ⟨U,m,a,f,e,t⟩ := shrink_affine k (fun i d => encode c d i)
    ((datum_regular c).mpr g) w
  change U.toScheme ⟶ Spec (CommRingCat.of (datumRing c)) at f
  refine ⟨U,m,f ≫ enterJac c b,by rw [Category.assoc,enterJac_over]; exact e,?_⟩
  intro q
  have v : chart c b (d (includePoint k U.ι q)) = F (includePoint k U.ι q) := by
    rw [chart,a q,add_sub_cancel_right]
  have r : q.val ≫ f = (evaluated (datumRing c) (d (includePoint k U.ι q))).val := t q
  rw [← Category.assoc,r]
  exact (chart_field_point c b _).trans (congrArg (fun z => (rationalPoint c z).val) v)

def classOfMap (m : X ⟶ jacScheme c) (e : m ≫ jacBase c = k) (p : Point k) :=
  (rationalPoint c).symm (post k _ m e p)

theorem realizes_class (m : X ⟶ jacScheme c) (e : m ≫ jacBase c = k) (p : Point k) :
    p.val ≫ m = (rationalPoint c (classOfMap c k m e p)).val :=
  congrArg Subtype.val ((rationalPoint c).apply_symm_apply (post k _ m e p)).symm

theorem chart_input (m : X ⟶ jacScheme c) (e : m ≫ jacBase c = k)
    (b : Pic c) (u : Set.range m ⊆ Set.range (enterJac c b)) (p : Point k) :
    RegularJ c (functions k) p (classOfMap c k m e) := by
  let g := IsOpenImmersion.lift (enterJac c b) m u
  have t : g ≫ enterJac c b = m := IsOpenImmersion.lift_fac _ _ _
  have a : g ≫ toField K (datumRing c) = k := by
    rw [show toField K (datumRing c) = _ from (enterJac_over c b).symm,
      ← Category.assoc,t,e]
  obtain ⟨F,w,h⟩ := coords k (datumRing c) (datum_points c) g a
  have v : classOfMap c k m e = fun q => chart c b (F q) := by
    funext q
    apply (rationalPoint c).injective
    apply Subtype.ext
    rw [← realizes_class]
    have y : q.val ≫ g = (evaluated (datumRing c) (F q)).val := congrArg Subtype.val (w q)
    exact (congrArg (q.val ≫ ·) t.symm).trans ((Category.assoc _ _ _).symm.trans
      ((congrArg (· ≫ enterJac c b) y).trans (chart_field_point c b _)))
  rw [v]
  exact (chart_regular c b _).comp c (t := F) (fun s hs => global (h ⟨s,hs⟩))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.realize_regularJ
#print axioms ThetaSquare.Quintic.chart_input
