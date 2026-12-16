import Twist

namespace ThetaTwist
open ThetaWitness Lean.Grind

def sub9 (x y : Lift) : Lift :=
  ((x.1.1-y.1.1,x.1.2-y.1.2),(x.2.1-y.2.1,x.2.2-y.2.2))

def inc (v : V3) : Lift := ((embed v.1.1,embed v.1.2),(embed v.2.1,embed v.2.2))
def triple (x : Lift) : Lift := (scale 3 x.1,scale 3 x.2)
def line (m : Fin 3) : Lift := inc ((0,0),(0,m))
def nil9 : Lift := ((0,0),(0,0))

theorem overIff (x : Lift) (m : Fin 3) : over m x ↔ triple x = line m := by
  have eq : ∀ i : Fin 9, ∀ a : Fin 3, low i = a ↔ 3*i = embed a := by decide +kernel
  obtain ⟨⟨i,j⟩,⟨l,k⟩⟩ := x
  simp only [over,eq,triple,line,inc,scale,Prod.mk.injEq]
  exact and_assoc.symm

theorem thirdChart (x : Lift) (h : triple x = nil9) : ∃ v, x = inc v := by
  obtain ⟨⟨i,j⟩,⟨l,k⟩⟩ := x
  simp only [triple,nil9,scale,Prod.mk.injEq] at h
  exact ⟨((high i,high j),(high l,high k)),Prod.ext
    (Prod.ext ((liftShape i 0).1.mp h.1.1) ((liftShape j 0).1.mp h.1.2))
    (Prod.ext ((liftShape l 0).1.mp h.2.1) ((liftShape k 0).1.mp h.2.2))⟩

theorem onThird (v : V3) : triple (inc v) = nil9 := by
  have eq : ∀ i : Fin 3, (3 : Fin 9)*embed i = 0 := by decide
  simp only [triple,inc,nil9,scale,eq]

/-- turn is the lifted order-three symmetry. bar is its inverse minus
    the identity. Its two nonzero coefficients allow arbitrary bases. -/
structure Rotation where
  turn : Lift → Lift
  bar : Lift → Lift
  left : ∀ x, bar (sub9 (turn x) x) = triple x
  right : ∀ x, sub9 (turn (bar x)) (bar x) = triple x
  s : Fin 3
  t : Fin 3
  hs : s ≠ 0
  ht : t ≠ 0
  chart : ∀ v, bar (inc v) = inc ((0,s*v.2.1),(0,t*v.1.1))

namespace Rotation
variable (r : Rotation)

theorem fixesLine (m : Fin 3) : sub9 (r.turn (line m)) (line m) = nil9 := by
  have h := r.right (inc ((r.t*m,0),(0,0)))
  have eq : r.bar (inc ((r.t*m,0),(0,0))) = line m := by
    rw [r.chart]
    exact (by decide : ∀ s t u : Fin 3, t ≠ 0 →
      inc ((0,s*0),(0,t*(t*u))) = line u) r.s r.t m r.ht
  rw [eq,onThird] at h
  exact h

theorem fixedClass (x : Lift) : same (r.turn x) x ↔ ∃ m, over m x := by
  change (∃ w, sub9 (r.turn x) x = inc (inW w)) ↔ _
  constructor
  · rintro ⟨w,h⟩
    have eq := r.left x
    rw [h,r.chart] at eq
    refine ⟨r.t*w.1,(overIff _ _).mpr ?_⟩
    rw [← eq]
    have mul : ∀ i : Fin 3, i*0 = 0 := by decide
    simp only [inW,mul,line]
  · rintro ⟨m,h⟩
    have e := (overIff x m).mp h
    have f := r.right (sub9 (r.turn x) x)
    rw [r.left,e,r.fixesLine] at f
    obtain ⟨v,hv⟩ := thirdChart _ f.symm
    have b := r.left x
    rw [hv,r.chart,e] at b
    have c : embed (r.s*v.2.1) = embed 0 := congrArg (fun y : Lift => y.1.2) b
    have zero : v.2.1 = 0 :=
      (by decide : ∀ a i : Fin 3, a ≠ 0 → embed (a*i) = embed 0 → i = 0) _ _ r.hs c
    refine ⟨(v.1.1,v.1.2,v.2.2),?_⟩
    rw [hv]
    simp only [inc,inW,zero]

end Rotation

def inv9 (x : Lift) : Lift := (scale (-1) x.1,scale (-1) x.2)

theorem distinctSheets {x y : Lift} {m : Fin 3} (hm : m ≠ 0)
    (hx : over m x) (hy : over m y) : ¬ same x (inv9 y) := by
  rintro ⟨w,h⟩
  have e : x.2.2-(-1)*y.2.2 = embed w.2.2 := congrArg (fun z : Lift => z.2.2) h
  have t : ∀ i j : Fin 9, ∀ k : Fin 3, i-(-1)*j = embed k → low i = -low j := by decide +kernel
  have f := t _ _ _ e
  rw [hx.2.2.2,hy.2.2.2] at f
  exact hm ((by decide : ∀ a : Fin 3, a = -a → a = 0) m f)

variable {E X : Type} [Field E] [IntModule X] {M : Model E X} {d m : Fin 3}

/-- Forget the sign of the lift after taking the W quotient. Only points
    over the chosen m need an interpretation. Equality is tested against
    both signs so the second argument may lie over -m. -/
structure OrbitMap (M : Model E X) (r : Rotation) (d m : Fin 3) where
  point : Lift → X
  base : X
  quotient : ∀ x y, over m x → (over m y ∨ over (-m) y) →
    (point x = point y ↔ same x y ∨ same x (inv9 y))
  symmetry : ∀ x, over m x → point (r.turn x) = base + M.rot (point x)
  natural : ∀ x, over m x → M.F (point x) = point (normalized d x)

theorem overSame {x y : Lift} (h : same x y) (hy : over m y) : over m x := by
  obtain ⟨⟨i,j,k⟩,e⟩ := h
  have coord : ∀ a b : Fin 9, ∀ u : Fin 3, a-b = embed u → low a = low b := by decide +kernel
  have f : x.2.1-y.2.1 = embed 0 := congrArg (fun z : Lift => z.2.1) e
  exact ⟨(coord _ _ i (congrArg (fun z : Lift => z.1.1) e)).trans hy.1,
    (coord _ _ j (congrArg (fun z : Lift => z.1.2) e)).trans hy.2.1,
    (coord _ _ _ f).trans hy.2.2.1,
    (coord _ _ k (congrArg (fun z : Lift => z.2.2) e)).trans hy.2.2.2⟩

variable {r : Rotation} (h : OrbitMap M r d m)

def OrbitMap.fiber (hm : m ≠ 0) : Fiber M d m where
  point := h.point
  base := h.base
  quotient := by
    intro a b ha hb
    rw [h.quotient _ _ ha (.inl hb),or_iff_left (distinctSheets hm ha hb)]
  fixed := by
    intro a ha
    have eq := (r.fixedClass a).mpr ⟨m,ha⟩
    rw [← h.symmetry _ ha]
    exact ((h.quotient _ _ (overSame eq ha) (.inl ha)).mpr (.inl eq)).symm
  liftF := h.natural

include h in
theorem orbitTwist (hd : d ≠ 0) (hm : m ≠ 0) :
    M.A = 0 ∧ ∃ t : E, t ^ p.toNat = t ∧ t^6 = M.B :=
  shortTwist (h.fiber hm) hd hm

#print axioms overIff
#print axioms thirdChart
#print axioms onThird
#print axioms Rotation.fixesLine
#print axioms Rotation.fixedClass
#print axioms distinctSheets
#print axioms overSame
#print axioms OrbitMap.fiber
#print axioms orbitTwist

end ThetaTwist
