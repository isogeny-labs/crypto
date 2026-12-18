import ImageSpace

/-! Transport of product adjunction from the original surface to the
    ordinary image by its first projection. -/
namespace ThetaIntersection.Adjoints
open Lean.Grind ThetaWitness

/-- A polarized map reflects adjoint identities. The scalar may have
    nontrivial kernel. Only surjectivity is needed for cancellation. -/
theorem reflect {I : Type} {V : I → Type} [∀ i, IntModule (V i)] (L : Adjoints V)
    {i j : I} {e : V i → V j} {t : V j → V i} (proj : L.rel i j e t)
    {d : Int} (norm : ∀ z, t (e z) = d • z)
    (onto : ∀ z : V i, ∃ w, d • w = z)
    {f g : V j → V j} (base : L.rel j j f g)
    {u v : V i → V i} (lift : L.rel i i u v)
    (left : ∀ z, e (u z) = f (e z))
    {w : V i → V i} (add : ∀ x y, w (x+y) = w x + w y)
    (right : ∀ z, e (w z) = g (e z)) : L.rel i i u w := by
  have h := L.transfer (L.comp lift proj) (L.comp proj base) left
  refine L.changeMaps lift (fun _ => rfl) ?_
  intro z
  obtain ⟨x,rfl⟩ := onto z
  have k : v (t (e x)) = t (g (e x)) := h (e x)
  rw [norm,← right,norm] at k
  rw [k,mapCoeff add]

end ThetaIntersection.Adjoints

namespace ThetaWitness.SevenFactor.Image
open Lean.Grind ThetaSections ThetaIntersection
variable {X k : Type} [IntModule X] {F : X → X} (r : SevenFactor F)

def sites : Bool → Type
  | false => X
  | true => Image r

instance siteModules : ∀ i, IntModule (sites r i)
  | false => inferInstanceAs (IntModule X)
  | true => inferInstanceAs (IntModule (Image r))

variable (L : Adjoints (sites r))

def imageDual : Adjoints (OrdinarySites (Image r)) where
  rel _ _ := L.rel true true
  unique := L.unique
  swap := L.swap
  additive := L.additive
  comp := L.comp
  sum := L.sum
  scale := L.scale
  one _ := L.one true

variable {A : Space k X} (S : Square A)

structure ProjectionData where
  back : X → Image r
  dual : L.rel true false a back
  chartBack : Image r → X
  chartDual : L.rel false true (point r) chartBack
  idem : ∀ x, r.P (r.P x) = r.P x
  finite : ∃ n, count r true n
  elliptic : ∀ (side : Bool) (n : Nat), count r side n →
    ∀ z, proj r z = (if side then z else 0) → back z.a = (n:Int) • z
  frobDual : L.rel false false F r.V
  projDual : L.rel false false r.P r.P
  frobReg : Regular A A F
  projReg : Regular A A r.P
  existence : ∀ u : Image r → Image r, (∀ x y, u (x+y) = u x + u y) →
    Regular (space r S) (space r S) u → ∃ v, L.rel true true u v

namespace ProjectionData
variable {r L S} (h : ProjectionData r L S)
include h

/-- The same count works on both conjugate elliptic factors. -/
theorem norm {n : Nat} (c : count r true n) (z : Image r) :
    h.back z.a = (n:Int) • z := by
  have e : proj r (proj r z) = proj r z := projector r h.idem z
  have u := h.elliptic true n c (proj r z) e
  have v := h.elliptic false n (sameCount r c) (z + -proj r z) (by
    change (factor r).P (z + -(factor r).P z) = 0
    rw [(factor r).pAdd,ThetaCover.Diagram.mapNeg (factor r).pAdd,projector r h.idem]
    grind)
  have eq : (proj r z) + (z + -proj r z) = z := by grind
  have goal := congrArg (fun w : Image r => h.back w.a) eq
  rw [← goal]
  change h.back ((proj r z).a + (z + -proj r z).a) = _
  have add : ∀ x y : X, h.back (x+y) = h.back x + h.back y := L.additive (L.swap h.dual)
  rw [add,u,v,← IntModule.zsmul_add,eq]

/-- No assumption on the divisibility of [n] is needed. Dualize the
    return through the first projection, then lift along that projection. -/
theorem ontoDegree {n : Nat} (c : count r true n) (z : Image r) :
    ∃ w, (n:Int) • w = z := by
  have e := L.transfer (L.comp h.dual h.chartDual) (L.scale (L.one true) 7)
    (returnSeven r)
  obtain ⟨w,rfl⟩ := (factor r).sevenths z
  obtain ⟨x,hx⟩ := firstOnto r (h.chartBack w)
  refine ⟨x,?_⟩
  rw [← h.norm c,hx]
  exact e w

theorem frobenius : (imageDual r L).rel () () (frob r) (versch r) := by
  obtain ⟨v,hv⟩ := h.existence (frob r) (factor r).fAdd
    (coordinate r S (add:=r.fAdd) (comm:=fun _ => rfl) h.frobReg)
  obtain ⟨n,c⟩ := h.finite
  exact L.reflect h.dual (h.norm c) (h.ontoDegree c) h.frobDual hv
    (fun _ => rfl) (factor r).vAdd (fun _ => rfl)

theorem projection : (imageDual r L).rel () () (proj r) (proj r) := by
  obtain ⟨v,hv⟩ := h.existence (proj r) (factor r).pAdd
    (coordinate r S (add:=r.pAdd) (comm:=r.project) h.projReg)
  obtain ⟨n,c⟩ := h.finite
  exact L.reflect h.dual (h.norm c) (h.ontoDegree c) h.projDual hv
    (fun _ => rfl) (factor r).pAdd (fun _ => rfl)

theorem component : (imageDual r L).rel () ()
    ((factor r).U (rational r)) ((factor r).W (rational r)) := by
  obtain ⟨v,hv⟩ := h.existence _ ((factor r).uAdd (rational r)) (componentReg r S h.projReg)
  rw [← (factor r).dualUnique (rational r) (imageDual r L) h.frobenius h.projection hv]
  exact hv

theorem generatorDual : (imageDual r L).rel () () (generator r)
    (fun z => (3:Int) • z - generator r z) := by
  have eq := ((factor r).pair (rational r)).conjugate
    (M:=OrdinarySites (Image r)) (i:=()) (imageDual r L) h.frobenius h.projection h.component
  rw [funext (actual r)] at eq
  exact eq

end ProjectionData

/-- Sum of the points of a labelled fiber on one elliptic axis. -/
def total {Y : Type} [IntModule Y] : {n : Nat} → (Fin n → Y) → Y
  | 0, _ => 0
  | _+1, b => b 0 + total (fun i => b i.succ)

theorem totalShift {Y : Type} [IntModule Y] {n : Nat} (b : Fin n → Y) (z : Y) :
    total (fun i => z + b i) = (n:Int) • z + total b := by
  induction n with
  | zero =>
    rw [total,total]
    grind
  | succ n ih =>
    rw [total,total,ih (fun i => b i.succ)]
    have e : ((n+1:Nat):Int) = (n:Int) + 1 := by omega
    rw [e,IntModule.add_zsmul,IntModule.one_zsmul]
    grind

def labels (side : Bool) (x : X) {n : Nat} (b : Fin n → Image r) : Prop :=
  Function.Injective b ∧ ∀ z, z.a = x ∧ proj r z = (if side then z else 0) ↔ ∃ i, b i = z

/-- Under the elliptic Abel identification the dual pulls back [x]−[0].
    The two fibers are enumerated independently, with multiplicity one. -/
def AbelPull (t : X → Image r) : Prop :=
  ∀ (side : Bool) (x : X), r.P x = (if side then x else 0) →
    ∀ {m n : Nat} (u : Fin m → Image r) (v : Fin n → Image r),
      labels r side x u → labels r side 0 v → t x + total v = total u

theorem translated {side : Bool} {n : Nat} {v : Fin n → Image r}
    (k : labels r side 0 v) {z : Image r} (hz : proj r z = (if side then z else 0)) :
    labels r side z.a (fun i => z + v i) := by
  have sub (w : Image r) :
      proj r (w + -z) = proj r w + -proj r z := by
    change (factor r).P (w + -z) = (factor r).P w + -(factor r).P z
    rw [(factor r).pAdd,ThetaCover.Diagram.mapNeg (factor r).pAdd]
  refine ⟨fun i j e => k.1 (by grind),?_⟩
  intro w
  constructor
  · rintro ⟨ew,pw⟩
    have ok : (w + -z).a = 0 ∧ proj r (w + -z) = (if side then w + -z else 0) := by
      constructor
      · change w.a + -z.a = 0
        grind
      rw [sub,pw,hz]
      cases side <;> simp <;> grind
    obtain ⟨i,e⟩ := (k.2 _).mp ok
    exact ⟨i,by change z + v i = w; rw [e]; grind⟩
  rintro ⟨i,rfl⟩
  obtain ⟨a,b⟩ := (k.2 _).mpr ⟨i,rfl⟩
  constructor
  · change z.a + (v i).a = z.a
    rw [a,AddCommMonoid.add_zero]
  have add : proj r (z + v i) = proj r z + proj r (v i) := (factor r).pAdd _ _
  rw [add,hz,b]
  cases side <;> simp <;> grind

theorem degreeFromPull {t : X → Image r} (h : AbelPull r t)
    (side : Bool) (n : Nat) (c : count r side n)
    (z : Image r) (hz : proj r z = (if side then z else 0)) :
    t z.a = (n:Int) • z := by
  obtain ⟨v,inj,mem⟩ := c
  have k : labels r side 0 v := ⟨inj,mem⟩
  have eq : r.P z.a = (if side then z.a else 0) := by
    have e := congrArg a hz
    cases side
    · exact e.trans zeroA
    · exact e
  have ret := h side z.a eq _ _ (translated r k hz) k
  rw [totalShift] at ret
  grind

def onSite : (i : Bool) → Space k (sites r i)
  | false => A
  | true => space r S

/-- Only source torsion finiteness and the elliptic pullback formula on
    individual axes enter. No product norm or image adjoints are supplied. -/
structure Geometry : Prop where
  finiteSeven : ∃ xs : List X, ∀ x, (7:Int) • x = 0 → x ∈ xs
  idem : ∀ x, r.P (r.P x) = r.P x
  frobDual : L.rel false false F r.V
  projDual : L.rel false false r.P r.P
  frobReg : Regular A A F
  projReg : Regular A A r.P
  adjoint : ∀ (i j : Bool) (f : sites r i → sites r j),
    (∀ x y, f (x+y) = f x + f y) → Regular (onSite r S i) (onSite r S j) f →
    ∃ g, L.rel i j f g
  pull : ∀ t : X → Image r, L.rel true false a t → AbelPull r t

namespace Geometry
variable {r L S} (g : Geometry r L S)
include g

theorem data : Nonempty (ProjectionData r L S) := by
  obtain ⟨t,ht⟩ := g.adjoint true false a (fun _ _ => rfl) (first r S)
  obtain ⟨v,hv⟩ := g.adjoint false true (point r) (pointAdd r) (chart r S g.frobReg)
  exact ⟨⟨t,ht,v,hv,g.idem,finiteAxis r g.finiteSeven,degreeFromPull r (g.pull t ht),
    g.frobDual,g.projDual,g.frobReg,g.projReg,g.adjoint true true⟩⟩

theorem product :
    (imageDual r L).rel () () (frob r) (versch r) ∧
    (imageDual r L).rel () () (proj r) (proj r) ∧
    (imageDual r L).rel () () ((factor r).U (rational r)) ((factor r).W (rational r)) ∧
    (imageDual r L).rel () () (generator r) (fun z => (3:Int) • z - generator r z) := by
  obtain ⟨h⟩ := g.data
  exact ⟨h.frobenius,h.projection,h.component,h.generatorDual⟩

end Geometry

#print axioms ThetaIntersection.Adjoints.reflect
#print axioms ProjectionData.norm
#print axioms ProjectionData.ontoDegree
#print axioms ProjectionData.frobenius
#print axioms ProjectionData.projection
#print axioms ProjectionData.component
#print axioms ProjectionData.generatorDual
#print axioms totalShift
#print axioms translated
#print axioms degreeFromPull
#print axioms Geometry.data
#print axioms Geometry.product
end ThetaWitness.SevenFactor.Image
