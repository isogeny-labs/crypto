import LineModules
import ModuleSections
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) (M : (scheme c).Modules) (T : Frames M)

/-- The regular coordinates of a section in a scheme trivialization. -/
def values (i : curve c) (U : Opens (curve c)) (h : U ≤ T.chart i) :
    Sec (ust M) U ≃ sectionsOn c 0 U :=
  (T.frame i |>.app U h).toEquiv.trans (unitEquiv c U)

theorem values_mul (i : curve c) (U : Opens (curve c)) (h : U ≤ T.chart i)
    (r : (scheme c).ringCatSheaf.obj.obj (op U)) (s : M.val.obj (op U)) (p : U) :
    (values c M T i U h (r • s)).val p =
      (unitEquiv c U r).val p * (values c M T i U h s).val p :=
  congrArg (fun f : ringOn (stalkRing c) U => f.val p) (((T.frame i).app U h).map_smul r s)

def framed : Coordinates (c := c) (ust M) where
  chart := T.chart
  center := T.center
  coord := values c M T
  restrict i U V a b s := congrArg (unitEquiv c V) ((T.frame i).natural b a s)
  linear i j U a b s t r h := by
    let f : (scheme c).ringCatSheaf.obj.obj (op U) := (unitEquiv c U).symm r
    let u : M.val.obj (op U) := s
    have k : t = (show Sec (ust M) U from f • u) := by
      apply (values c M T i U a).injective
      apply Subtype.ext
      funext p
      exact (h p).trans (values_mul c M T i U a f u p).symm
    rw [k]
    exact values_mul c M T j U b f u

end ThetaSquare.Quintic
