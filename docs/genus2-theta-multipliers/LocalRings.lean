import PointAction

/-! An integer order is characterized by its regular elements and
    normalization. Only the multiplicative group of nonzero functions is used. -/
namespace ThetaWitness
open Lean.Grind ThetaCover ThetaCover.Sheets SheetMap

structure LocalOrder (K : Type) [Field K] where
  ord : K → Int
  mul : ∀ {x y}, x ≠ 0 → y ≠ 0 → ord (x*y) = ord x + ord y
  uniformizer : ∃ t, t ≠ 0 ∧ ord t = 1

namespace LocalOrder
variable {K : Type} [Field K] (v w : LocalOrder K)

theorem atOne : v.ord 1 = 0 := by
  have u : (1 : K) ≠ 0 := Ne.symm Field.zero_ne_one
  have e := v.mul u u
  rw [Semiring.one_mul] at e
  omega

theorem inv {x : K} (hx : x ≠ 0) : v.ord x⁻¹ = -v.ord x := by
  have e := v.mul hx (show x⁻¹ ≠ 0 from fun z => hx (Field.inv_eq_zero_iff.mp z))
  rw [Field.mul_inv_cancel hx,v.atOne] at e
  omega

private theorem product {x y : K} (hx : x ≠ 0) (hy : y ≠ 0) :
    x*y ≠ 0 := fun e => hy ((Field.of_mul_eq_zero e).resolve_left hx)

/-- Test the quotient to compare orders. -/
theorem monotone (reg : ∀ u, u ≠ 0 → 0 ≤ v.ord u → 0 ≤ w.ord u)
    {x y : K} (hx : x ≠ 0) (hy : y ≠ 0) (le : v.ord x ≤ v.ord y) :
    w.ord x ≤ w.ord y := by
  have hi : x⁻¹ ≠ 0 := fun z => hx (Field.inv_eq_zero_iff.mp z)
  have eq := reg (y*x⁻¹) (product hy hi)
  rw [v.mul hy hi,v.inv hx,w.mul hy hi,w.inv hx] at eq
  omega

theorem same (reg : ∀ u, u ≠ 0 → 0 ≤ v.ord u → 0 ≤ w.ord u)
    {x y : K} (hx : x ≠ 0) (hy : y ≠ 0) (e : v.ord x = v.ord y) :
    w.ord x = w.ord y :=
  Int.le_antisymm (v.monotone w reg hx hy (Int.le_of_eq e))
    (v.monotone w reg hy hx (Int.le_of_eq e.symm))

/-- All possible changes of scale are fixed by the value on a uniformizer. -/
theorem scale (reg : ∀ u, u ≠ 0 → 0 ≤ v.ord u → 0 ≤ w.ord u)
    {t : K} (ht : t ≠ 0) (one : v.ord t = 1) {u : K} (hu : u ≠ 0) :
    w.ord u = v.ord u * w.ord t := by
  have pos (n : Nat) : ∃ x, x ≠ 0 ∧ v.ord x = n ∧ w.ord x = (n:Int)*w.ord t := by
    induction n with
    | zero => exact ⟨1,Ne.symm Field.zero_ne_one,by rw [v.atOne]; rfl,
        by rw [w.atOne,Int.natCast_zero,Int.zero_mul]⟩
    | succ n ih =>
      obtain ⟨x,hx,e,g⟩ := ih
      refine ⟨x*t,product hx ht,?_,?_⟩
      · rw [v.mul hx ht,e,one]; omega
      rw [w.mul hx ht,g,Int.natCast_succ,Int.add_mul,Int.one_mul]
  have aux (x : K) (hx : x ≠ 0) (a : 0 ≤ v.ord x) :
      w.ord x = v.ord x * w.ord t := by
    obtain ⟨y,hy,e,g⟩ := pos (v.ord x).toNat
    rw [Int.toNat_of_nonneg a] at e g
    exact (v.same w reg hx hy e.symm).trans g
  by_cases a : 0 ≤ v.ord u
  · exact aux u hu a
  have hi : u⁻¹ ≠ 0 := fun z => hu (Field.inv_eq_zero_iff.mp z)
  have e := aux u⁻¹ hi (by rw [v.inv hu]; omega)
  rw [v.inv hu,w.inv hu,Int.neg_mul] at e
  omega

theorem unique (reg : ∀ u, u ≠ 0 → 0 ≤ v.ord u → 0 ≤ w.ord u)
    {u : K} (hu : u ≠ 0) : w.ord u = v.ord u := by
  obtain ⟨t,ht,one⟩ := v.uniformizer
  obtain ⟨x,hx,unit⟩ := w.uniformizer
  have vx : 1 ≤ v.ord x := by
    apply Classical.byContradiction
    intro bad
    have e := v.monotone w reg hx (Ne.symm Field.zero_ne_one) (by rw [v.atOne]; omega)
    rw [w.atOne] at e
    omega
  have upper := v.monotone w reg ht hx (by omega)
  have lower := reg t ht (by omega)
  have wt : w.ord t = 1 := by
    have e := v.scale w reg ht one hx
    by_cases z : w.ord t = 0
    · rw [z,Int.mul_zero] at e
      omega
    omega
  rw [v.scale w reg ht one hu,wt,Int.mul_one]

end LocalOrder

variable {g : Diagram} {d : Fin 3}

namespace PointDivisors
variable {h : Divisors g} (s : PointDivisors h)

open Classical in
noncomputable def coeff (x : s.X) (a : h.L) : Int :=
  s.extend (fun y => if y = x then (1:Int) else 0) a

theorem coeffAdd (x : s.X) (a b : h.L) :
    s.coeff x (a+b) = s.coeff x a + s.coeff x b := s.plus _ _ _

open Classical in
theorem coeffPoint (x y : s.X) : s.coeff x (s.pt y) = if y = x then 1 else 0 := by
  rw [coeff,s.onPoint]

open Classical in
noncomputable def mask (xs : List s.X) (a : h.L) :=
  s.extend (fun x => if x ∈ xs then s.pt x else 0) a

theorem maskAdd (xs : List s.X) (a b : h.L) :
    s.mask xs (a+b) = s.mask xs a + s.mask xs b := s.plus _ _ _

theorem finiteSupport (a : h.L) :
    ∃ l : List s.X, ∀ xs : List s.X, (∀ x ∈ l, x ∈ xs) → s.mask xs a = a := by
  classical
  refine s.generate (fun b => ∃ l : List s.X, ∀ xs : List s.X,
    (∀ x ∈ l, x ∈ xs) → s.mask xs b = b) ?_ ?_ ?_ a
  · exact ⟨[],fun xs _ => Diagram.mapZero (s.maskAdd xs)⟩
  · intro x
    refine ⟨[x],fun xs hxs => ?_⟩
    rw [mask,s.onPoint,ite_eq_left (hxs x (by simp))]
  · rintro a b ⟨l,hl⟩ ⟨m,hm⟩
    refine ⟨l++m,fun xs hxs => ?_⟩
    rw [AddCommGroup.sub_eq_add_neg,s.maskAdd,Diagram.mapNeg (s.maskAdd xs),
      hl xs (fun x hx => hxs x (List.mem_append_left _ hx)),
      hm xs (fun x hx => hxs x (List.mem_append_right _ hx))]

theorem maskStep (x : s.X) (xs : List s.X) (e : x ∉ xs) (a : h.L) :
    s.mask (x::xs) a = s.coeff x a • s.pt x + s.mask xs a := by
  classical
  refine s.determine (t:=fun b => s.coeff x b • s.pt x + s.mask xs b)
    (s.maskAdd _) ?_ ?_ a
  · intro b c
    rw [s.coeffAdd,IntModule.add_zsmul,s.maskAdd]
    grind
  · intro y
    rw [mask,mask,s.onPoint,s.onPoint,s.coeffPoint]
    by_cases k : y = x
    · subst y
      simp [e,IntModule.one_zsmul,AddCommMonoid.add_zero]
    simp [k,IntModule.zero_zsmul,AddCommMonoid.zero_add]

theorem coeffZero (a : h.L) (e : ∀ x, s.coeff x a = 0) : a = 0 := by
  classical
  obtain ⟨l,hl⟩ := s.finiteSupport a
  have z : ∀ xs, s.mask xs a = 0 := by
    intro xs
    induction xs with
    | nil =>
      have q : ∀ b, s.mask [] b = (0:h.L) := by
        refine s.determine (t:=fun _ => 0) (s.maskAdd _) ?_ ?_
        · intro _ _; exact (AddCommMonoid.zero_add _).symm
        intro x
        simp [mask,s.onPoint]
      exact q a
    | cons x xs ih =>
      by_cases k : x ∈ xs
      · have m : ∀ b, s.mask (x::xs) b = s.mask xs b := by
          refine s.determine (s.maskAdd _) (s.maskAdd _) ?_
          intro y
          rw [mask,mask,s.onPoint,s.onPoint]
          by_cases p : y = x
          · subst y
            simp [k]
          simp [p]
        rw [m,ih]
      rw [s.maskStep x xs k,e,IntModule.zero_zsmul,ih,AddCommMonoid.zero_add]
  exact (hl l (fun _ p => p)).symm.trans (z l)

theorem coeffExt {a b : h.L} (e : ∀ x, s.coeff x a = s.coeff x b) : a = b := by
  have z : a-b = 0 := by
    apply s.coeffZero
    intro x
    rw [AddCommGroup.sub_eq_add_neg,s.coeffAdd,Diagram.mapNeg (s.coeffAdd x),e]
    omega
  grind

end PointDivisors

namespace PointDivisors
variable {h : Divisors g} (s : PointDivisors h)

noncomputable def atSheet (x : s.X) (j : Fin 3) (a : Sheets h.L) : Int :=
  s.coeff x (if j = 0 then a.1 else if j = 1 then a.2.1 else a.2.2)

theorem sheetAdd (x : s.X) (j : Fin 3) (a b : Sheets h.L) :
    s.atSheet x j (sum a b) = s.atSheet x j a + s.atSheet x j b := by
  unfold atSheet
  (split <;> try split) <;> exact s.coeffAdd _ _ _

open Classical in
theorem sheetSingle (x y : s.X) (j i : Fin 3) :
    s.atSheet x j (sheetAxis i (s.pt y)) = if y = x ∧ i = j then 1 else 0 := by
  have c : ∀ b : Fin 3, b = 0 ∨ b = 1 ∨ b = 2 := by decide
  have z := Diagram.mapZero (s.coeffAdd x)
  rcases c i with rfl|rfl|rfl <;> rcases c j with rfl|rfl|rfl <;>
    simp [atSheet,sheetAxis,s.coeffPoint,z]

theorem sheetExt {a b : Sheets h.L} (e : ∀ x j, s.atSheet x j a = s.atSheet x j b) :
    a = b :=
  Prod.ext (s.coeffExt (fun x => e x 0)) (Prod.ext
    (s.coeffExt (fun x => e x 1)) (s.coeffExt (fun x => e x 2)))

end PointDivisors

namespace PointAction
variable {h : Divisors g} {F : g.Z → g.Z} {FA : g.A → g.A}
  (r : PointAction h d F FA)

def index (x : r.s.X) (j : Fin 3) := r.offset x + d*j

theorem indexInj (x : r.s.X) : Function.Injective (r.index x) := by
  have cancel : ∀ b k i j : Fin 3, b ≠ 0 → k+b*i=k+b*j → i=j := by decide
  exact fun _ _ e => cancel _ _ _ _ r.hd e

theorem indexOnto (x : r.s.X) (i : Fin 3) : ∃ j, r.index x j = i := by
  have back : ∀ b k j : Fin 3, b ≠ 0 → k+b*(b*(j-k)) = j := by decide
  exact ⟨d*(i-r.offset x),back _ _ _ r.hd⟩

theorem onAxis (inj : Function.Injective r.step) (x : r.s.X) (j i : Fin 3) (a : h.L) :
    r.s.atSheet (r.step x) (r.index x j) (transport d r.first (sheetAxis i a)) =
      r.s.atSheet x j (sheetAxis i a) := by
  classical
  refine r.s.determine
    (f:=fun b => r.s.atSheet (r.step x) (r.index x j) (transport d r.first (sheetAxis i b)))
    (t:=fun b => r.s.atSheet x j (sheetAxis i b)) ?_ ?_ ?_ a
  · intro b c
    rw [PointDivisors.axisAdd,first,r.s.transportAdd,r.s.sheetAdd]
  · intro b c
    rw [PointDivisors.axisAdd,r.s.sheetAdd]
  · intro y
    rw [first,r.s.single _ _ r.hd,r.s.sheetSingle,r.s.sheetSingle]
    have eq : (r.step y = r.step x ∧ r.index y i = r.index x j) ↔ (y = x ∧ i = j) := by
      constructor
      · rintro ⟨s,t⟩
        have k := inj s
        rw [k] at t
        exact ⟨k,r.indexInj x t⟩
      rintro ⟨rfl,rfl⟩
      exact ⟨rfl,rfl⟩
    unfold index at *
    simp only [eq]

theorem atImage (inj : Function.Injective r.step) (x : r.s.X) (j : Fin 3) (a : Sheets h.L) :
    r.s.atSheet (r.step x) (r.index x j) (transport d r.first a) =
      r.s.atSheet x j a := by
  obtain ⟨u,v,w⟩ := a
  have eq : sum (sum (sheetAxis 0 u) (sheetAxis 1 v)) (sheetAxis 2 w) = (u,v,w) := by
    simp [sum,sheetAxis,AddCommMonoid.zero_add,AddCommMonoid.add_zero]
  have tr (b c : Sheets h.L) : transport d r.first (sum b c) =
      sum (transport d r.first b) (transport d r.first c) := r.s.transportAdd _ _ b c
  rw [← eq]
  simp only [tr,r.s.sheetAdd,r.onAxis inj]

end PointAction

/-- The point and function actions are bijections (injectivity of the
    function map follows from the field laws). At each point assume only
    normalization and forward preservation of the local ring. -/
structure LocalRings {h : Divisors g} {F : g.Z → g.Z} {FA : g.A → g.A}
    (r : PointAction h d F FA) (φ : h.K → h.K) : Prop where
  injective : Function.Injective r.step
  ontoPoints : ∀ y, ∃ x, r.step x = y
  ontoFunctions : ∀ v, ∃ u, φ u = v
  parameter : ∀ x j, ∃ t, t ≠ 0 ∧ r.s.atSheet x j (h.div t) = 1
  regular : ∀ x j u, u ≠ 0 → 0 ≤ r.s.atSheet x j (h.div u) →
    0 ≤ r.s.atSheet (r.step x) (r.index x j) (h.div (φ u))

  deckRegular : ∀ x j u, u ≠ 0 → 0 ≤ r.s.atSheet x (j+1) (h.div u) →
    0 ≤ r.s.atSheet x j (h.div (h.c.σ u))

namespace LocalRings
variable {h : Divisors g} {F : g.Z → g.Z} {FA : g.A → g.A}
    {r : PointAction h d F FA} {φ : h.K → h.K} (p : LocalRings r φ)

include p in
theorem compareAt {ψ : h.K → h.K} (nz : ∀ {u}, u ≠ 0 → ψ u ≠ 0) (zero : ψ 0 = 0)
    (mul : ∀ u t, ψ (u*t) = ψ u * ψ t) (onto : ∀ t, ∃ b, ψ b = t)
    (x y : r.s.X) (j i : Fin 3)
    (reg : ∀ t, t ≠ 0 → 0 ≤ r.s.atSheet x j (h.div t) →
      0 ≤ r.s.atSheet y i (h.div (ψ t))) {u : h.K} (hu : u ≠ 0) :
    r.s.atSheet y i (h.div (ψ u)) =
      r.s.atSheet x j (h.div u) := by
  let v : LocalOrder h.K := {
    ord := fun t => r.s.atSheet x j (h.div t)
    mul := fun a b => by rw [h.mul a b,r.s.sheetAdd]
    uniformizer := p.parameter _ _ }
  let w : LocalOrder h.K := {
    ord := fun t => r.s.atSheet y i (h.div (ψ t))
    mul := fun a b => by rw [mul,h.mul (nz a) (nz b),r.s.sheetAdd]
    uniformizer := by
      obtain ⟨t,ht,e⟩ := p.parameter y i
      obtain ⟨b,rfl⟩ := onto t
      exact ⟨b,fun h0 => ht (by rw [h0,zero]),e⟩ }
  exact v.unique w reg hu

include p in
theorem exactOrder (nz : ∀ {u}, u ≠ 0 → φ u ≠ 0) (zero : φ 0 = 0)
    (mul : ∀ u t, φ (u*t) = φ u * φ t) (x : r.s.X) (j : Fin 3) {u : h.K} (hu : u ≠ 0) :
    r.s.atSheet (r.step x) (r.index x j) (h.div (φ u)) =
      r.s.atSheet x j (h.div u) :=
  p.compareAt nz zero mul p.ontoFunctions x _ j _ (p.regular x j) hu

theorem rotateCoeff (s : PointDivisors h) (x : s.X) (j : Fin 3) (a : Sheets h.L) :
    s.atSheet x j (rotate a) = s.atSheet x (j+1) a := by
  have e : j = 0 ∨ j = 1 ∨ j = 2 := by omega
  rcases e with rfl | rfl | rfl <;> rfl

include p in
theorem deckLaw : h.Equivariant := by
  intro u hu
  apply r.s.sheetExt
  intro x j
  have z : h.c.σ 0 = 0 := by
    have e := h.c.add 0 0
    grind
  have onto : ∀ y, ∃ a, h.c.σ a = y := fun y => ⟨h.c.σ (h.c.σ y),h.c.cycle y⟩
  rw [rotateCoeff]
  exact p.compareAt h.c.ne z h.c.mul onto x x (j+1) j (p.deckRegular x j) hu

include p in
theorem divisor (nz : ∀ {u}, u ≠ 0 → φ u ≠ 0) (zero : φ 0 = 0)
    (mul : ∀ u t, φ (u*t) = φ u * φ t) {u : h.K} (hu : u ≠ 0) :
    h.div (φ u) = transport d r.first (h.div u) := by
  apply r.s.sheetExt
  intro y i
  obtain ⟨x,rfl⟩ := p.ontoPoints y
  obtain ⟨j,rfl⟩ := r.indexOnto x i
  rw [r.atImage p.injective]
  exact p.exactOrder nz zero mul x j hu

end LocalRings

#print axioms LocalOrder.atOne
#print axioms LocalOrder.inv
#print axioms LocalOrder.monotone
#print axioms LocalOrder.same
#print axioms LocalOrder.scale
#print axioms LocalOrder.unique
#print axioms PointDivisors.coeffAdd
#print axioms PointDivisors.coeffPoint
#print axioms PointDivisors.maskAdd
#print axioms PointDivisors.finiteSupport
#print axioms PointDivisors.maskStep
#print axioms PointDivisors.coeffZero
#print axioms PointDivisors.coeffExt
#print axioms PointDivisors.sheetAdd
#print axioms PointDivisors.sheetSingle
#print axioms PointDivisors.sheetExt
#print axioms PointAction.indexInj
#print axioms PointAction.indexOnto
#print axioms PointAction.onAxis
#print axioms PointAction.atImage
#print axioms LocalRings.compareAt
#print axioms LocalRings.rotateCoeff
#print axioms LocalRings.deckLaw
#print axioms LocalRings.exactOrder
#print axioms LocalRings.divisor

end ThetaWitness
