import FrameCoordinates

/-! Every rank-one module over the scheme comes from a divisor. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) (M : (scheme c).Modules) (T : Frames M)

def frameLine : Patch c := (framed c M T).atlas.line

def unwrap (U : Opens (curve c)) : Sec (ust M) U ≃ sectionsOn c (frameLine c M T) U :=
  (framed c M T).presentation.comparison U

theorem unwrap_value (U : Opens (curve c)) (s : Sec (ust M) U) (p : U) :
    (unwrap c M T U s).val p =
      (values c M T (eta c) (U ⊓ T.chart (eta c)) inf_le_right
        (resTo (ust M) inf_le_left s)).val
          ⟨eta c,U.isOpen.2 ⟨_,p.property⟩,(framed c M T).atlas.common _⟩ := rfl

theorem unwrap_add (U : Opens (curve c)) (s t : M.val.obj (op U)) :
    unwrap c M T U (s+t) = (show (data c (frameLine c M T)).obj U from unwrap c M T U s) +
      (show (data c (frameLine c M T)).obj U from unwrap c M T U t) := by
    apply Subtype.ext
    funext p
    let V := U ⊓ T.chart (eta c)
    let j := (homOfLE (show V ≤ U from inf_le_left)).op
    let q : V := ⟨eta c,U.isOpen.2 ⟨_,p.property⟩,(framed c M T).atlas.common _⟩
    let a := (T.frame (eta c)).app V inf_le_right
    exact congrArg (fun f : ringOn (stalkRing c) V => f.val q)
      ((congrArg a (map_add (M.val.map j).hom s t)).trans
        (a.map_add (M.val.map j s) (M.val.map j t)))

theorem unwrap_smul (U : Opens (curve c))
    (r : (scheme c).ringCatSheaf.obj.obj (op U)) (s : M.val.obj (op U)) :
    unwrap c M T U (r • s) =
      (show (presheaf (stalkRing c) ⋙ forget₂ CommRingCat RingCat).obj (op U) from r) • (show (data c (frameLine c M T)).obj U from unwrap c M T U s) := by
    apply Subtype.ext
    funext p
    let V := U ⊓ T.chart (eta c)
    let j := (homOfLE (show V ≤ U from inf_le_left)).op
    let q : V := ⟨eta c,U.isOpen.2 ⟨_,p.property⟩,(framed c M T).atlas.common _⟩
    let a := (T.frame (eta c)).app V inf_le_right
    let b : ringOn (stalkRing c) U := r
    exact (congrArg (fun f : ringOn (stalkRing c) V => f.val q)
      ((congrArg a (M.val.map_smul j r s)).trans
        (a.map_smul ((scheme c).ringCatSheaf.obj.map j r) (M.val.map j s)))).trans
      (congrArg (· * (unwrap c M T U s).val p)
        (b.property.1 ⟨eta c,q.property.1⟩ p))

def fromFrame : ModuleData.Change (ModuleData.ofPresheaf M.val) (data c (frameLine c M T)) where
  app U := unwrap c M T U
  add := unwrap_add c M T
  smul := unwrap_smul c M T
  natural i s := ConcreteCategory.congr_hom
    ((framed c M T).comparison.hom.naturality (homOfLE i).op) s

def frameIso : M ≅ lineModule c (frameLine c M T) :=
  Scheme.Modules.fullyFaithfulToPresheafOfModules.preimageIso (fromFrame c M T).iso

theorem all_modules (h : RankOne M) :
    ∃ x : Patch c, Nonempty (M ≅ lineModule c x) :=
  ⟨frameLine c M (frames M h),⟨frameIso c M (frames M h)⟩⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.all_modules
