import Std

/-! Necessary order condition for the ordinary numerator T at c = p+1. -/
namespace ThetaOrder

def realPart (a b c d r : Int) :=
  a*a+3*b*b+3*(a*d+b*c)+r*(c*c+3*d*d)

def otherPart (a b c d r : Int) :=
  2*a*b+a*c+3*b*d+2*r*c*d

private theorem add4 {a b c d : Int} (l : a%4 = c%4) (r : b%4 = d%4) :
    (a+b)%4 = (c+d)%4 := by
  rw [Int.add_emod,Int.add_emod c d,l,r]

private theorem mul4 {a b c d : Int} (l : a%4 = c%4) (r : b%4 = d%4) :
    (a*b)%4 = (c*d)%4 := by
  rw [Int.mul_emod,Int.mul_emod c d,l,r]

private def res (a : Int) : Fin 4 := ⟨(a%4).toNat, by omega⟩
private theorem lift4 (a : Int) : (↑(res a).val : Int) = a%4 := by
  simp only [res]; omega

private def evenTable (i : Fin 4) : Prop :=
  ∀ j k l m : Fin 4,
    let a : Int := i.val
    let b : Int := j.val
    let c : Int := k.val
    let d : Int := l.val
    let r : Int := m.val
    r%2 = 1 → realPart a b c d r %4 = 0 → otherPart a b c d r %4 = 0 →
    b%2 = 0 ∧ c%2 = 0 ∧ d%2 = 0

private theorem table (i : Fin 4) : evenTable i := by
  have h : i=0 ∨ i=1 ∨ i=2 ∨ i=3 := by omega
  rcases h with rfl | rfl | rfl | rfl <;> unfold evenTable <;> decide

theorem parity (a b c d r : Int) (odd : r%2 = 1) (x : realPart a b c d r %4 = 0)
    (y : otherPart a b c d r = 0) : b%2 = 0 ∧ c%2 = 0 ∧ d%2 = 0 := by
  have t := table (res a) (res b) (res c) (res d) (res r)
  simp only [lift4] at t
  have h : realPart (a%4) (b%4) (c%4) (d%4) (r%4) %4 = 0 := by
    rw [← x]
    unfold realPart
    repeat (first | rfl | exact Int.emod_emod _ _ | apply add4 | apply mul4)
  have k : otherPart (a%4) (b%4) (c%4) (d%4) (r%4) %4 = 0 := by
    have z : otherPart a b c d r %4 = 0 := by rw [y]; decide
    rw [← z]
    unfold otherPart
    repeat (first | rfl | exact Int.emod_emod _ _ | apply add4 | apply mul4)
  have := t (by omega) h k
  omega

/-- R is the squarefree part times the square of the actual conductor.
    The sign rho is the source eigenvalue of theta on the S-kernel. -/
structure Numerator (p R a b c d : Int) : Prop where
  primeClass : p%12 = 11
  positive : 0 < R
  orderClass : R%8 = 1
  scalar : realPart a b c d ((R+3)/4) = 3*(p+1)
  cross : otherPart a b c d ((R+3)/4) = 0
  source : ∃ rho : Int, (a+rho*c)%3 = 0 ∧ (a-rho*c)%3 ≠ 0

variable {p R a b c d : Int}

theorem completeSquare (h : Numerator p R a b c d) :
    (2*a+3*d)^2+3*(2*b+c)^2+R*(c^2+3*d^2) = 12*(p+1) ∧
    (2*a+3*d)*(2*b+c)+R*c*d = 0 := by
  have e : R = 4*((R+3)/4)-3 := by have := h.orderClass; omega
  have s := h.scalar
  have o := h.cross
  unfold realPart at s
  unfold otherPart at o
  constructor <;> grind

private theorem large {x m : Int} (h : x ≤ -m ∨ m ≤ x) (hm : 0 ≤ m) :
    m^2 ≤ x^2 := by
  rcases h with h | h
  · have := Int.mul_self_le_mul_self hm (show m ≤ -x by omega)
    have e : (-x)*(-x) = x^2 := by grind
    have e' : m*m = m^2 := by grind
    omega
  · have := Int.mul_self_le_mul_self hm h
    have e : x*x = x^2 := by grind
    have e' : m*m = m^2 := by grind
    omega

theorem imaginary (h : Numerator p R a b c d) : 16 ≤ c^2+3*d^2 := by
  have hc : c%3 ≠ 0 := by
    obtain ⟨rho,s,t⟩ := h.source
    intro e
    have k : (rho*c)%3 = 0 := by rw [Int.mul_emod,e]; simp
    omega
  have hr := h.orderClass
  have ⟨be,ce,de⟩ := parity a b c d ((R+3)/4) (by omega)
    (by rw [h.scalar]; have := h.primeClass; omega) h.cross
  by_cases zero : d = 0
  · have z := (completeSquare h).2
    rw [zero] at z
    have az : a ≠ 0 := by
      obtain ⟨rho,s,t⟩ := h.source
      omega
    have e : 2*b+c = 0 := by
      have h0 : (2*a)*(2*b+c) = 0 := by simpa using z
      exact (Int.mul_eq_zero.mp h0).resolve_left (by omega)
    have := large (x:=c) (m:=4) (by omega) (by decide)
    have := Int.sq_nonneg d
    omega
  · have := large (x:=c) (m:=2) (by omega) (by decide)
    have := large (x:=d) (m:=2) (by omega) (by decide)
    omega

theorem conductorBound (h : Numerator p R a b c d) : 4*R ≤ 3*(p+1) := by
  have := Int.mul_le_mul_of_nonneg_left (imaginary h) (Int.le_of_lt h.positive)
  have := (completeSquare h).1
  have := Int.sq_nonneg (2*a+3*d)
  have := Int.sq_nonneg (2*b+c)
  omega

theorem minimalOrder {q : Int} (h : Numerator p (4* q-3) a b c d) (hqp : p ≤ q)
    (hp : 11 ≤ p) : False := by
  have := conductorBound h
  omega

#print axioms parity
#print axioms completeSquare
#print axioms imaginary
#print axioms conductorBound
#print axioms minimalOrder

end ThetaOrder
