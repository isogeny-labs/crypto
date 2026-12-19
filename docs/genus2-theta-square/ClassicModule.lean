import ClassicSheaf

/-! Line sections form modules over the actual scheme structure sheaf. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open ThetaSquare.Sections Opposite TopCat
namespace PLine
variable (L : PLine S) {U V : S.left.Opens}
attribute [local instance] action

def spaceOf (U : S.left.Opens) :
    Submodule (Sections.Ring U) (overPoints (S := S) U → K) where
  carrier := {s | L.onPoints.pred (U := overPoints U) s}
  zero_mem' := fun p _ => ⟨_,L.globals.zero_mem p,Eventually.of_forall fun _ _ => rfl⟩
  add_mem' := by
    intro s t h g p j
    obtain ⟨a,r,e⟩ := h p j
    obtain ⟨b,i,d⟩ := g p j
    exact ⟨_,r.add i,(e.and d).mono fun _ v m => congrArg₂ (· + ·) (v.1 m) (v.2 m)⟩
  smul_mem' := by
    intro r s h p j
    obtain ⟨a,v,e⟩ := h p j
    obtain ⟨b,i,d⟩ := scalar_local r
    exact ⟨_,v.scale (i p j),e.mono fun q w m => congrArg₂ (· * ·) (d q m) (w m)⟩

def narrower (i : V ≤ U) (s : L.spaceOf U) : L.spaceOf V :=
  ⟨fun q => s.val ⟨q.val,i q.property⟩,L.onPoints.res
    ((Opens.map (toSpace S)).map (homOfLE i)) _ s.property⟩

def sheafData : ModuleData S.left.ringCatSheaf.obj where
  obj U := ModuleCat.of (Sections.Ring U) (L.spaceOf U)
  res i := L.narrower i
  add _ _ _ := rfl
  smul i r s := by
    apply Subtype.ext
    funext q
    exact congrArg (· * _) (openValue_restrict S.hom (toPoint S q.val) q.property i r).symm
  identity _ _ := rfl
  comp _ _ _ := rfl

def onSpaceIso : L.sheafData.toPresheaf.presheaf ⋙ forget Ab ≅ L.onSpace.obj :=
  NatIso.ofComponents (fun _ => Iso.refl _) (by intros; rfl)

def toModule : S.left.Modules where
  val := L.sheafData.toPresheaf
  isSheaf := (TopCat.Presheaf.isSheaf_iff_isSheaf_comp _ _).mpr
    (TopCat.Presheaf.isSheaf_of_iso L.onSpaceIso.symm L.onSpace.property)

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.PLine.toModule
