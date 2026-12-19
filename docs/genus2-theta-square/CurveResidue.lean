import BasicUnit

/-! Read a function on any open at a point of the smooth completed curve. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
open ThetaSquare.Geometric Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] placeTopology schemeSmooth integral_curve
variable {V : (scheme c).Opens}

def cEval (p : Points c) (h : placeOf c p ∈ V) : Γ(scheme c, V) →+* K :=
  openValue (baseMap c) (curvePoint c p)
    (show place _ (curvePoint c p) ∈ V by rw [curve_place]; exact h)

def regularConstant (V : (scheme c).Opens) (a : K) : Γ(scheme c, V) :=
  ⟨fun _ => ground c a,fun _ _ => rfl,fun p => everywhere c a p.val⟩

theorem cEval_const (p : Points c) (h : placeOf c p ∈ V) (t : K) :
    cEval c p h (regularConstant c V t) = t := by
  have m : place (baseMap c) (curvePoint c p) ∈ V := by rw [curve_place]; exact h
  have e : scalar (baseMap c) = scalars c := scalar_pull (X := scheme c) (scalars c)
  have a := openValue_restrict (baseMap c) (curvePoint c p) m
    (show V ≤ ⊤ from le_top) (scalars c t)
  refine a.trans ?_
  rw [openValue_top,← e]
  exact value_scalar (baseMap c) (curvePoint c p) t

theorem cEval_unit (p : Points c) (h : placeOf c p ∈ V)
    (s : Γ(scheme c, V)) (a : cEval c p h s ≠ 0) :
    Chart.UnitAt (stalkRing c (placeOf c p)) (s.val ⟨_,h⟩) := by
  have m : place (baseMap c) (curvePoint c p) ∈ V := by rw [curve_place]; exact h
  have k := (openValue_ne (baseMap c) (curvePoint c p) m s).mpr a
  rw [curve_place] at k
  exact unit_basic (X := curve c) (stalkRing c) (genericPoint c) (cover c) _ h s k

theorem cEval_ext {s t : Γ(scheme c, V)}
    (e : ∀ p (h : placeOf c p ∈ V), cEval c p h s = cEval c p h t) : s = t := by
  apply openValue_ext (baseMap c)
  intro p hp
  obtain ⟨q,rfl⟩ := curve_surj c p
  exact e q (by rwa [curve_place] at hp)

theorem cEval_polynomial (p : Aff c) (h : placeOf c (some p) ∈ V)
    (s : Γ(scheme c, V)) (b : R c) (e : s.val ⟨_,h⟩ = inc c b) :
    cEval c (some p) h s = atPoint c p b := by
  by_contra n
  let t := atPoint c p b
  let r : Γ(scheme c, V) := regularConstant c V t
  have d : cEval c (some p) h r = t := cEval_const c _ _ t
  have u := cEval_unit c _ h (show Γ(scheme c, V) from s - r)
    (by rw [map_sub,d]; exact sub_ne_zero.mpr n)
  change Chart.UnitAt _ (s.val ⟨_,h⟩ - inc c (i c (C t))) at u
  rw [e,← map_sub] at u
  have a := (Chart.avoids (FF c) (⟨_,RingHom.ker_isPrime (atPoint c p)⟩ : FinitePlace c)
    (b - i c (C t))).mpr u
  apply a
  apply RingHom.mem_ker.mpr
  rw [map_sub]
  exact sub_eq_zero.mpr (show t = atPoint c p (i c (C t)) by simp [atPoint,i])

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.cEval_polynomial
