import Witness
import Diagram

/-! Work on geometric points. The direction d is the negative of
the source Frobenius sign e. V has coordinates ((i,j),(l,k)). -/
namespace ThetaWitness
open Lean.Grind

def sumPlane (x y : Plane) : Plane := (x.1+y.1,x.2+y.2)
def timesPlane (n : Fin 3) (x : Plane) : Plane := (n*x.1,n*x.2)
def onPlane (d : Fin 3) (x : Plane) : Plane := (d*x.1,-d*x.2)
/-! Kernels on W_e × Δ. The coordinates of W_e are i,j,k and H_e is
    the middle axis. On W_e, F acts by e + S/2 on the first component
    and by -e on the last axis. Here d = -e in F₃. -/
abbrev Triple := Fin 3 × Fin 3 × Fin 3
def addW (a b : Triple) : Triple := (a.1+b.1,a.2.1+b.2.1,a.2.2+b.2.2)
def subW (a b : Triple) : Triple := (a.1-b.1,a.2.1-b.2.1,a.2.2-b.2.2)
def subPlane (a b : Plane) : Plane := (a.1-b.1,a.2-b.2)
def frobW (d : Fin 3) (a : Triple) : Triple := (-d*a.1,-d*a.2.1+2*a.1,d*a.2.2)
def projectW (a : Triple) : Plane := (a.2.2,a.1)

abbrev V3 := Plane × Plane
def addV (x y : V3) : V3 := (sumPlane x.1 y.1,sumPlane x.2 y.2)
def subV (x y : V3) : V3 := (subPlane x.1 y.1,subPlane x.2 y.2)
def inW (w : Triple) : V3 := ((w.1,w.2.1),(0,w.2.2))
def generator : V3 := ((0,0),(1,0))

/-- On three-torsion, S(i,j)=(0,i) and 7J acts by d and -d. -/
def twiceF (d : Fin 3) (x : V3) : V3 :=
  addV ((0,x.1.1),(0,x.2.1)) (timesPlane d x.1,timesPlane (-d) x.2)

def onV (d : Fin 3) (x : V3) : V3 :=
  ((-d*x.1.1,-d*x.1.2+2*x.1.1),(d*x.2.1,d*x.2.2+2*x.2.1))

open ThetaCover.Diagram (Three mapZero mapNeg)
namespace Jordan
variable {X Y : Type} [IntModule X] [IntModule Y]

def sm (a : Fin 3) (x : X) := if a = 0 then 0 else if a = 1 then x else -x

theorem cases3 (a : Fin 3) : a = 0 ∨ a = 1 ∨ a = 2 := by revert a; decide

theorem smAdd {x : X} (h : Three x) (a b : Fin 3) : sm (a+b) x = sm a x + sm b x := by
  unfold Three at h
  rcases cases3 a with rfl|rfl|rfl <;> rcases cases3 b with rfl|rfl|rfl <;> simp [sm] <;> grind

theorem smInj {x : X} (h : Three x) (ne : x ≠ 0) :
    Function.Injective (fun a => sm a x) := by
  intro a b
  unfold Three at h
  have neg : -x ≠ 0 := by
    intro e
    have k := AddCommGroup.neg_add_cancel x
    rw [e,AddCommMonoid.zero_add] at k
    exact ne k
  have diff : x ≠ -x := by
    intro e
    have k : x+x = 0 := by
      calc
        x+x = -x+x := congrArg (fun z => z+x) e
        _ = 0 := AddCommGroup.neg_add_cancel x
    rw [k,AddCommMonoid.zero_add] at h
    exact ne h
  rcases cases3 a with rfl|rfl|rfl <;> rcases cases3 b with rfl|rfl|rfl <;> simp [sm] <;> grind

theorem natural {f : X → Y} (add : ∀ x y, f (x+y) = f x + f y) (a : Fin 3) (x : X) :
    f (sm a x) = sm a (f x) := by
  unfold sm
  split
  · exact mapZero add
  split
  · rfl
  exact mapNeg add _

theorem smZero (a : Fin 3) : sm a (0 : X) = 0 := by
  rcases cases3 a with rfl|rfl|rfl <;> simp [sm] <;> grind

theorem threeImage {f : X → Y} (add : ∀ x y, f (x+y) = f x + f y) {x : X}
    (hx : Three x) : Three (f x) := by
  unfold Three at *
  rw [← add,← add,hx,mapZero add]

/-- Change to the orbit coordinates x, Nx, Fx, FNx where N = F² − 1. -/
def mix (d : Fin 3) (z : V3) : V3 :=
  let ((i,j),(l,k)) := z
  ((i+l,d*(k-j)),(d*(l-i),j+k+d*(l-i)))

def unmix (d : Fin 3) (z : V3) : V3 :=
  let ((a,b),(c,e)) := z
  ((2*(a-d*c),2*(e-c-d*b)),(2*(a+d*c),2*(e-c+d*b)))

def step (v : V3) : V3 := ((v.2.1,v.2.1+v.2.2),v.1)

theorem mixInj {d : Fin 3} (hd : d ≠ 0) : Function.Injective (mix d) := by
  have back : ∀ z, unmix d (mix d z) = z := by
    intro ⟨⟨i,j⟩,⟨l,k⟩⟩
    revert d i j l k
    decide +kernel
  intro x y h
  rw [← back x,h,back]

theorem mixAction {d : Fin 3} (hd : d ≠ 0) (z : V3) :
    addV (step (mix d z)) (step (mix d z)) = mix d (twiceF d z) := by
  obtain ⟨⟨i,j⟩,⟨l,k⟩⟩ := z
  revert d i j l k
  decide +kernel

theorem mixSwap (d : Fin 3) (z : V3) : mix d z = mix (-d) (z.2,z.1) := by
  obtain ⟨⟨i,j⟩,⟨l,k⟩⟩ := z
  revert d i j l k
  decide +kernel

theorem mixAdd (d : Fin 3) (x y : V3) :
    mix d (addV x y) = addV (mix d x) (mix d y) := by
  have plus : ∀ i j k l : Fin 3, (i+j)+(k+l)=(i+k)+(j+l) := by decide
  have diff : ∀ d i j k l : Fin 3, d*((i+j)-(k+l))=d*(i-k)+d*(j-l) := by decide
  obtain ⟨⟨i,j⟩,⟨l,k⟩⟩ := x
  obtain ⟨⟨u,v⟩,⟨w,z⟩⟩ := y
  simp only [mix,addV,sumPlane,diff]
  rw [plus i u l w,plus j v k z,plus (j+k) (v+z)]

def N (F : X → X) (x : X) := F (F x)-x

theorem nAdd {F : X → X} (add : ∀ x y, F (x+y) = F x + F y) (x y : X) :
    N F (x+y) = N F x + N F y := by
  simp only [N,add]
  grind

structure Seed (F : X → X) where
  add : ∀ x y, F (x+y) = F x + F y
  P : X → X
  pAdd : ∀ x y, P (x+y) = P x + P y
  exchange : ∀ x, P (F x) = F x - F (P x)
  x : X
  torsion : Three x
  axis : P x = x
  moved : N F x ≠ 0
  nil : N F (N F x) = 0

namespace Seed
variable {F : X → X} (r : Seed F)

def line (v : Plane) := sm v.1 r.x + sm v.2 (N F r.x)
def block (z : V3) := r.line z.1 + F (r.line z.2)
def read (d : Fin 3) (z : V3) := r.block (mix d z)

theorem lineAdd (u v : Plane) : r.line (sumPlane u v) = r.line u + r.line v := by
  simp only [line,sumPlane,smAdd r.torsion,smAdd (threeImage (nAdd r.add) r.torsion)]
  grind

theorem lineN (u : Plane) : N F (r.line u) = sm u.1 (N F r.x) := by
  rw [line,nAdd r.add,natural (nAdd r.add),natural (nAdd r.add),r.nil,smZero,AddCommMonoid.add_zero]

theorem lineInj : Function.Injective r.line := by
  intro a b h
  have e := congrArg (N F) h
  rw [r.lineN,r.lineN] at e
  have inj := smInj (threeImage (nAdd r.add) r.torsion) r.moved
  have same := inj e
  unfold line at h
  rw [same] at h
  exact Prod.ext same (inj (by grind))

theorem lineAxis (v : Plane) : r.P (r.line v) = r.line v := by
  have h : r.P (N F r.x) = N F r.x := by
    rw [N,AddCommGroup.sub_eq_add_neg,r.pAdd,mapNeg r.pAdd,r.exchange,r.exchange,r.axis]
    rw [show F r.x - F r.x = 0 by grind,mapZero r.add]
    grind
  rw [line,r.pAdd,natural r.pAdd,natural r.pAdd,r.axis,h]

theorem lineSquare (v : Plane) : F (F (r.line v)) = r.line (v.1,v.1+v.2) := by
  have e := r.lineN v
  change F (F (r.line v))-r.line v = sm v.1 (N F r.x) at e
  unfold line at e
  simp only [line,smAdd (threeImage (nAdd r.add) r.torsion)]
  grind

theorem blockInj : Function.Injective r.block := by
  intro x y e
  unfold block at e
  have h := congrArg r.P e
  simp only [r.pAdd,r.exchange,r.lineAxis] at h
  have first : r.line x.1 = r.line y.1 := by grind
  have second : F (r.line x.2) = F (r.line y.2) := by grind
  have ff := congrArg F second
  rw [r.lineSquare,r.lineSquare] at ff
  have he := r.lineInj ff
  have back : ∀ v : Plane, (v.1,v.1+v.2-v.1) = v := by
    intro ⟨a,b⟩; revert a b; decide
  refine Prod.ext (r.lineInj first) ?_
  exact (back x.2).symm.trans ((congrArg (fun u : Plane => (u.1,u.2-u.1)) he).trans (back y.2))

theorem blockAdd (x y : V3) : r.block (addV x y) = r.block x + r.block y := by
  simp only [block,addV,r.lineAdd,r.add]
  grind

theorem blockF (z : V3) : F (r.block z) = r.block (step z) := by
  rw [block,r.add,r.lineSquare,AddCommMonoid.add_comm]; rfl

theorem injective {d : Fin 3} (hd : d ≠ 0) : Function.Injective (r.read d) :=
  fun _ _ e => mixInj hd (r.blockInj e)

theorem plus (d : Fin 3) (x y : V3) : r.read d (addV x y) = r.read d x + r.read d y := by
  rw [read,mixAdd,r.blockAdd]; rfl

theorem twice {d : Fin 3} (hd : d ≠ 0) (z : V3) :
    F (r.read d z) + F (r.read d z) = r.read d (twiceF d z) := by
  rw [read,r.blockF,← r.blockAdd,mixAction hd]; rfl

theorem swap {G : Y → Y} (s : Seed G) {f : X → Y}
    (add : ∀ x y, f (x+y) = f x + f y) (comm : ∀ x, G (f x) = f (F x))
    (seed : f r.x = s.x) (d : Fin 3) (z : V3) :
    f (r.read d z) = s.read (-d) (z.2,z.1) := by
  have move : f (N F r.x) = N G s.x := by
    rw [N,N,AddCommGroup.sub_eq_add_neg,add,mapNeg add,← comm,← comm,seed,AddCommGroup.sub_eq_add_neg]
  rw [read,read,mixSwap d]
  simp only [block,line,add,natural add,← comm,seed,move]

end Seed
end Jordan

#print axioms Jordan.cases3
#print axioms Jordan.smAdd
#print axioms Jordan.smInj
#print axioms Jordan.natural
#print axioms Jordan.smZero
#print axioms Jordan.threeImage
#print axioms Jordan.mixInj
#print axioms Jordan.mixAction
#print axioms Jordan.mixSwap
#print axioms Jordan.mixAdd
#print axioms Jordan.nAdd
#print axioms Jordan.Seed.lineAdd
#print axioms Jordan.Seed.lineN
#print axioms Jordan.Seed.lineInj
#print axioms Jordan.Seed.lineAxis
#print axioms Jordan.Seed.lineSquare
#print axioms Jordan.Seed.blockInj
#print axioms Jordan.Seed.blockAdd
#print axioms Jordan.Seed.blockF
#print axioms Jordan.Seed.injective
#print axioms Jordan.Seed.plus
#print axioms Jordan.Seed.twice
#print axioms Jordan.Seed.swap

end ThetaWitness
