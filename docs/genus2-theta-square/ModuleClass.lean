import ModuleMaps
import LineModules

/-! Isomorphism classes in the category of modules over the curve scheme. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) (x y : Patch c)

def scalarChange (u : (FF c)ˣ) (h : Compatible c x y u) :
    ModuleData.Change (data c x) (data c y) where
  app U := transport c x y u U (fun p _ => h p)
  add U s t := by
    apply Subtype.ext
    funext p
    exact mul_add u.val _ _
  smul U r s := by
    apply Subtype.ext
    funext p
    exact mul_left_comm u.val _ _
  natural _ _ := rfl

def toEquiv (e : ModuleData.Change (data c x) (data c y)) : LineEquiv c x y where
  app U := e.app U
  natural i s := e.natural i s
  scalar U r s t h := by
    let a : (presheaf (stalkRing c) ⋙ forget₂ CommRingCat RingCat).obj (op U) :=
      (unitEquiv c U).symm r
    let b : (data c x).obj U := s
    have k : (show (data c x).obj U from t) = a • b := Subtype.ext (funext h)
    intro p
    exact congrArg (fun f : moduleSection c y U => f.val p)
      ((congrArg (e.app U) k).trans (e.smul U a b))

def moduleIso (h : RationalChange c x y) : lineModule c x ≅ lineModule c y :=
  Scheme.Modules.fullyFaithfulToPresheafOfModules.preimageIso
    (scalarChange c x y h.choose ((compatible_iff c x y _).mpr h.choose_spec)).iso

theorem module_iff :
    Nonempty (lineModule c x ≅ lineModule c y) ↔ RationalChange c x y := by
  constructor
  · rintro ⟨e⟩
    let a : ModuleData.Change (data c x) (data c y) :=
      ModuleData.fromIso ((Scheme.Modules.toPresheafOfModules (scheme c)).mapIso e)
    obtain ⟨u,h⟩ := induced c x y (toEquiv c x y a)
    exact ⟨u,(compatible_iff c x y u).mp h⟩
  · exact fun h => ⟨moduleIso c x y h⟩

variable [CharZero K] [IsAlgClosed K]

theorem module_class :
    Nonempty (lineModule c x ≅ lineModule c y) ↔ classify c x = classify c y := by
  rw [module_iff,class_iff]

def axis_module_square (z a b : Pic c) :
    lineModule c (axis c (z+a) + axis c (z+b)) ≅
      lineModule c (axis c (z+(a+b)) + axis c z) :=
  moduleIso c _ _ (axis_square c z a b)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.module_iff
#print axioms ThetaSquare.Quintic.module_class
#print axioms ThetaSquare.Quintic.axis_module_square
