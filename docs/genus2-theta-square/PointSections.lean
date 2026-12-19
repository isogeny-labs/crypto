import PointLines

/-! The space of sections in point coordinates, and pullback. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
namespace PLine
variable {L M : PLine S} {v w : FieldPoint S → K}

theorem RegularAt.scale (h : L.RegularAt v p) (j : ScalarAt w p) :
    L.RegularAt (fun x => w x * v x) p := by
  simpa only [one_mul] using (regular_one.mpr j).mul h

theorem RegularAt.add (h : L.RegularAt v p) (j : L.RegularAt w p) :
    L.RegularAt (fun x => v x + w x) p := by
  simp only [RegularAt,add_div]
  exact ScalarAt.add h j

theorem RegularAt.ne (h : L.RegularAt v p) (m : v p ≠ 0) :
    ∀ᶠ q in 𝓝 p, v q ≠ 0 :=
  (ScalarAt.ne h (div_ne_zero m (L.frame_ne p p))).mono fun _ a =>
    fun n => a (by rw [n,zero_div])

theorem frame_here (L : PLine S) (p : FieldPoint S) : L.RegularAt (L.frame p) p :=
  (L.regular_frame p).self_of_nhds

theorem RegularAt.near (h : L.RegularAt v p) :
    ∀ᶠ q in 𝓝 p, L.RegularAt v q := by
  filter_upwards [ScalarAt.near h,L.regular_frame p] with q a b
  apply (b.scale a).congr
  exact Eventually.of_forall fun x => div_mul_cancel₀ _ (L.frame_ne p x)

def globals (L : PLine S) : Submodule K (FieldPoint S → K) where
  carrier := {u | ∀ q, L.RegularAt u q}
  zero_mem' := fun q => by
    simp only [RegularAt,Pi.zero_apply,zero_div]
    exact scalar_const 0
  add_mem' := fun {_ _} h j q => (h q).add (j q)
  smul_mem' := fun r _ h q => (h q).scale (scalar_const r)

def pull (f : S ⟶ T) : PLine T →* PLine S where
  toFun M := ⟨fun x y => M.val (x ≫ f) (y ≫ f),fun x =>
    (((continuous f).continuousAt (x := x)).eventually (M.property _)).mono
      fun _ i => ScalarAt.comp f i⟩
  map_one' := rfl
  map_mul' _ _ := rfl

theorem pull_comp (f : S ⟶ T) (g : T ⟶ B) (N : PLine B) :
    pull f (pull g N) = pull (f ≫ g) N := by
  apply Subtype.ext
  funext x y
  change N.val ((x ≫ f) ≫ g) ((y ≫ f) ≫ g) = _
  rw [Category.assoc,Category.assoc]
  rfl

theorem pull_id (L : PLine S) : pull (𝟙 _) L = L := by
  apply Subtype.ext
  funext x y
  change L.val (x ≫ 𝟙 _) (y ≫ 𝟙 _) = _
  rw [Category.comp_id,Category.comp_id]

theorem RegularAt.comp (f : S ⟶ T) {N : PLine T} {u : FieldPoint T → K}
    (h : N.RegularAt u (p ≫ f)) : (pull f N).RegularAt (fun z => u (z ≫ f)) p :=
  ScalarAt.comp f h

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.PLine.RegularAt.comp
