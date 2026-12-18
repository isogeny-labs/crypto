import Jordan

namespace ThetaWitness
open Lean.Grind

def differenceV (d : Fin 3) (x : V3) : V3 :=
  subV (onV d x) (timesPlane d x.1,timesPlane d x.2)

theorem doubleFormula (d : Fin 3) (x : V3) :
    addV (twiceF d x) (twiceF d x) = onV d x := by
  obtain ⟨⟨i,j⟩,⟨l,k⟩⟩ := x
  revert d i j l k
  decide +kernel

theorem quotientLabel (d : Fin 3) (x : V3) :
    (onV d x).2.1 = d*x.2.1 ∧ (differenceV d x).2.1 = 0 := by
  exact ⟨rfl,(by decide : ∀ a b : Fin 3, a*b-a*b = 0) d _⟩

theorem imageW (d : Fin 3) (hd : d ≠ 0) (x : V3) :
    (∃ y, differenceV d y = x) ↔ ∃ w, inW w = x := by
  constructor
  · rintro ⟨y,rfl⟩
    let v := differenceV d y
    exact ⟨(v.1.1,v.1.2,v.2.2),Prod.ext rfl (Prod.ext (quotientLabel d y).2.symm rfl)⟩
  · rintro ⟨⟨i,j,k⟩,rfl⟩
    refine ⟨((d*i,d*(j-2*(d*i))),(2*k,0)),?_⟩
    revert d i j k
    decide +kernel

theorem secondDifference (d : Fin 3) (hd : d ≠ 0) (j : Fin 3) :
    let w : Triple := (-d*j,0,0)
    subW (frobW d (frobW d w)) w = (0,j,0) := by
  revert d j; decide

/-- Geometric inputs from the two quotient maps, one ordinary point,
    elliptic coordinates, and translation by V on the cyclic cover. -/
structure Arithmetic (d : Fin 3) (g : ThetaCover.Diagram) where
  ell : Plane → g.D
  ellInj : Function.Injective ell
  ellAdd : ∀ x y, ell (sumPlane x y) = ell x + ell y
  FA : g.A → g.A
  pi : g.D → g.D
  F : g.Z → g.Z
  hd : d ≠ 0
  seed : Jordan.Seed FA
  piAdd : ∀ x y, pi (x+y) = pi x + pi y
  fAdd : ∀ x y, F (x+y) = F x + F y
  pullI : ∀ x, F (g.i x) = g.i (FA x)
  pullJ : ∀ x, F (g.j x) = g.j (pi x)
  eigen : ∀ z, pi (ell z) = ell (onPlane 1 z)
  shift : V3 → g.Z → g.Z
  generate : ∀ z, shift generator z = g.deck z
  compose : ∀ x y z, shift (addV x y) z = shift x (shift y z)
  trivial : ∀ x z, shift (differenceV d x) z = z
  natural : ∀ x y z, FA (seed.read d x) = seed.read d y → F (shift x z) = shift y (F z)

variable {d : Fin 3} {g : ThetaCover.Diagram}
namespace Arithmetic
variable (h : Arithmetic d g)

def read : V3 → g.A := h.seed.read d

theorem faAdd : ∀ x y, h.FA (x+y) = h.FA x + h.FA y := h.seed.add

theorem readInj : Function.Injective h.read := h.seed.injective h.hd

theorem readAdd (x y : V3) : h.read (addV x y) = h.read x + h.read y :=
  h.seed.plus d x y

theorem twice (x : V3) : h.FA (h.read x) + h.FA (h.read x) = h.read (twiceF d x) :=
  h.seed.twice h.hd x

def ord (w : Triple) : g.A := h.read (inW w)

theorem readZero : h.read ((0,0),(0,0)) = 0 := by
  have eq := h.readAdd ((0,0),(0,0)) ((0,0),(0,0))
  change h.read ((0,0),(0,0)) = h.read ((0,0),(0,0)) + h.read ((0,0),(0,0)) at eq
  grind

theorem ellZero : h.ell (0,0) = 0 := by
  have eq := h.ellAdd (0,0) (0,0)
  change h.ell (0,0) = h.ell (0,0) + h.ell (0,0) at eq
  grind

theorem readThree (x : V3) : ThetaCover.Diagram.Three (h.read x) := by
  have eq : ∀ y, addV (addV y y) y = ((0,0),(0,0)) := by
    intro ⟨⟨i,j⟩,⟨l,k⟩⟩; revert i j l k; decide +kernel
  unfold ThetaCover.Diagram.Three
  rw [← h.readAdd,← h.readAdd,eq,h.readZero]

theorem ellThree (x : Plane) : ThetaCover.Diagram.Three (h.ell x) := by
  have eq : ∀ y, sumPlane (sumPlane y y) y = (0,0) := by
    intro ⟨i,j⟩; revert i j; decide
  unfold ThetaCover.Diagram.Three
  rw [← h.ellAdd,← h.ellAdd,eq,h.ellZero]

theorem ordinaryAction (x : V3) : h.FA (h.read x) = h.read (onV d x) := by
  have three := congrArg h.FA (h.readThree x)
  rw [h.faAdd,h.faAdd,ThetaCover.Diagram.mapZero h.faAdd] at three
  rw [← doubleFormula,h.readAdd,← h.twice]
  have reduce : ∀ y : g.A, y+y+(y+y) = y+y+y+y := by intro y; grind
  rw [reduce,three,AddCommMonoid.zero_add]

theorem onOrd (w : Triple) : h.FA (h.ord w) = h.ord (frobW d w) := by
  have eq : ∀ b v, onV b (inW v) = inW (frobW b v) := by
    intro b ⟨i,j,k⟩; revert b i j k; decide +kernel
  rw [ord,h.ordinaryAction,eq,ord]

theorem onSub (x y : Triple) : h.ord (subW x y) = h.ord x - h.ord y := by
  have plus : ∀ i j : Fin 3, i-j+j = i := by decide
  have rel : addV (inW (subW x y)) (inW y) = inW x := by
    simp only [addV,inW,subW,sumPlane,plus]
    rfl
  have eq := h.readAdd (inW (subW x y)) (inW y)
  rw [rel] at eq
  unfold ord
  exact (AddCommGroup.sub_eq_iff.mpr eq).symm

theorem ellSub (x y : Plane) : h.ell (subPlane x y) = h.ell x - h.ell y := by
  have plus : ∀ i j : Fin 3, i-j+j = i := by decide
  have eq := h.ellAdd (subPlane x y) y
  have rel : sumPlane (subPlane x y) y = x := by
    simp only [sumPlane,subPlane,plus]
  rw [rel] at eq
  exact (AddCommGroup.sub_eq_iff.mpr eq).symm

theorem ellNeg (z : Plane) : h.ell (-z.1,-z.2) = -h.ell z := by
  have neg : ∀ x : Plane, subPlane (0,0) x = (-x.1,-x.2) := by
    intro ⟨i,j⟩; revert i j; decide
  rw [← neg,h.ellSub,h.ellZero,AddCommGroup.sub_eq_add_neg,AddCommMonoid.zero_add]


/-- F sends a generator to itself or its inverse, modulo (F−d)V. -/
theorem deckSplit (hd : d = 1) (z : g.Z) : h.F (g.deck z) = g.deck (h.F z) := by
  have e := h.natural generator _ z (h.ordinaryAction generator)
  have eq : onV d generator = addV generator (differenceV d generator) := by
    rw [hd]; decide
  rw [eq,h.compose,h.trivial,h.generate,h.generate] at e
  exact e

theorem deckExchange (hd : d = 2) (z : g.Z) :
    h.F (g.deck z) = g.deck (g.deck (h.F z)) := by
  have e := h.natural generator _ z (h.ordinaryAction generator)
  have eq : onV d generator =
      addV (addV generator generator) (differenceV d generator) := by
    rw [hd]; decide
  rw [eq,h.compose,h.trivial,h.compose,h.generate,h.generate,h.generate] at e
  exact e

def piPair (v : g.D × g.D) := (h.pi v.1,h.pi v.2)

theorem splitF (hd : d = 1) (v : g.D × g.D) :
    h.F (g.includeP v) = g.includeP (h.piPair v) := by
  simp only [ThetaCover.Diagram.includeP,ThetaCover.Diagram.theta,piPair,h.fAdd,h.pullI,
    ThetaCover.Diagram.mapZero h.faAdd,h.deckSplit hd,h.pullJ]

theorem exchangedF (hd : d = 2) (v : g.D × g.D) :
    h.F (g.includeP v) = g.includeP ((h.piPair v).2,(h.piPair v).1) := by
  simp only [ThetaCover.Diagram.includeP,ThetaCover.Diagram.theta,piPair,h.fAdd,h.pullI,
    ThetaCover.Diagram.mapZero h.faAdd,h.deckExchange hd,h.pullJ,g.cycle]
  grind

theorem onAntiDiagonal (hd : d ≠ 0) (z : Plane) :
    h.F (g.includeP (h.ell z,-h.ell z)) =
      g.includeP (h.ell (onPlane d z),-h.ell (onPlane d z)) := by
  have cases3 : d = 1 ∨ d = 2 := by omega
  rcases cases3 with one | two
  · rw [h.splitF one]
    simp only [piPair,ThetaCover.Diagram.mapNeg h.piAdd,h.eigen,one]
  · rw [h.exchangedF two]
    have changeSign : onPlane d z = (-(onPlane 1 z).1,-(onPlane 1 z).2) := by
      rw [two]
      obtain ⟨x,y⟩ := z
      revert x y; decide
    simp only [piPair,ThetaCover.Diagram.mapNeg h.piAdd,h.eigen,changeSign,h.ellNeg,
      AddCommGroup.neg_neg]

theorem onKernel (hd : d ≠ 0) (w : Triple) (z : Plane)
    (e : g.theta (h.ord w,h.ell z,-h.ell z) = 0) :
    g.theta (h.ord (frobW d w),h.ell (onPlane d z),-h.ell (onPlane d z)) = 0 := by
  have eq := congrArg h.F e
  rw [g.thetaSplit,h.fAdd,h.pullI,h.onOrd,h.onAntiDiagonal hd,
    ThetaCover.Diagram.mapZero h.fAdd] at eq
  rw [g.thetaSplit]
  exact eq



end Arithmetic

private def pair9 (n : Fin 9) : Plane := (⟨n.val/3,by omega⟩,⟨n.val%3,by omega⟩)
private def pair81 (n : Fin 81) : V3 :=
  (pair9 ⟨n.val/9,by omega⟩,pair9 ⟨n.val%9,by omega⟩)

private theorem inj9 : Function.Injective pair9 := by
  intro i j e
  have l := congrArg (fun z : Plane => z.1.val) e
  have r := congrArg (fun z : Plane => z.2.val) e
  simp only [pair9] at l r
  omega

private theorem inj81 : Function.Injective pair81 := by
  intro i j e
  have l := congrArg Fin.val (inj9 (congrArg Prod.fst e))
  have r := congrArg Fin.val (inj9 (congrArg Prod.snd e))
  simp only at l r
  omega

/-- The dimension bound alone suffices for surjectivity of the constructed chart. -/
theorem Arithmetic.allThree (h : Arithmetic d g)
    (bound : ∃ label : {x : g.A // ThetaCover.Diagram.Three x} → Fin 81,
      Function.Injective label) (x : g.A) (hx : ThetaCover.Diagram.Three x) :
    ∃ v, h.read v = x := by
  obtain ⟨label,inj⟩ := bound
  let index := fun i => label ⟨h.read (pair81 i),h.readThree _⟩
  have hi : Function.Injective index := by
    intro i j e
    exact inj81 (h.readInj (congrArg Subtype.val (inj e)))
  obtain ⟨i,e⟩ := ThetaCover.Diagram.fills index hi (label ⟨x,hx⟩)
  exact ⟨pair81 i,congrArg Subtype.val (inj e)⟩

/-- The two torsion charts also give the independent point counts used
    in the lower bound for the size of the kernel. -/
def Arithmetic.torsion (h : Arithmetic d g) : g.Torsion where
  ord i := h.read (pair81 i)
  ell i := h.ell (pair9 i)
  ordInj := fun _ _ e => inj81 (h.readInj e)
  ellInj := fun _ _ e => inj9 (h.ellInj e)
  ordThree i := h.readThree (pair81 i)
  ellThree i := h.ellThree (pair9 i)

private def label (z : Plane) : Fin 9 := ⟨3*z.1.val+z.2.val,by omega⟩

private theorem labelInj : Function.Injective label := by
  intro x y e
  have l : ∀ z : Plane, pair9 (label z) = z := by
    intro ⟨i,j⟩; revert i j; decide
  exact (l x).symm.trans ((congrArg pair9 e).trans (l y))

theorem planeInjective (f : Plane → Plane) (onto : ∀ z, ∃ v, f v = z) :
    Function.Injective f := by
  let s := fun z => Classical.choose (onto z)
  have sec : ∀ z, f (s z) = z := fun z => Classical.choose_spec (onto z)
  let idx := fun i => label (s (pair9 i))
  have hi : Function.Injective idx := by
    intro i j e
    apply inj9
    have eq : s (pair9 i) = s (pair9 j) := labelInj e
    rw [← sec (pair9 i),eq,sec]
  have rev : ∀ w, s (f w) = w := by
    intro w
    obtain ⟨i,e⟩ := ThetaCover.Diagram.fills idx hi (label w)
    have eq : s (pair9 i) = w := labelInj e
    rw [← eq,sec]
  intro x y e
  rw [← rev x,e,rev]

#print axioms doubleFormula
#print axioms quotientLabel
#print axioms imageW
#print axioms secondDifference
#print axioms Arithmetic.faAdd
#print axioms Arithmetic.readInj
#print axioms Arithmetic.readAdd
#print axioms Arithmetic.twice
#print axioms Arithmetic.allThree
#print axioms Arithmetic.readZero
#print axioms Arithmetic.ellZero
#print axioms Arithmetic.readThree
#print axioms Arithmetic.ellThree
#print axioms Arithmetic.ordinaryAction
#print axioms Arithmetic.onOrd
#print axioms Arithmetic.onSub
#print axioms Arithmetic.ellSub
#print axioms Arithmetic.ellNeg
#print axioms Arithmetic.deckSplit
#print axioms Arithmetic.deckExchange
#print axioms Arithmetic.splitF
#print axioms Arithmetic.exchangedF
#print axioms Arithmetic.onAntiDiagonal
#print axioms Arithmetic.onKernel
#print axioms planeInjective

end ThetaWitness
