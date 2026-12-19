import ComposeGerms
import ProperPoints
import GenericOpen

/-! Identities on a dense open extend to the common domain of
regularity. For a group target use the closed identity point. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S} {F : FieldPoint S → FieldPoint T} {G : FieldPoint S → FieldPoint A}

theorem proper_prod (S T : OverK K) [IsProper S.hom] [IsProper T.hom] :
    IsProper (S ⊗ T).hom := by rw [Over.tensorObj_hom]; infer_instance

theorem finite_prod (S T : OverK K) [LocallyOfFiniteType S.hom] [LocallyOfFiniteType T.hom] :
    LocallyOfFiniteType (S ⊗ T).hom := by rw [Over.tensorObj_hom]; infer_instance

theorem proper_snd (S T : OverK K) [IsProper S.hom] : IsProper (snd S T).left := by
  rw [Over.snd_left]
  infer_instance

theorem proper_over (f : S ⟶ T) [IsProper S.hom] [IsSeparated T.hom] : IsProper f.left := by
  have : IsProper (f.left ≫ T.hom) := by rw [Over.w]; infer_instance
  exact IsProper.of_comp _ T.hom

theorem pair_id (p : FieldPoint (S ⊗ T)) : lift (p ≫ fst S T) (p ≫ snd S T) = p := by
  rw [← comp_lift,lift_fst_snd,Category.comp_id]

theorem map_id (p : FieldPoint S) : MapAt (fun x => x) p :=
  (map_hom (𝟙 S) p).congr (Eventually.of_forall fun q => Category.comp_id q)

variable [IsAlgClosed K] [LocallyOfFiniteType S.hom] [IrreducibleSpace S.left]

def gen (S : OverK K) [LocallyOfFiniteType S.hom] [IrreducibleSpace S.left] :
    Filter (FieldPoint S) :=
  Affine.general (irreducible S).isIrreducible_univ

instance gen_neBot : NeBot (gen S) := Affine.general_neBot _

theorem gen_iff {P : FieldPoint S → Prop} :
    (∀ᶠ x in gen S, P x) ↔ ∃ p, ∀ᶠ x in 𝓝 p, P x := by
  simp only [gen,Affine.general_iff,Set.mem_univ,true_and]

theorem gen_le (p : FieldPoint S) : gen S ≤ 𝓝 p := Affine.general_le _ (Set.mem_univ _)

theorem MapAt.identical [GrpObj T] [LocallyOfFiniteType T.hom]
    {H : FieldPoint S → FieldPoint T} (h : MapAt F p) (j : MapAt H p)
    (v : ∀ᶠ x in gen S, F x = H x) : F p = H p := by
  by_contra n
  have m : F p / H p ∉ ({1} : Set (FieldPoint T)) := mt div_eq_one.mp n
  have w := (point_closed (1 : FieldPoint T)).isOpen_compl.eventually_mem m
  obtain ⟨x,a,b⟩ := (v.and (((h.div j).tendsto.eventually w).filter_mono (gen_le p))).exists
  exact b (div_eq_one.mpr a)

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.MapAt.identical
