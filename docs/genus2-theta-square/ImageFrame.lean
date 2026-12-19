import BundleRestriction

/-! Identify a line through the image of a section map into the structure sheaf. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology
open ThetaSquare.Sections
variable {A : (scheme c).Modules} (j : A ⟶ trivial (scheme c)) (x : Patch c)

def toRegular (U : (scheme c).Opens) (s : Sections.Sec A U) : ringOn (stalkRing c) U :=
  evalHom j U s

def readLine (U : Opens (curve c)) (s : moduleSection c x U) : U → FF c := s.val

structure ImageFrame (U : (scheme c).Opens) where
  sectionOf : Sections.Sec A U
  basis : Sections.Basis A U sectionOf
  value : (FF c)ˣ
  yields : ∀ q : U, (toRegular c j U sectionOf).val q = value.val
  good : ∀ p ∈ U, p ∈ region c x value

namespace ImageFrame
variable {c j x} {U : (scheme c).Opens} (D : ImageFrame c j x U)

def asIso : LocalIso A (lineModule c x) U :=
  D.basis.iso.symm.trans (localGenerator c x U D.value (fun p h f => by
    simpa only [add_zero] using shift c x 0 D.value p (D.good p h) f))

theorem matches_value (V : (scheme c).Opens) (i : V ≤ U) (s : Sections.Sec A V) (p : V) :
    readLine c x V (D.asIso.app V i s) p = (toRegular c j V s).val p := by
  obtain ⟨r,rfl⟩ := (D.basis V i).surjective s
  have k : (D.basis.iso.app V i).symm (r • Sections.res A i D.sectionOf) = r :=
    (D.basis.iso.app V i).symm_apply_apply r
  let a : ringOn (stalkRing c) V := r
  have b : (toRegular c j V (r • Sections.res A i D.sectionOf)).val p =
      a.val p * (toRegular c j U D.sectionOf).val ⟨_,i p.property⟩ := by
    have e : evalHom j V (r • Sections.res A i D.sectionOf) =
        r • Sections.res _ i (evalHom j U D.sectionOf) :=
      (map_smul (evalHom j V) _ _).trans (congrArg (r • ·) (res_map i j _).symm)
    exact congrArg (fun z : ringOn (stalkRing c) V => z.val p) e
  refine Eq.trans ?_ (b.trans (congrArg (a.val p * ·) (D.yields ⟨_,i p.property⟩))).symm
  refine Eq.trans ?_ (mul_comm _ _)
  exact congrArg (fun z : ringOn (stalkRing c) V => D.value.val * z.val p) k

end ImageFrame
end ThetaSquare.Quintic
