import ModuleSections
import CurveScheme

/-! Scalar restriction for the global sections on the actual scheme. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite Polynomial
namespace ThetaSquare

variable {K : Type} [Field K] {X : Scheme.{0}} (f : K →+* X.ringCatSheaf.obj.obj (op ⊤))

def sectionsK (M : X.Modules) : ModuleCat K :=
  (ModuleCat.restrictScalars f).obj (M.val.obj (op ⊤))

def isoK {M N : X.Modules} (e : M ≅ N) : sectionsK f M ≅ sectionsK f N := by
  let a := (Scheme.Modules.toPresheafOfModules X).mapIso e
  let b : M.val.obj (op ⊤) ≅ N.val.obj (op ⊤) :=
    ⟨a.hom.app (op ⊤),a.inv.app (op ⊤),
      congrArg (fun f => PresheafOfModules.Hom.app f (op ⊤)) a.hom_inv_id,
      congrArg (fun f => PresheafOfModules.Hom.app f (op ⊤)) a.inv_hom_id⟩
  exact (ModuleCat.restrictScalars f).mapIso b

namespace Quintic
variable (c : Model K)

theorem everywhere (a : K) (p : Place c) : ground c a ∈ stalkRing c p := by
  cases p with
  | none => exact (ground_mem c a).2
  | some p =>
    change ground c a ∈ Chart.localRing (FF c) p
    rw [Chart.regular_iff]
    refine ⟨i c (C a),1,p.asIdeal.primeCompl.one_mem,?_⟩
    change ground c a = ground c a / inc c 1
    rw [map_one,div_one]

def constants (U : Opens (curve c)) : K →+* Functions.ringOn (stalkRing c) U where
  toFun a := ⟨fun _ => ground c a,fun _ _ => rfl,fun p => everywhere c a p.val⟩
  map_one' := Subtype.ext (funext fun _ => map_one (ground c))
  map_mul' a b := Subtype.ext (funext fun _ => map_mul (ground c) a b)
  map_zero' := Subtype.ext (funext fun _ => map_zero (ground c))
  map_add' a b := Subtype.ext (funext fun _ => map_add (ground c) a b)

def scalars : K →+* (scheme c).ringCatSheaf.obj.obj (op ⊤) := constants c ⊤

def Hzero (M : (scheme c).Modules) : ModuleCat K := sectionsK (scalars c) M

theorem equal_hzero (M N : (scheme c).Modules) (e : M ≅ N) :
    Module.finrank K (Hzero c M) = Module.finrank K (Hzero c N) :=
  (isoK (scalars c) e).toLinearEquiv.finrank_eq

end Quintic
end ThetaSquare
