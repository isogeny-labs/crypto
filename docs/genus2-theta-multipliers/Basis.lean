import Separation
import Orbit

/-! Lift the ordinary basis from three to nine using the endomorphisms on
    the same ordinary surface. The chart is constructed only at the source. -/
namespace ThetaWitness
open Lean.Grind ThetaIntersection
open ThetaCover.Diagram
open ThetaTwist (inc sub9 triple nil9 thirdChart)
variable {d : Fin 3} {K : Triple → Plane → Prop} {h : DeckData d K}

/-- First block for false, second for true. In each block take the
    generator followed by its image under S. -/
def unitV (b : Bool) : V3 := if b then ((0,0),(1,0)) else ((1,0),(0,0))
def nextV (b : Bool) : V3 := if b then ((0,0),(0,1)) else ((0,1),(0,0))
def preV (d : Fin 3) (b : Bool) : V3 :=
  if b then ((0,0),(d,1)) else ((-d,1),(0,0))
def branch (d : Fin 3) (b : Bool) : Int := if b then -signZ d else signZ d

theorem mapCoeff {X Y : Type} [IntModule X] [IntModule Y]
    {f : X → Y} (add : ∀ x y, f (x+y) = f x + f y) (a : Int) (x : X) :
    f (a • x) = a • f x := by
  by_cases he : 0 ≤ a
  · have e := scaleNat add a.toNat x
    rw [Int.toNat_of_nonneg he] at e
    exact e
  · have e := scaleNat add (-a).toNat x
    rw [Int.toNat_of_nonneg (by omega)] at e
    calc
      f (a • x) = f (-((-a) • x)) := by rw [IntModule.neg_zsmul,AddCommGroup.neg_neg]
      _ = a • f x := by rw [mapNeg add,e,IntModule.neg_zsmul]; grind

/-- The maximal-order generator λ = (F² + p + 9)/7 on each ordinary
    factor. Its integrality is the arithmetic input at conductor one. -/
structure OrdinaryData (h : DeckData d K) where
  ops : Factors h
  lam : h.geom.A → h.geom.A
  lamAdd : ∀ x y, lam (x+y) = lam x + lam y
  order : ∀ x, (7:Int) • lam x = shift h.ar.FA x + (9:Int) • x
  sevenths : ∀ a : h.geom.A, ∃ x, (7:Int) • x = a
  thirds : ∀ a : h.geom.A, ∃ x, x+x+x = a
  allThree : ∀ a : h.geom.A, Three a → ∃ v, h.ar.read v = a

namespace OrdinaryData
variable (o : OrdinaryData h)

def gap (x : h.geom.A) := h.ar.FA x + h.ar.FA x - o.ops.S x
def J (x : h.geom.A) := (2:Int) • h.ar.FA x + (5:Int) • o.ops.S x -
    (4:Int) • o.ops.S (o.lam x)

theorem add (x y : h.geom.A) : o.J (x+y) = o.J x + o.J y := by
  simp only [J,o.lamAdd,h.ar.faAdd,o.ops.add,IntModule.zsmul_add]
  grind

theorem seven (x : h.geom.A) : (7:Int) • o.J x = o.gap x := by
  have e := congrArg o.ops.S (o.order x)
  rw [o.ops.trace,mapCoeff o.ops.add,o.ops.add,o.ops.square,mapCoeff o.ops.add] at e
  unfold J gap
  grind

theorem split (x : h.geom.A) :
    h.ar.FA x + h.ar.FA x = o.ops.S x + (7:Int) • o.J x := by
  rw [o.seven,gap]; grind

theorem commGap (x : h.geom.A) : o.gap (o.ops.S x) = o.ops.S (o.gap x) := by
  simp only [gap,o.ops.commute,AddCommGroup.sub_eq_add_neg,o.ops.add,mapNeg o.ops.add]

theorem commute (x : h.geom.A) : o.J (o.ops.S x) = o.ops.S (o.J x) := by
  obtain ⟨y,rfl⟩ := o.sevenths x
  rw [mapCoeff o.ops.add,mapCoeff o.add,mapCoeff o.add,o.seven,o.seven,o.commGap]

theorem gapSquare (x : h.geom.A) : o.gap (o.gap x) = (3-4*p) • x := by
  have e := o.ops.trace x
  unfold shift at e
  simp only [gap,AddCommGroup.sub_eq_add_neg,h.ar.faAdd,mapNeg h.ar.faAdd,
    o.ops.add,mapNeg o.ops.add,o.ops.commute,o.ops.square]
  unfold p at *
  grind

theorem square (x : h.geom.A) : o.J (o.J x) = (-R) • x := by
  obtain ⟨y,rfl⟩ := o.sevenths x
  obtain ⟨z,rfl⟩ := o.sevenths y
  rw [mapCoeff o.add,mapCoeff o.add,mapCoeff o.add,o.seven,o.seven,o.gapSquare,
    ← IntModule.mul_zsmul,← IntModule.mul_zsmul]
  rfl

theorem onGenerator (b : Bool) : o.ops.S (h.ar.read (unitV b)) = h.ar.read (nextV b) := by
  have id : onV d (preV d b) = unitV b ∧
      addV (onV d (unitV b)) (addV (preV d b) (preV d b)) = nextV b :=
    (by decide +kernel : ∀ a c, a ≠ 0 → onV a (preV a c) = unitV c ∧
      addV (onV a (unitV c)) (addV (preV a c) (preV a c)) = nextV c) d b o.ops.hd
  have tr := o.ops.trace (h.ar.read (preV d b))
  have modp : ∀ a : h.geom.A, Three a → p • a = a+a := by
    intro a ha
    unfold Three at ha
    unfold p
    grind
  rw [shift,h.ar.ordinaryAction,id.1,h.ar.ordinaryAction,modp _ (h.ar.readThree _),
    ← h.ar.readAdd,← h.ar.readAdd,id.2] at tr
  exact tr.symm

theorem eigen (b : Bool) :
    o.J (h.ar.read (unitV b)) = branch d b • h.ar.read (unitV b) := by
  have signs : ∀ a c, a ≠ (0 : Fin 3) →
      (branch a c = 1 ∧ twiceF a (unitV c) = addV (nextV c) (unitV c)) ∨
      (branch a c = -1 ∧ twiceF a (unitV c) =
        addV (nextV c) (addV (unitV c) (unitV c))) := by decide +kernel
  have eq := o.split (h.ar.read (unitV b))
  rw [h.ar.twice,o.onGenerator] at eq
  have t := h.ar.readThree (unitV b)
  unfold Three at t
  have j := congrArg o.J t
  rw [o.add,o.add,mapZero o.add] at j
  have reduce : ∀ x : h.geom.A, x+x+x=0 → (7:Int) • x = x := by intro x hx; grind
  have cancel : ∀ a x y : h.geom.A, a+x = a+y → y=x := by intro a x y e; grind
  rw [reduce _ j] at eq
  rcases signs d b o.ops.hd with ⟨a,r⟩ | ⟨a,r⟩
  · rw [r,h.ar.readAdd] at eq
    rw [a,IntModule.one_zsmul]; exact cancel _ _ _ eq
  · rw [r,h.ar.readAdd,h.ar.readAdd] at eq
    rw [a,cancel _ _ _ eq]
    exact (by intro x hx; grind : ∀ x : h.geom.A, x+x+x=0 → x+x=(-1:Int) • x) _ t

end OrdinaryData

private theorem projection {X : Type} [IntModule X] (x y : X) (e : Int)
    (sign : e = 1 ∨ e = -1) (t : (9:Int) • x = 0)
    (v : (3:Int) • y = e • ((3:Int) • x)) :
    let z := (-4:Int) • x + (-e) • y
    (3:Int) • z = (3:Int) • x ∧
      (-4:Int) • y + (-e) • ((-R) • x) = (4*e) • z := by
  dsimp only
  constructor
  · have swap : ∀ a : Int, (3:Int) • (a • y) = a • ((3:Int) • y) := by
      intro a
      rw [← IntModule.mul_zsmul,Int.mul_comm,IntModule.mul_zsmul]
    rw [IntModule.zsmul_add,swap,v]
    rcases sign with rfl | rfl <;> grind
  · unfold R
    rcases sign with rfl | rfl <;> grind

structure Roots {d : Fin 3} {K : Triple → Plane → Prop} {h : DeckData d K}
    (o : OrdinaryData h) where
  gen : Bool → h.geom.A
  reduces : ∀ b, (3:Int) • gen b = h.ar.read (unitV b)
  eigen : ∀ b, o.J (gen b) = (4*branch d b) • gen b

namespace OrdinaryData
variable (o : OrdinaryData h)

theorem generatorLift (b : Bool) : ∃ z, (3:Int) • z = h.ar.read (unitV b) ∧
    o.J z = (4*branch d b) • z := by
  obtain ⟨x,hx⟩ := o.thirds (h.ar.read (unitV b))
  have eq : (3:Int) • x = h.ar.read (unitV b) := by rw [← hx]; grind
  have t := h.ar.readThree (unitV b)
  unfold Three at t
  rw [← hx] at t
  have killed : (9:Int) • x = 0 := by grind
  have j : (3:Int) • o.J x = branch d b • ((3:Int) • x) := by
    rw [← mapCoeff o.add,eq,o.eigen]
  have sign : branch d b = 1 ∨ branch d b = -1 :=
    (by decide : ∀ a c, branch a c = 1 ∨ branch a c = -1) d b
  have pr := projection x (o.J x) _ sign killed j
  refine ⟨(-4:Int) • x + (-branch d b) • o.J x,pr.1.trans eq,?_⟩
  rw [o.add,mapCoeff o.add,mapCoeff o.add,o.square]
  exact pr.2

noncomputable def roots : Roots o where
  gen b := Classical.choose (o.generatorLift b)
  reduces b := (Classical.choose_spec (o.generatorLift b)).1
  eigen b := (Classical.choose_spec (o.generatorLift b)).2
end OrdinaryData

def plus9 (x y : Lift) : Lift := ((x.1.1+y.1.1,x.1.2+y.1.2),
  (x.2.1+y.2.1,x.2.2+y.2.2))
def timesV (n : Fin 3) (v : V3) : V3 := (timesPlane n v.1,timesPlane n v.2)

private theorem small {X : Type} [IntModule X] (x : X) (hx : (9:Int) • x = 0)
    (a : Int) (k : Fin 9) (e : a%9 = k.val) : a • x = (k.val:Int) • x := by
  calc
    a • x = (a%9 + (a/9)*9) • x := by rw [Int.mul_comm (a/9),Int.emod_add_mul_ediv]
    _ = (k.val:Int) • x := by
      rw [IntModule.add_zsmul,IntModule.mul_zsmul,hx,IntModule.zsmul_zero,
        AddCommMonoid.add_zero,e]

private theorem smallSum {X : Type} [IntModule X] (x : X) (hx : (9:Int) • x = 0)
    (i j : Fin 9) :
    ((i+j).val:Int) • x = (i.val:Int) • x + (j.val:Int) • x := by
  rw [← IntModule.add_zsmul]
  exact (small x hx _ _ ((by decide +kernel :
    ∀ i j : Fin 9, ((i.val:Int)+j.val)%9 = (↑(i+j).val : Int)) i j)).symm

private theorem smallMul {X : Type} [IntModule X] (x : X) (hx : (9:Int) • x = 0)
    (n : Int) (r i : Fin 9) (he : n%9 = r.val) :
    ((r*i).val:Int) • x = (i.val:Int) • (n • x) := by
  rw [small x hx n r he,← IntModule.mul_zsmul]
  exact (small x hx _ _ ((by decide +kernel :
    ∀ i r : Fin 9, ((i.val:Int)*r.val)%9 = (↑(r*i).val : Int)) i r)).symm

theorem readTimes (h : DeckData d K) (a : Fin 3) (v : V3) :
    h.ar.read (timesV a v) = (a.val:Int) • h.ar.read v := by
  have z : timesV 0 v = ((0,0),(0,0)) ∧ timesV 1 v = v ∧ timesV 2 v = addV v v := by
    obtain ⟨⟨i,j⟩,⟨l,k⟩⟩ := v
    revert i j l k
    decide +kernel
  have c : a = 0 ∨ a = 1 ∨ a = 2 := by omega
  rcases c with rfl | rfl | rfl
  · rw [z.1,h.ar.readZero]; exact (IntModule.zero_zsmul _).symm
  · rw [z.2.1]; exact (IntModule.one_zsmul _).symm
  · rw [z.2.2,h.ar.readAdd]
    change _ = (2:Int) • _
    grind

namespace Roots
variable {o : OrdinaryData h} (r : Roots o)

def pair (b : Bool) (w : Local) : h.geom.A :=
  (w.1.val:Int) • r.gen b + (w.2.val:Int) • o.ops.S (r.gen b)

def read (w : Lift) := r.pair false w.1 + r.pair true w.2

theorem killed (b : Bool) :
    (9:Int) • r.gen b = 0 ∧ (9:Int) • o.ops.S (r.gen b) = 0 := by
  have z := h.ar.readThree (unitV b)
  unfold Three at z
  rw [← r.reduces] at z
  have eq : (9:Int) • r.gen b = 0 := by grind
  exact ⟨eq,by rw [← mapCoeff o.ops.add,eq,mapZero o.ops.add]⟩

theorem readAdd (v w : Lift) : r.read (plus9 v w) = r.read v + r.read w := by
  simp only [read,pair,plus9,smallSum _ (r.killed false).1, smallSum _ (r.killed false).2,
    smallSum _ (r.killed true).1,smallSum _ (r.killed true).2]
  grind

theorem scaled (n : Int) (q : Fin 9) (e : n%9 = q.val) (b : Bool) (w : Local) :
    r.pair b (scale q w) = n • r.pair b w := by
  obtain ⟨i,j⟩ := w
  simp only [pair,scale,smallMul _ (r.killed b).1 n q i e,smallMul _ (r.killed b).2 n q j e]
  rw [IntModule.zsmul_add,← IntModule.mul_zsmul,← IntModule.mul_zsmul,
    ← IntModule.mul_zsmul,← IntModule.mul_zsmul,Int.mul_comm _ n,Int.mul_comm _ n]

theorem byS (b : Bool) (w : Local) :
    o.ops.S (r.pair b w) = r.pair b (timesS w) := by
  obtain ⟨i,j⟩ := w
  simp only [pair,timesS,o.ops.add,mapCoeff o.ops.add,o.ops.square]
  have e : o.ops.S (o.ops.S (r.gen b)) = (3:Int) • r.gen b := by rw [o.ops.square]; grind
  rw [smallMul _ (r.killed b).1 3 3 j (by decide),← o.ops.square,← e,
    AddCommMonoid.add_comm]

theorem byCover (w : Lift) : o.ops.S (r.read w) = r.read (coverS w) := by
  rw [read,o.ops.add,r.byS,r.byS,read,coverS]

theorem embedded (b : Bool) (i j : Fin 3) :
    r.pair b (embed i,embed j) =
      h.ar.read (addV (timesV i (unitV b)) (timesV j (nextV b))) := by
  have e : ∀ a : Fin 3, ((embed a).val:Int) = (a.val:Int)*3 := by decide
  simp only [pair,e,IntModule.mul_zsmul,h.ar.readAdd,readTimes]
  rw [← mapCoeff o.ops.add,r.reduces,o.onGenerator]

theorem incRead (v : V3) : r.read (inc v) = h.ar.read v := by
  obtain ⟨⟨i,j⟩,⟨l,k⟩⟩ := v
  simp only [read,inc,r.embedded,← h.ar.readAdd]
  apply congrArg h.ar.read
  revert i j l k
  decide +kernel

end Roots

#print axioms mapCoeff
#print axioms OrdinaryData.add
#print axioms OrdinaryData.seven
#print axioms OrdinaryData.split
#print axioms OrdinaryData.commGap
#print axioms OrdinaryData.commute
#print axioms OrdinaryData.gapSquare
#print axioms OrdinaryData.square
#print axioms OrdinaryData.onGenerator
#print axioms OrdinaryData.eigen
#print axioms OrdinaryData.generatorLift
#print axioms readTimes
#print axioms Roots.killed
#print axioms Roots.readAdd
#print axioms Roots.scaled
#print axioms Roots.byS
#print axioms Roots.byCover
#print axioms Roots.embedded
#print axioms Roots.incRead

end ThetaWitness
