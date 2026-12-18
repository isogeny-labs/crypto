import ImageDual
import LocalRings

/-! Local multiplicities of the projection from the ordinary image.
    Use translated parameters at the three points x, q₇(x), [7]x. -/
namespace ThetaWitness.SevenFactor.Image
open Lean.Grind

/-- Positive order is preserved by a local pullback of nonzero functions.
    We do not assume a ramification index or a simple zero upstairs. -/
structure LocalPull {K E : Type} [Field K] [Field E]
    (v : LocalOrder K) (w : LocalOrder E) where
  act : K → E
  nonzero : ∀ u, u ≠ 0 → act u ≠ 0
  mul : ∀ u t, u ≠ 0 → t ≠ 0 → act (u*t) = act u * act t
  positive : ∀ u, u ≠ 0 → 0 < v.ord u → 0 < w.ord (act u)

namespace LocalPull
variable {K E : Type} [Field K] [Field E] {v : LocalOrder K} {w : LocalOrder E}
  (h : LocalPull v w)

theorem simple {u : K} (nu : u ≠ 0) (pos : 0 < v.ord u)
    (one : w.ord (h.act u) = 1) : v.ord u = 1 := by
  obtain ⟨t,nt,et⟩ := v.uniformizer
  by_cases e : v.ord u ≤ 1
  · omega
  have hi : t⁻¹ ≠ 0 := fun eq => nt (Field.inv_eq_zero_iff.mp eq)
  have n : u*t⁻¹ ≠ 0 := fun eq => hi ((Field.of_mul_eq_zero eq).resolve_left nu)
  have o : 0 < v.ord (u*t⁻¹) := by rw [v.mul nu hi,v.inv nt]; omega
  have b := h.positive _ n o
  have a := h.positive _ nt (by omega)
  have eq : u*t⁻¹*t = u := by rw [Semiring.mul_assoc,Field.inv_mul_cancel nt,Semiring.mul_one]
  have l := congrArg (fun z => w.ord (h.act z)) eq
  change w.ord (h.act (u*t⁻¹*t)) = w.ord (h.act u) at l
  rw [h.mul _ _ n nt,w.mul (h.nonzero _ n) (h.nonzero _ nt)] at l
  omega

end LocalPull

/-- A uniformizer for the elliptic group at the origin after translation.
    The linear part of addition is initially arbitrary. The restrictions
    to the two axes and a normalized parameter determine its coefficients. -/
structure Parameter {K k : Type} [Field K] [Field k] (v : LocalOrder K) where
  t : K
  nt : t ≠ 0
  order : v.ord t = 1
  linear : K → k
  unit : linear t = 1
  zero : linear 0 = 0
  high : ∀ u, u ≠ 0 → 1 < v.ord u → linear u = 0
  plus : K → K → K
  left : plus 0 t = t
  right : plus t 0 = t
  l : k
  r : k
  tangent : ∀ u w, (u = 0 ∨ 0 < v.ord u) → (w = 0 ∨ 0 < v.ord w) →
    linear (plus u w) = l * linear u + r * linear w
  closed : ∀ u, (u = 0 ∨ 0 < v.ord u) → plus u t = 0 ∨ 0 < v.ord (plus u t)

namespace Parameter
attribute [local instance] Semiring.natCast
variable {K k : Type} [Field K] [Field k] {v : LocalOrder K} (j : Parameter (k:=k) v)

def times : Nat → K
  | 0 => 0
  | n+1 => j.plus (times n) j.t

theorem slope (n : Nat) :
    (j.times n = 0 ∨ 0 < v.ord (j.times n)) ∧ j.linear (j.times n) = (n:k) := by
  have o : 0 < v.ord j.t := by rw [j.order]; decide
  have l := j.tangent j.t 0 (.inr o) (.inl rfl)
  have r := j.tangent 0 j.t (.inl rfl) (.inr o)
  rw [j.right,j.unit,j.zero] at l
  rw [j.left,j.unit,j.zero] at r
  induction n with
  | zero =>
    rw [times,j.zero,Semiring.natCast_zero]
    exact ⟨.inl rfl,rfl⟩
  | succ n ih =>
    rw [times]
    refine ⟨j.closed _ ih.1,?_⟩
    rw [j.tangent _ _ ih.1 (.inr o),j.unit,ih.2,Semiring.natCast_succ]
    grind

theorem simpleSeven (char : (1638609503:k) = 0) : v.ord (j.times 7) = 1 := by
  have nz : (7:k) ≠ 0 := by
    intro h
    have e : (234087072:k)*7 = 1638609503 + 1 := by
      rw [Semiring.ofNat_eq_natCast 234087072,Semiring.ofNat_eq_natCast 7,
        Semiring.ofNat_eq_natCast 1638609503,← Semiring.natCast_mul,
        ← Semiring.natCast_succ]
    rw [h,char,Semiring.mul_zero,AddCommMonoid.zero_add] at e
    exact Field.zero_ne_one e
  obtain ⟨pos,eq⟩ := j.slope 7
  have ne : j.linear (j.times 7) ≠ 0 := by rw [eq,← Semiring.ofNat_eq_natCast]; exact nz
  have n : j.times 7 ≠ 0 := fun e => ne ((congrArg j.linear e).trans j.zero)
  have pp := pos.resolve_left n
  have bound : ¬1 < v.ord (j.times 7) := fun h => ne (j.high _ n h)
  omega

end Parameter

/-- The local maps in translated coordinates. K and E can be fields of
    Laurent series at the origins. The parameter and chain identity refer
    to a ∘ q₇ = [7] on the source elliptic axis. -/
structure Composite (e : Int) where
  K : Type
  E : Type
  k : Type
  [fK : Field K]
  [fE : Field E]
  [fk : Field k]
  char : (1638609503:k) = 0
  source : LocalOrder K
  image : LocalOrder E
  coord : Parameter (k:=k) source
  projection : LocalPull source image
  chart : LocalPull image source
  chain : chart.act (projection.act coord.t) = coord.times 7
  index : image.ord (projection.act coord.t) = e

attribute [local instance] Composite.fK Composite.fE Composite.fk

theorem Composite.one {e : Int} (c : Composite e) : e = 1 := by
  rw [← c.index]
  apply c.chart.simple (c.projection.nonzero _ c.coord.nt)
    (c.projection.positive _ c.coord.nt (by rw [c.coord.order]; decide))
  rw [c.chain]
  exact c.coord.simpleSeven c.char

variable {X : Type} [IntModule X] {F : X → X} (r : SevenFactor F)

/-- For each axis, the pullback of a point divisor is summed with
    local multiplicities. No multiplicities or fiber sizes are fixed. -/
structure WeightedPull (t : X → Image r) where
  weight : Bool → Image r → Int
  atLift : ∀ (side : Bool) (x : X), r.P x = (if side then x else 0) →
    Nonempty (Composite (weight side (point r x)))
  formula : ∀ (side : Bool) (x : X), r.P x = (if side then x else 0) →
    ∀ {m n : Nat} (u : Fin m → Image r) (v : Fin n → Image r),
      labels r side x u → labels r side 0 v →
      t x + total (fun i => weight side (v i) • v i) =
        total (fun i => weight side (u i) • u i)

namespace WeightedPull
variable {r} {t : X → Image r} (g : WeightedPull r t)
include g

theorem unramified (idem : ∀ x, r.P (r.P x) = r.P x) (side : Bool) (z : Image r)
    (hz : proj r z = (if side then z else 0)) : g.weight side z = 1 := by
  have ex : ∃ x, r.P x = (if side then x else 0) ∧ point r x = z := by
    cases side
    · exact (opposite r idem z).mp hz
    · exact (axis r idem z).mp hz
  obtain ⟨x,hx,rfl⟩ := ex
  obtain ⟨c⟩ := g.atLift side x hx
  exact c.one

theorem reduce (idem : ∀ x, r.P (r.P x) = r.P x) {side : Bool} {x : X}
    {n : Nat} {b : Fin n → Image r} (h : labels r side x b) :
    (fun i => g.weight side (b i) • b i) = b := by
  funext i
  have mem := ((h.2 _).mpr ⟨i,rfl⟩).2
  rw [g.unramified idem side (b i) mem,IntModule.one_zsmul]

theorem abel (idem : ∀ x, r.P (r.P x) = r.P x) : AbelPull r t := by
  intro side x hx m n u v hu hv
  have e := g.formula side x hx u v hu hv
  rw [g.reduce idem hu,g.reduce idem hv] at e
  exact e

end WeightedPull

#print axioms LocalPull.simple
#print axioms Parameter.slope
#print axioms Parameter.simpleSeven
#print axioms Composite.one
#print axioms WeightedPull.unramified
#print axioms WeightedPull.reduce
#print axioms WeightedPull.abel

end ThetaWitness.SevenFactor.Image
