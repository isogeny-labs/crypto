import Basis
namespace ThetaWitness
open Lean.Grind ThetaIntersection
open ThetaCover.Diagram (Three mapZero mapNeg)
open ThetaTwist (inc sub9 triple nil9 thirdChart)
variable {d : Fin 3} {K : Triple → Plane → Prop} {h : DeckData d K}

def reduceV (x : Lift) : V3 :=
  ((low x.1.1,low x.1.2),(low x.2.1,low x.2.2))

def digit9 (a : Fin 3) : Fin 9 := ⟨a.val,by omega⟩
def digitV (v : V3) : Lift :=
  ((digit9 v.1.1,digit9 v.1.2),(digit9 v.2.1,digit9 v.2.2))

theorem tripleInc (x : Lift) : triple x = inc (reduceV x) := by
  have e : ∀ i : Fin 9, 3*i = embed (low i) := by decide
  obtain ⟨⟨i,j⟩,⟨l,k⟩⟩ := x
  simp only [triple,inc,reduceV,scale,e]

theorem digitSection (v : V3) : reduceV (digitV v) = v := by
  have e : ∀ a : Fin 3, low (digit9 a) = a := by decide
  simp only [reduceV,digitV,e]

namespace Roots
variable {o : OrdinaryData h} (r : Roots o)

theorem readTriple (x : Lift) :
    r.read x + r.read x + r.read x = h.ar.read (reduceV x) := by
  have eq : r.read (triple x) = (3:Int) • r.read x := by
    simp only [triple,read,r.scaled 3 3 (by decide),IntModule.zsmul_add]
  rw [tripleInc,r.incRead] at eq
  rw [eq]; grind

theorem readZero {x : Lift} (e : r.read x = 0) : x = nil9 := by
  have b := r.readTriple x
  rw [e,AddCommMonoid.zero_add,AddCommMonoid.zero_add] at b
  have z := h.ar.readInj (b.symm.trans h.ar.readZero.symm)
  have t : triple x = nil9 := by rw [tripleInc,z]; rfl
  obtain ⟨v,rfl⟩ := thirdChart x t
  rw [r.incRead] at e
  rw [h.ar.readInj (e.trans h.ar.readZero.symm)]
  rfl

theorem faithful : Function.Injective r.read := by
  intro x y e
  have back : plus9 (sub9 x y) y = x := by
    have eq : ∀ i j : Fin 9, i-j+j = i := by decide +kernel
    simp only [plus9,sub9,eq]
  have same := r.readAdd (sub9 x y) y
  rw [back,e] at same
  have z : r.read (sub9 x y) = 0 := by grind
  rw [← back,r.readZero z]
  simp only [plus9,nil9,Fin.zero_add]

theorem complete (a : h.geom.A) (ha : Three (a+a+a)) : ∃ x, r.read x = a := by
  obtain ⟨v,hv⟩ := o.allThree _ ha
  have e := r.readTriple (digitV v)
  rw [digitSection,hv] at e
  have correction : Three (a - r.read (digitV v)) := by
    unfold Three
    grind
  obtain ⟨u,hu⟩ := o.allThree _ correction
  refine ⟨plus9 (inc u) (digitV v),?_⟩
  rw [r.readAdd,r.incRead,hu]
  grind

def chart : Chart h where
  read := r.read
  inj := r.faithful
  matchW i j k := r.incRead (inW (i,j,k))
  S := o.ops.S
  add := o.ops.add
  square := o.ops.square
  all := r.complete
  action := r.byCover

end Roots

namespace OrdinaryData
variable (o : OrdinaryData h)

/-- Interpret the same basis 1,S,J,SJ that is used in gramAt36. -/
def evaluate (q : Ordinary) (x : h.geom.A) :=
  q.1 • x + q.2.1 • o.ops.S x + q.2.2.1 • o.J x + q.2.2.2 • o.ops.S (o.J x)

theorem evaluateAdd (q : Ordinary) (x y : h.geom.A) :
    o.evaluate q (x+y) = o.evaluate q x + o.evaluate q y := by
  simp only [evaluate,o.ops.add,o.add,IntModule.zsmul_add]
  grind

end OrdinaryData

namespace Roots
variable {o : OrdinaryData h} (r : Roots o)

theorem byJ (b : Bool) (x : Local) :
    o.J (r.pair b x) = (4*branch d b) • r.pair b x := by
  rw [pair,o.add,mapCoeff o.add,mapCoeff o.add,o.commute,r.eigen,mapCoeff o.ops.add,
    IntModule.zsmul_add]
  simp only [← IntModule.mul_zsmul]
  rw [Int.mul_comm _ (4*branch d b),Int.mul_comm _ (4*branch d b)]

theorem byNumerator (s : Fin 3) (b : Bool) (x : Local) :
    o.evaluate (numerator d s) (r.pair b x) =
    r.pair b (scale (sign9 s) (scale (if b then 5 else 0) x)) := by
  have eq : ∀ u : Local, scale (sign9 s) (scale (if b then 5 else 0) u) =
      scale (sign9 s * (if b then 5 else 0)) u := by
    intro ⟨i,j⟩
    simp only [scale,Lean.Grind.Semiring.mul_assoc]
  have mod9 : ∀ a t : Fin 3, ∀ k : Bool,
      (52684*signZ t + (-4*signZ a*signZ t)*(4*branch a k))%9 =
        ((sign9 t * (if k then 5 else 0)).val:Int) := by decide +kernel
  rw [eq,r.scaled _ _ (mod9 d s b),OrdinaryData.evaluate,r.byJ]
  simp only [numerator,IntModule.zero_zsmul,AddCommMonoid.add_zero,
    IntModule.add_zsmul,IntModule.mul_zsmul]

theorem imageRead (s : Fin 3) (x : Lift) :
    o.evaluate (numerator d s) (r.read x) = r.read (image s x) := by
  rw [read,o.evaluateAdd,r.byNumerator,r.byNumerator]
  rfl

end Roots

#print axioms tripleInc
#print axioms digitSection
#print axioms Roots.readTriple
#print axioms Roots.readZero
#print axioms Roots.faithful
#print axioms Roots.complete
#print axioms Roots.chart
#print axioms OrdinaryData.evaluateAdd
#print axioms Roots.byJ
#print axioms Roots.byNumerator
#print axioms Roots.imageRead

end ThetaWitness
