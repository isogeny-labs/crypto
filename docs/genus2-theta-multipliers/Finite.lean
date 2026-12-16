import Twist

/-! On a single finite quotient, commutation with Frobenius does not imply
    separation. Work with representatives in the product modulo the graph.
    Its ordered pair of signs is the identity on the two eigenlines. -/
namespace ThetaFinite
open ThetaWitness

abbrev Product9 := Lift × Lift
def addPair (x y : Local) : Local := (x.1+y.1,x.2+y.2)
def plus (x y : Lift) : Lift := (addPair x.1 y.1,addPair x.2 y.2)
def add (x y : Product9) : Product9 := (plus x.1 y.1,plus x.2 y.2)
def origin : Lift := ((0,0),(0,0))
def graph (w : Triple) : Product9 :=
  let i := embed w.1
  let j := embed w.2.1
  let k := embed w.2.2
  (((i,j),(0,k)),((k,i),(-k,-i)))

def baseF (d : Fin 3) (x : Lift) : Lift :=
  (ThetaTwist.blockF 1 (4*sign9 d) x.1,ThetaTwist.blockF 1 (-4*sign9 d) x.2)
def pi (x : Local) : Local := (7*x.1,2*x.2)
def pairF (d : Fin 3) (x : Lift) : Lift :=
  if d = 1 then (pi x.1,pi x.2) else (pi x.2,pi x.1)
def frob (d : Fin 3) (x : Product9) : Product9 := (baseF d x.1,pairF d x.2)

def signal (d e : Fin 3) (i : Fin 9) : Lift :=
  let a : Local := if d = 1 then (0,3*i) else (3*i,0)
  if e = 1 then (a,(0,0)) else (a,a)

def mixed (d e : Fin 3) (x : Product9) : Product9 := (origin,signal d e x.1.1.1)

theorem linear (d e : Fin 3) (x y : Product9) :
    mixed d e (add x y) = add (mixed d e x) (mixed d e y) := by
  refine Prod.ext rfl ?_
  change signal d e (x.1.1.1+y.1.1.1) = plus (signal d e x.1.1.1) (signal d e y.1.1.1)
  by_cases u : d = 1 <;> by_cases v : e = 1 <;>
    simp [u,v,signal,plus,addPair,Lean.Grind.Semiring.left_distrib]

theorem killsGraph (d e : Fin 3) (w : Triple) :
    mixed d e (graph w) = (origin,origin) := by
  exact Prod.ext rfl ((by decide +kernel :
    ∀ b c i : Fin 3, signal b c (embed i) = origin) d e w.1)

theorem independent (d e : Fin 3) (x : Product9) (w : Triple) :
    mixed d e (add x (graph w)) = mixed d e x := by
  rw [linear,killsGraph]
  simp only [add,plus,origin,addPair,Fin.add_zero]

theorem onGraph (d : Fin 3) (hd : d ≠ 0) (w : Triple) :
    frob d (graph w) = graph (frobW d w) := by
  obtain ⟨i,j,k⟩ := w
  revert d i j k
  decide +kernel

theorem frobLinear (d : Fin 3) (x y : Product9) :
    frob d (add x y) = add (frob d x) (frob d y) := by
  by_cases u : d = 1 <;>
    simp only [frob,baseF,pairF,add,addPair,plus,pi,ThetaTwist.blockF,timesS,
      scale,Prod.mk.injEq,Lean.Grind.Semiring.left_distrib,u,ite_true,ite_false] <;> grind

theorem frobClass (d : Fin 3) (hd : d ≠ 0) (x : Product9) (w : Triple) :
    frob d (add x (graph w)) = add (frob d x) (graph (frobW d w)) := by
  rw [frobLinear,onGraph _ hd]

theorem commutes (d e : Fin 3) (hd : d ≠ 0) (x : Product9) :
    mixed d e (frob d x) = frob e (mixed d e x) := by
  have zero : ∀ b, origin = baseF b origin := by decide +kernel
  have act : ∀ b : Fin 3, ∀ i j : Fin 9, b ≠ 0 →
      3*(ThetaTwist.blockF 1 (4*sign9 b) (i,j)).1 =
        (if b=1 then 2 else 7)*(3*i) := by decide +kernel
  refine Prod.ext (zero e) ?_
  change signal d e (ThetaTwist.blockF 1 (4*sign9 d) x.1.1).1 =
    pairF e (signal d e x.1.1.1)
  have a := act d x.1.1.1 x.1.1.2 hd
  by_cases u : d = 1 <;> by_cases v : e = 1 <;>
    simp only [u,v,signal,pairF,pi,ite_true,ite_false,Prod.mk.injEq] at a ⊢ <;> grind

def sample : Product9 := (((1,0),(0,0)),origin)

/-- The image of this ordinary class has no ordinary representative, even
    after adding a graph element. -/
theorem escapes (d e : Fin 3) (u : Lift) (w : Triple) :
    mixed d e sample ≠ add (u,origin) (graph w) := by
  intro eq
  have a := congrArg (fun x : Product9 => addPair x.2.1 x.2.2) eq
  have nz : ∀ b c : Fin 3, addPair (signal b c 1).1 (signal b c 1).2 ≠ (0,0) := by decide
  have cancel : ∀ i : Fin 9, 0+i+(0+ -i) = 0 := by decide
  apply nz d e
  exact a.trans (Prod.ext (cancel _) (cancel _))

/-- The first ordinary coordinate of a triple is zero modulo three.
    The generator stays nonzero modulo three after every graph shift. -/
theorem noThird (x : Product9) (w : Triple) :
    add (add x x) x ≠ add sample (graph w) := by
  intro eq
  have h : x.1.1.1+x.1.1.1+x.1.1.1 = 1+embed w.1 :=
    congrArg (fun v : Product9 => v.1.1.1) eq
  exact (by decide +kernel : ∀ i : Fin 9, ∀ j : Fin 3, i+i+i ≠ 1+embed j) _ _ h

#print axioms noThird
#print axioms linear
#print axioms killsGraph
#print axioms independent
#print axioms onGraph
#print axioms frobLinear
#print axioms frobClass
#print axioms commutes
#print axioms escapes

end ThetaFinite
