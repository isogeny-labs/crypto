import Divisors

/-! Extend Frobenius from individual points to divisors and degree-zero classes. -/
namespace ThetaWitness
open Lean.Grind ThetaCover ThetaCover.Sheets

variable {g : Diagram} {d : Fin 3}

namespace SheetMap
variable {L : Type} [IntModule L]

/-- The image of the first sheet can have different offsets over different
    base points. Rotate by the signed sheet index for the other two. -/
def transport (d : Fin 3) (first : L → Sheets L) (x : Sheets L) : Sheets L :=
  let a := first x.1
  let b := first x.2.1
  let c := first x.2.2
  if d = 1 then sum (sum a (rotate (rotate b))) (rotate c)
  else sum (sum a (rotate b)) (rotate (rotate c))

theorem turn (first : L → Sheets L) (x : Sheets L) :
    transport d first (rotate x) =
      if d = 1 then rotate (transport d first x)
      else rotate (rotate (transport d first x)) := by
  by_cases e : d = 1 <;>
    simp only [transport,e,ite_true,ite_false,rotate,sum,Prod.mk.injEq] <;> grind

theorem reverse (first : L → Sheets L) (x : Sheets L) :
    transport d first (if d = 1 then rotate x else rotate (rotate x)) =
      rotate (transport d first x) := by
  by_cases e : d = 1 <;> simp only [e,ite_true,ite_false,turn]
  rfl

theorem total (first : L → Sheets L) (a : L) :
    transport d first (diag a) = diag ((first a).1+(first a).2.1+(first a).2.2) := by
  by_cases e : d = 1 <;>
    simp only [transport,e,ite_true,ite_false,rotate,sum,diag,Prod.mk.injEq] <;> grind

end SheetMap

open SheetMap

/-- A copy of the base divisor group in sheet j. -/
def sheetAxis {L : Type} [IntModule L] (j : Fin 3) (a : L) : Sheets L :=
  if j = 0 then (a,0,0) else if j = 1 then (0,a,0) else (0,0,a)

/-- The free abelian group property of point divisors. -/
structure PointDivisors (h : Divisors g) where
  X : Type
  pt : X → h.L
  unit : ∀ x, h.deg (pt x) = 1
  extend : {Y : Type} → [IntModule Y] → (X → Y) → h.L → Y
  plus : ∀ {Y : Type} [IntModule Y] (f : X → Y) a b,
    extend f (a+b) = extend f a + extend f b
  onPoint : ∀ {Y : Type} [IntModule Y] (f : X → Y) x, extend f (pt x) = f x
  generate : ∀ P : h.L → Prop, P 0 → (∀ x, P (pt x)) →
    (∀ a b, P a → P b → P (a-b)) → ∀ a, P a

namespace PointDivisors
variable {h : Divisors g} (s : PointDivisors h)

theorem determine {Y : Type} [IntModule Y] {f t : h.L → Y}
    (af : ∀ a b, f (a+b) = f a + f b) (at' : ∀ a b, t (a+b) = t a + t b)
    (onPt : ∀ x, f (s.pt x) = t (s.pt x)) : ∀ a, f a = t a := by
  apply s.generate (fun a => f a = t a) ((Diagram.mapZero af).trans (Diagram.mapZero at').symm) onPt
  intro a b ha hb
  rw [AddCommGroup.sub_eq_add_neg,af,at',Diagram.mapNeg af,Diagram.mapNeg at',ha,hb]

def evaluate {Y : Type} [IntModule Y] (f : s.X → Fin 3 → Y) (x : Sheets h.L) :=
  s.extend (fun a => f a 0) x.1 + s.extend (fun a => f a 1) x.2.1 +
    s.extend (fun a => f a 2) x.2.2

theorem evalAdd {Y : Type} [IntModule Y] (f : s.X → Fin 3 → Y) (x y : Sheets h.L) :
    s.evaluate f (sum x y) = s.evaluate f x + s.evaluate f y := by
  simp only [evaluate,sum,s.plus]
  grind

theorem evalAxis {Y : Type} [IntModule Y] (f : s.X → Fin 3 → Y) (j : Fin 3) (x : s.X) :
    s.evaluate f (sheetAxis j (s.pt x)) = f x j := by
  have z (u : s.X → Y) : s.extend u 0 = 0 := Diagram.mapZero (s.plus u)
  have e : j = 0 ∨ j = 1 ∨ j = 2 := by omega
  rcases e with rfl|rfl|rfl <;> simp [evaluate,sheetAxis,z,s.onPoint] <;> grind

def first (f : s.X → s.X) (k : s.X → Fin 3) (a : h.L) : Sheets h.L :=
  (s.extend (fun x => (sheetAxis (k x) (s.pt (f x))).1) a,
   s.extend (fun x => (sheetAxis (k x) (s.pt (f x))).2.1) a,
   s.extend (fun x => (sheetAxis (k x) (s.pt (f x))).2.2) a)

variable (f : s.X → s.X) (k : s.X → Fin 3)

theorem firstPoint (x : s.X) :
    s.first f k (s.pt x) = sheetAxis (k x) (s.pt (f x)) := by
  simp only [first,s.onPoint]

theorem firstAdd (a b : h.L) :
    s.first f k (a+b) = sum (s.first f k a) (s.first f k b) := by
  simp only [first,s.plus,sum]

theorem firstZero : s.first f k 0 = diag 0 := by
  have z (u : s.X → h.L) : s.extend u 0 = 0 := Diagram.mapZero (s.plus u)
  simp only [first,z,diag]

theorem axisDegree (j : Fin 3) (a : h.L) : degree h.deg (sheetAxis j a) = h.deg a := by
  have z := h.add 0 0
  rw [AddCommMonoid.zero_add] at z
  unfold sheetAxis
  (split <;> try split) <;> simp only [degree] <;> omega

theorem degreeFirst (a : h.L) : degree h.deg (s.first f k a) = h.deg a := by
  refine s.determine (f:=fun b => degree h.deg (s.first f k b)) ?_ h.add ?_ a
  · intro b c
    rw [s.firstAdd,Sheets.total h.add]
  · intro x
    rw [s.firstPoint,axisDegree,s.unit,s.unit]

theorem axisAdd (j : Fin 3) (a b : h.L) :
    sheetAxis j (a+b) = sum (sheetAxis j a) (sheetAxis j b) := by
  unfold sheetAxis
  (split <;> try split) <;> simp only [sum,AddCommMonoid.zero_add]

theorem transportAdd (a b : Sheets h.L) : transport d (s.first f k) (sum a b) =
    sum (transport d (s.first f k) a) (transport d (s.first f k) b) := by
  by_cases e : d = 1 <;>
    simp only [transport,e,ite_true,ite_false,sum,s.firstAdd,rotate,Prod.mk.injEq] <;> grind

theorem single (hd : d ≠ 0) (j : Fin 3) (x : s.X) :
    transport d (s.first f k) (sheetAxis j (s.pt x)) =
      sheetAxis (k x + d*j) (s.pt (f x)) := by
  have c : ∀ a : Fin 3, a = 0 ∨ a = 1 ∨ a = 2 := by decide
  have e : d = 1 ∨ d = 2 := by omega
  rcases e with rfl|rfl <;> rcases c j with rfl|rfl|rfl <;>
    rcases c (k x) with a|a|a <;>
    simp [transport,sheetAxis,s.firstPoint,s.firstZero,a,rotate,sum,diag,
      AddCommMonoid.zero_add,AddCommMonoid.add_zero]

end PointDivisors

/-- Values of the two Abel maps on geometric points. The origin used
    to evaluate a point need not be rational. Its change contributes
    a single constant on each curve, independent of point and sheet. -/
structure PointAction (h : Divisors g) (d : Fin 3) (F : g.Z → g.Z) (FA : g.A → g.A) where
  s : PointDivisors h
  step : s.X → s.X
  offset : s.X → Fin 3
  hd : d ≠ 0
  fAdd : ∀ x y, F (x+y) = F x + F y
  faAdd : ∀ x y, FA (x+y) = FA x + FA y
  lower : s.X → g.A
  upper : s.X → Fin 3 → g.Z
  baseShift : g.A
  coverShift : g.Z
  basePoint : ∀ x, lower (step x) = FA (lower x) + baseShift
  coverPoint : ∀ x j, upper (step x) (offset x + d*j) = F (upper x j) + coverShift
  lowerClass : ∀ a, h.deg a = 0 → h.down a = s.extend lower a
  upperClass : ∀ a, degree h.deg a = 0 → h.up a = s.evaluate upper a

namespace PointAction
variable {h : Divisors g} {F : g.Z → g.Z} {FA : g.A → g.A} (r : PointAction h d F FA)

abbrev first := r.s.first r.step r.offset

theorem degreeFirst (a : h.L) : degree h.deg (r.first a) = h.deg a :=
  r.s.degreeFirst _ _ a

theorem degreeTransport (x : Sheets h.L) :
    degree h.deg (transport d r.first x) = degree h.deg x := by
  have a := r.degreeFirst x.1
  have b := r.degreeFirst x.2.1
  have c := r.degreeFirst x.2.2
  unfold degree at *
  unfold transport
  split <;> simp only [sum,rotate,h.add] <;> omega

def push (a : h.L) := (r.first a).1+(r.first a).2.1+(r.first a).2.2

theorem pushDegree (a : h.L) : h.deg (r.push a) = h.deg a := by
  rw [push,h.add,h.add]
  exact r.degreeFirst a

theorem pushPoint (x : r.s.X) : r.push (r.s.pt x) = r.s.pt (r.step x) := by
  unfold push first
  rw [r.s.firstPoint]
  unfold sheetAxis
  (split <;> try split) <;> simp only [AddCommMonoid.zero_add,AddCommMonoid.add_zero]

theorem pushAdd (a b : h.L) : r.push (a+b) = r.push a + r.push b := by
  simp only [push,first,r.s.firstAdd,sum]
  grind

theorem lowerAffine (a : h.L) :
    r.s.extend r.lower (r.push a) = FA (r.s.extend r.lower a) + h.deg a • r.baseShift := by
  refine r.s.determine (f:=fun b => r.s.extend r.lower (r.push b))
    (t:=fun b => FA (r.s.extend r.lower b) + h.deg b • r.baseShift) ?_ ?_ ?_ a
  · intro b c
    rw [r.pushAdd,r.s.plus]
  · intro b c
    rw [r.s.plus,r.faAdd,h.add,IntModule.add_zsmul]
    grind
  · intro x
    rw [r.pushPoint,r.s.onPoint,r.s.onPoint,r.s.unit,IntModule.one_zsmul,r.basePoint]

include r in
theorem add (a b : h.L) (ha : h.deg a = 0) (hb : h.deg b = 0) :
    h.down (a+b) = h.down a + h.down b := by
  rw [r.lowerClass _ (by rw [h.add,ha,hb]; rfl),r.lowerClass _ ha,r.lowerClass _ hb,r.s.plus]

theorem downstairs (a : h.L) (ha : h.deg a = 0) : h.down (r.push a) = FA (h.down a) := by
  rw [r.lowerClass _ ((r.pushDegree a).trans ha),r.lowerClass _ ha,r.lowerAffine,ha,
    IntModule.zero_zsmul,AddCommMonoid.add_zero]

theorem axisAffine (j : Fin 3) (a : h.L) :
    r.s.evaluate r.upper (transport d r.first (sheetAxis j a)) =
      F (r.s.evaluate r.upper (sheetAxis j a)) + h.deg a • r.coverShift := by
  refine r.s.determine (f:=fun b => r.s.evaluate r.upper (transport d r.first (sheetAxis j b)))
    (t:=fun b => F (r.s.evaluate r.upper (sheetAxis j b)) + h.deg b • r.coverShift) ?_ ?_ ?_ a
  · intro b c
    rw [PointDivisors.axisAdd,first,r.s.transportAdd,r.s.evalAdd]
  · intro b c
    rw [PointDivisors.axisAdd,r.s.evalAdd,r.fAdd,h.add,IntModule.add_zsmul]
    grind
  · intro x
    rw [first,r.s.single _ _ r.hd,r.s.evalAxis,r.s.evalAxis,r.s.unit,
      IntModule.one_zsmul,r.coverPoint]

theorem upperAffine (x : Sheets h.L) :
    r.s.evaluate r.upper (transport d r.first x) =
      F (r.s.evaluate r.upper x) + degree h.deg x • r.coverShift := by
  obtain ⟨a,b,c⟩ := x
  have e : sum (sum (sheetAxis 0 a) (sheetAxis 1 b)) (sheetAxis 2 c) = (a,b,c) := by
    simp [sum,sheetAxis,AddCommMonoid.zero_add,AddCommMonoid.add_zero]
  have split (x y : Sheets h.L) :
      transport d r.first (sum x y) =
        sum (transport d r.first x) (transport d r.first y) :=
    r.s.transportAdd _ _ x y
  change _ = _ + (h.deg a + h.deg b + h.deg c) • r.coverShift
  rw [← e]
  simp only [split,r.s.evalAdd,r.axisAffine,r.fAdd,IntModule.add_zsmul]
  grind

theorem upstairs (x : Sheets h.L) (hx : degree h.deg x = 0) :
    h.up (transport d r.first x) = F (h.up x) := by
  rw [r.upperClass _ ((r.degreeTransport x).trans hx),r.upperClass _ hx,
    r.upperAffine,hx,IntModule.zero_zsmul,AddCommMonoid.add_zero]

end PointAction

#print axioms SheetMap.turn
#print axioms SheetMap.reverse
#print axioms SheetMap.total
#print axioms PointDivisors.determine
#print axioms PointDivisors.evalAdd
#print axioms PointDivisors.evalAxis
#print axioms PointDivisors.firstPoint
#print axioms PointDivisors.firstAdd
#print axioms PointDivisors.firstZero
#print axioms PointDivisors.axisDegree
#print axioms PointDivisors.degreeFirst
#print axioms PointDivisors.axisAdd
#print axioms PointDivisors.transportAdd
#print axioms PointDivisors.single
#print axioms PointAction.degreeFirst
#print axioms PointAction.degreeTransport
#print axioms PointAction.pushDegree
#print axioms PointAction.pushPoint
#print axioms PointAction.pushAdd
#print axioms PointAction.lowerAffine
#print axioms PointAction.add
#print axioms PointAction.downstairs
#print axioms PointAction.axisAffine
#print axioms PointAction.upperAffine
#print axioms PointAction.upstairs

end ThetaWitness
