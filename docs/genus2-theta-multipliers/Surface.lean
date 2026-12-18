import Adjoint
import Conductor

/-! The ordinary restriction of scalars over the algebraic closure.
    Work on both summands at once with the first projection extended by zero. -/
namespace ThetaWitness
open ThetaIntersection Lean.Grind
open ThetaCover.Diagram (mapZero mapNeg Three)
open ThetaConductor (D)

variable {X : Type} [IntModule X] {F : X → X}

/-- P is the projection onto one elliptic factor, V is Verschiebung.
    U and W are a conjugate pair on that factor, extended by zero.
    t and s are the traces of U and of U times the quadratic Frobenius. -/
structure Conjugates (F : X → X) where
  V : X → X
  P : X → X
  U : X → X
  W : X → X
  t : Int
  s : Int
  fAdd : ∀ x y, F (x+y) = F x + F y
  vAdd : ∀ x y, V (x+y) = V x + V y
  pAdd : ∀ x y, P (x+y) = P x + P y
  uAdd : ∀ x y, U (x+y) = U x + U y
  wAdd : ∀ x y, W (x+y) = W x + W y
  onto : ∀ x, ∃ y, F y = x
  fv : ∀ x, F (V x) = p • x
  vf : ∀ x, V (F x) = p • x
  exchange : ∀ x, P (F x) = F x - F (P x)
  trace : ∀ x, P (F (F x)) + P (V (V x)) = (3-2*p) • P x
  first : ∀ x, U x + W x = t • P x
  second : ∀ x, U (F (F x)) + W (V (V x)) = s • P x
  outside : ((3-2*p)*t-2*s)%49 ≠ 0
  sevenths : ∀ x : X, ∃ y, (7:Int) • y = x

namespace Conjugates
variable (r : Conjugates F)

theorem commute (x : X) : F (r.V x) = r.V (F x) := by rw [r.fv,r.vf]

theorem both (x : X) : F (F x) + r.V (r.V x) = (3-2*p) • x := by
  obtain ⟨y,rfl⟩ := r.onto x
  have h := r.trace (F y)
  rw [← r.commute,← r.commute,r.exchange (F (F y)),
    r.exchange (r.V (r.V y)),r.exchange y] at h
  have e := congrArg F (r.trace y)
  rw [r.fAdd,mapCoeff r.fAdd] at e
  rw [← r.commute,← r.commute]
  rw [IntModule.zsmul_sub] at h
  grind

def real (x : X) := F x + r.V x

theorem realAdd (x y : X) : r.real (x+y) = r.real x + r.real y := by
  rw [real,real,real,r.fAdd,r.vAdd]
  grind

theorem realSquare (x : X) : r.real (r.real x) = x+x+x := by
  have eq := r.both x
  rw [real,real,r.fAdd,r.vAdd,r.fv,r.vf]
  unfold p at *
  grind

theorem realCommute (x : X) : F (r.real x) = r.real (F x) := by
  rw [real,real,r.fAdd,r.commute]

theorem realTrace (x : X) : shift F x = r.real (F x) := by
  rw [shift,real,r.vf]

/-- On the three-torsion F² − 1 equals FS, since p acts by −1. -/
theorem nReal {x : X} (h : Three x) : Jordan.N F x = F (r.real x) := by
  rw [Jordan.N,real,r.fAdd,r.fv]
  unfold p
  unfold Three at h
  grind

include r in
theorem nNil {x : X} (h : Three x) : Jordan.N F (Jordan.N F x) = 0 := by
  rw [r.nReal (Jordan.threeImage (Jordan.nAdd r.fAdd) h),r.nReal h,← r.realCommute,
    r.realSquare]
  unfold Three at h
  rw [h,mapZero r.fAdd,mapZero r.fAdd]

include r in
theorem fNonzero {x : X} (h : Three x) (ne : x ≠ 0) : F x ≠ 0 := by
  intro e
  have eq := r.nReal h
  rw [Jordan.N, r.realCommute, e, mapZero r.fAdd, mapZero r.realAdd] at eq
  grind

include r in
/-- A third preimage of a nonzero three-torsion point rules out S = 0
    on all of A[3], since S² = 3. -/
theorem moved (thirds : ∀ x : X, ∃ y, y+y+y = x) {z : X} (hz : Three z)
    (nz : z ≠ 0) : ∃ x, Three x ∧ Jordan.N F x ≠ 0 := by
  have aux : ∃ x, Three x ∧ r.real x ≠ 0 := by
    by_cases e : r.real z = 0
    · obtain ⟨y,hy⟩ := thirds z
      refine ⟨r.real y,?_,?_⟩
      · unfold Three
        rw [← r.realAdd,← r.realAdd,hy,e]
      · rw [r.realSquare,hy]
        exact nz
    exact ⟨z,hz,e⟩
  obtain ⟨x,hx,ne⟩ := aux
  exact ⟨x,hx,by rw [r.nReal hx]; exact r.fNonzero (Jordan.threeImage r.realAdd hx) ne⟩

/-- Project either x or Fx to the first factor. They cannot both lose
    the nonzero N-image, as F exchanges the two axes. -/
theorem seedExists (proj : ∀ x, r.P (r.P x) = r.P x)
    (thirds : ∀ x : X, ∃ y, y+y+y = x) {z : X} (hz : Three z) (nz : z ≠ 0) :
    ∃ a : Jordan.Seed F, a.P = r.P := by
  obtain ⟨x,hx,ne⟩ := r.moved thirds hz nz
  have chooseAxis : ∃ y, Three y ∧ Jordan.N F (r.P y) ≠ 0 := by
    by_cases e : Jordan.N F (r.P x) = 0
    · refine ⟨F x,Jordan.threeImage r.fAdd hx,?_⟩
      have comm (v : X) : Jordan.N F (F v) = F (Jordan.N F v) := by
        simp only [Jordan.N,AddCommGroup.sub_eq_add_neg,r.fAdd,mapNeg r.fAdd]
      rw [r.exchange,AddCommGroup.sub_eq_add_neg,Jordan.nAdd r.fAdd,
        mapNeg (Jordan.nAdd r.fAdd),comm,comm,e,mapZero r.fAdd]
      have non := r.fNonzero (Jordan.threeImage (Jordan.nAdd r.fAdd) hx) ne
      grind
    exact ⟨x,hx,e⟩
  obtain ⟨y,hy,move⟩ := chooseAxis
  have hp := Jordan.threeImage r.pAdd hy
  exact ⟨⟨r.fAdd,r.P,r.pAdd,r.exchange,r.P y,hp,proj y,move,r.nNil hp⟩,rfl⟩

def delta (x : X) := F (F x) - r.V (r.V x)
def gap (x : X) := r.U x - r.W x

theorem deltaAdd (x y : X) : r.delta (x+y) = r.delta x + r.delta y := by
  simp only [delta,r.fAdd,r.vAdd]
  grind

theorem gapAdd (x y : X) : r.gap (x+y) = r.gap x + r.gap y := by
  simp only [gap,r.uAdd,r.wAdd]
  grind

theorem deltaSquare (x : X) : r.delta (r.delta x) = (-49*D) • x := by
  have e := r.both (F (F x))
  have h := r.both (r.V (r.V x))
  have t := congrArg (fun y : X => (3-2*p) • y) (r.both x)
  simp only [delta,AddCommGroup.sub_eq_add_neg,r.fAdd,r.vAdd,mapNeg r.fAdd,mapNeg r.vAdd,
    r.fv,r.vf,mapCoeff r.vAdd,mapCoeff r.fAdd,IntModule.zsmul_add] at e h t ⊢
  unfold p D at *
  grind

def residue : Int := (3-2*p)*r.t - 2*r.s

theorem gapDelta (x : X) : r.gap (r.delta x) = -(r.residue • r.P x) := by
  have l := r.first (F (F x))
  have v := r.first (r.V (r.V x))
  have e := r.second x
  have c := congrArg (fun y : X => r.t • y) (r.trace x)
  rw [IntModule.zsmul_add,← IntModule.mul_zsmul,Int.mul_comm r.t] at c
  simp only [gap,delta,AddCommGroup.sub_eq_add_neg,r.uAdd,r.wAdd,mapNeg r.uAdd,mapNeg r.wAdd]
  rw [residue,IntModule.sub_zsmul,IntModule.mul_zsmul 2]
  grind

theorem gapScaled (x : X) :
    (49*D) • r.gap x = r.residue • r.P (r.delta x) := by
  have e := r.gapDelta (r.delta x)
  rw [r.deltaSquare,mapCoeff r.gapAdd,Int.neg_mul,IntModule.neg_zsmul] at e
  grind

/-- The inverse table is used only for units modulo seven. -/
def inv (b : Int) :=
  if b%7=1 then (1:Int) else if b%7=2 then 4 else if b%7=3 then 5 else
  if b%7=4 then 2 else if b%7=5 then 3 else 6

theorem bezout (b : Int) (nz : b%7 ≠ 0) :
    inv b*b + 7*((1-inv b*b)/7) = 1 := by
  unfold inv
  rcases (show b%7=1 ∨ b%7=2 ∨ b%7=3 ∨ b%7=4 ∨ b%7=5 ∨ b%7=6 by omega)
    with h|h|h|h|h|h <;> simp only [h] <;> simp <;> omega

def coeff : Int × Int :=
  if r.residue%7 = 0 then
    (inv (r.residue/7), (1-inv (r.residue/7)*(r.residue/7))/7)
  else
    (7*inv r.residue, (1-inv r.residue*r.residue)/7)

/-- For every trace difference outside 49Z a combination equals seven. -/
theorem coeffEq : r.coeff.1*r.residue+49*r.coeff.2=7 := by
  have out : r.residue%49 ≠ 0 := r.outside
  unfold coeff
  split
  · rename_i e
    have h := bezout (r.residue/7) (by omega)
    have eq : inv (r.residue/7)*r.residue = 7*(inv (r.residue/7)*(r.residue/7)) := by
      rw [← Int.mul_assoc,Int.mul_comm 7,Int.mul_assoc,show 7*(r.residue/7)=r.residue by omega]
    dsimp only
    omega
  · rename_i e
    have h := bezout _ e
    dsimp only
    rw [Int.mul_assoc]
    omega

def axis (a b : Int) (x : X) :=
  (a*D) • r.gap x + b • r.P (r.delta x)

theorem axisAdd (a b : Int) (x y : X) : r.axis a b (x+y) = r.axis a b x + r.axis a b y := by
  simp only [axis,r.gapAdd,r.deltaAdd,r.pAdd,IntModule.zsmul_add]
  grind

theorem axisSeven (a b : Int) (bez : a*r.residue+49*b=7) (x : X) :
    (7:Int) • r.axis a b x = r.P (r.delta x) := by
  obtain ⟨y,rfl⟩ := r.sevenths x
  have calc49 : (49:Int) • r.axis a b y = (7:Int) • r.P (r.delta y) := by
    rw [axis,IntModule.zsmul_add,← IntModule.mul_zsmul,← IntModule.mul_zsmul,
      show 49*(a*D)=a*(49*D) by grind,IntModule.mul_zsmul a,r.gapScaled,
      ← IntModule.mul_zsmul,← IntModule.add_zsmul,bez]
  rw [mapCoeff (r.axisAdd a b),mapCoeff r.deltaAdd,mapCoeff r.pAdd,
    ← IntModule.mul_zsmul,show (7:Int)*7=49 by decide,calc49]

/-- Transport along F and V gives p times the complementary projection.
    Correct that coefficient using p+1 = 7 · 234087072. -/
def root (a b : Int) (x : X) :=
  r.axis a b x - F (r.axis a b (r.V x)) +
    (234087072:Int) • (r.delta x - r.P (r.delta x))

theorem rootAdd (a b : Int) (x y : X) : r.root a b (x+y) = r.root a b x + r.root a b y := by
  simp only [root,r.axisAdd,r.fAdd,r.vAdd,r.deltaAdd,r.pAdd,
    AddCommGroup.sub_eq_add_neg,AddCommGroup.neg_add,IntModule.zsmul_add]
  grind

theorem transport (x : X) :
    F (r.P (r.delta (r.V x))) = p • (r.delta x - r.P (r.delta x)) := by
  have e : F (r.delta (r.V x)) = p • r.delta x := by
    simp only [delta,AddCommGroup.sub_eq_add_neg,r.fAdd,mapNeg r.fAdd,r.fv,
      mapCoeff r.fAdd,IntModule.zsmul_add,
      IntModule.zsmul_neg]
  have eq := r.exchange (r.delta (r.V x))
  rw [e,mapCoeff r.pAdd] at eq
  rw [IntModule.zsmul_sub]
  grind

theorem rootSeven (a b : Int) (bez : a*r.residue+49*b=7) (x : X) :
    (7:Int) • r.root a b x = r.delta x := by
  rw [root,IntModule.zsmul_add,IntModule.zsmul_sub,← mapCoeff r.fAdd,
    r.axisSeven a b bez,r.axisSeven a b bez,r.transport]
  rw [← IntModule.mul_zsmul,show (7:Int)*234087072=p+1 by decide,
    IntModule.add_zsmul,IntModule.one_zsmul]
  grind

def lam (x : X) :=
  (4:Int) • r.root r.coeff.1 r.coeff.2 x + (12:Int) • x - (shift F x + (9:Int) • x)

theorem lamAdd (x y : X) : r.lam (x+y) = r.lam x + r.lam y := by
  simp only [lam,shift,r.rootAdd,r.fAdd,IntModule.zsmul_add]
  grind

theorem order (x : X) : (7:Int) • r.lam x = shift F x + (9:Int) • x := by
  have e := r.rootSeven _ _ r.coeffEq x
  have t := r.both x
  unfold lam shift
  unfold delta at e
  unfold p at *
  grind

end Conjugates

/-- A trace outside 49Z characterizes the larger of the two orders.
    In the full lattice choose λ. In the smaller lattice all pairings
    against the difference of Frobenius and its conjugate vanish mod 49. -/
theorem traceCriterion {L : Int → Int → Prop} (h : ThetaConductor.Between L) :
    L = ThetaConductor.lattice 1 ↔
      ∃ t s : Int, L t ((3-2*p)*t-2*s) ∧ ((3-2*p)*t-2*s)%49 ≠ 0 := by
  constructor
  · intro full
    rw [full]
    refine ⟨3,((3-2*p)*3-7*D)/2,⟨0,1,by decide,by decide⟩,by decide⟩
  · rintro ⟨t,s,member,out⟩
    rcases ThetaConductor.classify h with small|full
    · rw [small] at member
      obtain ⟨a,b,_,eq⟩ := member
      apply False.elim
      apply out
      rw [eq,show 7*D*(7*b) = 49*(D*b) by grind,Int.mul_emod_right]
    exact full

variable {d : Fin 3} {K : Triple → Plane → Prop} {l : DeckData d K}

/-- Geometric data before forming S or the integral generator on A. -/
structure Surface (l : DeckData d K) where
  pair : Conjugates l.ar.FA
  elliptic : ∀ x, l.ar.pi (l.ar.pi x) = -(p • x)
  thirds : ∀ x : l.geom.A, ∃ y, y+y+y = x
  bound : ∃ label : {x : l.geom.A // Three x} → Fin 81, Function.Injective label

namespace Surface
variable (s : Surface l)

def factors : Factors l :=
  ⟨l.ar.hd,s.pair.real,s.pair.realAdd,s.pair.realSquare,s.pair.realTrace,
    s.pair.realCommute,s.elliptic⟩

def ordinary : OrdinaryData l :=
  ⟨s.factors,s.pair.lam,s.pair.lamAdd,s.pair.order,s.pair.sevenths,s.thirds,l.ar.allThree s.bound⟩

end Surface

theorem differenceDual {I : Type} {M : I → Type} [∀ i, IntModule (M i)]
    (L : Adjoints M) {i : I} {u v f g : M i → M i}
    (a : L.rel i i u v) (b : L.rel i i f g) :
    L.rel i i (fun x => u x - f x) (fun x => v x - g x) := by
  apply L.changeMaps (L.sum a (L.scale b (-1)))
  all_goals intro x; grind

namespace Conjugates
variable {I : Type} {M : I → Type} [∀ i, IntModule (M i)] {i : I}
variable {f : M i → M i} (r : Conjugates f) (L : Adjoints M)

/-- Build the adjoint using only the two conjugate summands and the
    relative Frobenius duality. No divided endomorphism is an input. -/
theorem dual (frob : L.rel i i f r.V) (proj : L.rel i i r.P r.P)
    (component : L.rel i i r.U r.W) : ∃ g, L.rel i i r.lam g := by
  have delta := differenceDual L (L.comp frob frob) (L.comp (L.swap frob) (L.swap frob))
  have gap := differenceDual L component (L.swap component)
  have part := L.comp delta proj
  have axis := L.sum (L.scale gap (r.coeff.1*D)) (L.scale part r.coeff.2)
  have other := L.comp (L.comp (L.swap frob) axis) frob
  have root := L.sum (differenceDual L axis other) (L.scale (differenceDual L delta part) 234087072)
  have sh := L.sum (L.comp frob frob) (L.scale (L.one i) p)
  exact ⟨_, differenceDual L (L.sum (L.scale root 4) (L.scale (L.one i) 12))
    (L.sum sh (L.scale (L.one i) 9))⟩

section
variable (r : Conjugates F)

/-- Change from the product polarization to the smooth one using H = 2+S. -/
def H (x : X) := (2:Int) • x + r.real x
def Hinv (x : X) := (2:Int) • x - r.real x

theorem changeInverse (x : X) : r.H (r.Hinv x) = x ∧ r.Hinv (r.H x) = x := by
  simp only [H,Hinv,AddCommGroup.sub_eq_add_neg,r.realAdd,mapNeg r.realAdd,
    mapCoeff r.realAdd,r.realSquare]
  grind

theorem vReal (x : X) : r.V (r.real x) = r.real (r.V x) := by
  rw [real,real,r.vAdd,r.commute]

theorem lamReal (x : X) : r.lam (r.real x) = r.real (r.lam x) := by
  obtain ⟨y,rfl⟩ := r.sevenths x
  rw [mapCoeff r.realAdd,mapCoeff r.lamAdd,mapCoeff r.lamAdd,r.order,r.order,
    shift,shift,r.realCommute,r.realCommute,r.realAdd,r.realAdd,mapCoeff r.realAdd,
    mapCoeff r.realAdd]

theorem vH (x : X) : r.V (r.H x) = r.H (r.V x) := by
  rw [H,H,r.vAdd,mapCoeff r.vAdd,r.vReal]

theorem barH (x : X) :
    (3:Int) • r.H x - r.lam (r.H x) = r.H ((3:Int) • x - r.lam x) := by
  simp only [H,AddCommGroup.sub_eq_add_neg,r.lamAdd,r.lamReal,mapCoeff r.lamAdd,
    r.realAdd,mapNeg r.realAdd,mapCoeff r.realAdd]
  grind

end

theorem conjugate (frob : L.rel i i f r.V) (proj : L.rel i i r.P r.P)
    (component : L.rel i i r.U r.W) :
    L.rel i i r.lam (fun x => (3:Int) • x - r.lam x) := by
  obtain ⟨g,adj⟩ := r.dual L frob proj component
  have trace := L.transfer (L.scale adj 7)
    (L.sum (L.sum (L.comp frob frob) (L.scale (L.one i) p)) (L.scale (L.one i) 9))
    r.order
  apply L.changeMaps adj (fun _ => rfl)
  intro x
  obtain ⟨y,rfl⟩ := r.sevenths x
  have h := r.both y
  rw [mapCoeff (L.additive (L.swap adj)),trace,mapCoeff r.lamAdd,r.order,shift]
  unfold p at *
  grind

end Conjugates

/-- The adjunction law on the ordinary product uses only one object.
    Explicitly distinguish it from adjunction for the smooth theta curve. -/
abbrev OrdinarySites (X : Type) (_ : Unit) := X

structure ThetaChange {g : ThetaCover.Diagram} (r : Conjugates l.ar.FA)
    (smooth : Duals l.geom g) where
  product : Adjoints (OrdinarySites l.geom.A)
  frob : product.rel () () l.ar.FA r.V
  projector : product.rel () () r.P r.P
  component : product.rel () () r.U r.W
  transport : ∀ {u v w : l.geom.A → l.geom.A}, product.rel () () u v →
    (∀ x, v (r.H x) = r.H (w x)) → smooth.rel .A .A u w

namespace ThetaChange
variable {g : ThetaCover.Diagram} {r : Conjugates l.ar.FA} {smooth : Duals l.geom g}
variable (a : ThetaChange (l:=l) r smooth)
include a

theorem frobenius : smooth.rel .A .A l.ar.FA r.V :=
  a.transport a.frob (w:=r.V) r.vH

theorem generator : smooth.rel .A .A r.lam (fun x => (3:Int) • x - r.lam x) :=
  a.transport (r.conjugate (M:=OrdinarySites l.geom.A) (i:=()) a.product a.frob a.projector a.component) r.barH

end ThetaChange

#print axioms Conjugates.commute
#print axioms Conjugates.both
#print axioms Conjugates.realAdd
#print axioms Conjugates.realSquare
#print axioms Conjugates.realCommute
#print axioms Conjugates.realTrace
#print axioms Conjugates.nReal
#print axioms Conjugates.nNil
#print axioms Conjugates.fNonzero
#print axioms Conjugates.moved
#print axioms Conjugates.seedExists
#print axioms Conjugates.deltaAdd
#print axioms Conjugates.gapAdd
#print axioms Conjugates.deltaSquare
#print axioms Conjugates.gapDelta
#print axioms Conjugates.gapScaled
#print axioms Conjugates.bezout
#print axioms Conjugates.axisAdd
#print axioms Conjugates.axisSeven
#print axioms Conjugates.rootAdd
#print axioms Conjugates.transport
#print axioms Conjugates.rootSeven
#print axioms Conjugates.coeffEq
#print axioms Conjugates.lamAdd
#print axioms Conjugates.order
#print axioms traceCriterion
#print axioms differenceDual
#print axioms Conjugates.dual
#print axioms Conjugates.changeInverse
#print axioms Conjugates.vReal
#print axioms Conjugates.lamReal
#print axioms Conjugates.vH
#print axioms Conjugates.barH
#print axioms Conjugates.conjugate
#print axioms ThetaChange.frobenius
#print axioms ThetaChange.generator

end ThetaWitness
