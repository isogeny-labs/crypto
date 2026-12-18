import DegreeRegular

/-! Polarization of the integral degree function. The three products
    needed for the scalar identity will be verified by substitution. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section

variable {E : Type} [IntModule E] {d : E → Int}

def Quadratic (d : E → Int) : Prop := ∀ x y, d (x+y)+d (x-y) = 2*d x+2*d y
def polar (d : E → Int) (x y : E) := d (x+y)-d x-d y

theorem polarFlip (d : E → Int) (x y : E) : polar d x y = polar d y x := by
  unfold polar
  rw [AddCommMonoid.add_comm x y]
  omega

theorem Quadratic.zero (h : Quadratic d) : d 0 = 0 := by
  have := h 0 0
  rw [AddCommMonoid.add_zero,show (0:E)-0 = 0 by grind] at this
  omega

theorem Quadratic.diag (h : Quadratic d) (x : E) : polar d x x = 2*d x := by
  have e := h x x
  rw [show x-x = 0 by grind,h.zero] at e
  unfold polar; omega

theorem Quadratic.subtract (h : Quadratic d) (x y : E) :
    d (x-y) = d x+d y-polar d x y := by
  have := h x y
  unfold polar; omega

theorem Quadratic.add (h : Quadratic d) (x y z : E) :
    polar d (x+y) z = polar d x z + polar d y z := by
  have a := h (x+z) y
  have b := h (y+z) x
  have c := h z (x-y)
  have e := h x y
  rw [show x+z+y = x+y+z by grind,show x+z-y = z+(x-y) by grind] at a
  rw [show y+z+x = x+y+z by grind,show y+z-x = z-(x-y) by grind] at b
  unfold polar
  omega

theorem Quadratic.scale (h : Quadratic d) (n : Int) (x y : E) :
    polar d (n • x) y = n*polar d x y :=
  mapCoeff (f:=fun x => polar d x y) (fun u v => h.add u v y) n x

theorem Quadratic.square (h : Quadratic d) (n : Int) (x : E) :
    d (n • x) = n*n*d x := by
  have e := h.diag (n • x)
  rw [h.scale,polarFlip d x,h.scale,h.diag] at e
  have c : 2*d (n • x) = 2*(n*n*d x) := by rw [← e]; grind
  omega

theorem Quadratic.shift (h : Quadratic d) (n : Int) (x y : E) :
    d (x+n • y) = d x+n*n*d y+n*polar d x y := by
  have e := polarFlip d x (n • y)
  rw [h.scale,polarFlip d y x] at e
  have s := h.square n y
  unfold polar at *
  omega

theorem Quadratic.relation (h : Quadratic d) (I F S : E) (Q : Int)
    (unit : d I = 1) (power : d F = Q) (second : d S = Q*Q)
    (diff : d (S-I) = d (F-I)*d (F+I)) (next : d (S+F) = Q*d (F+I)) :
    d ((S+Q • I)+(-polar d F I) • F) = 0 := by
  let T := polar d F I
  have plus : d (F+I) = Q+1+T := by unfold T polar; omega
  have si : polar d S I = T*T-2*Q := by
    rw [h.subtract,h.subtract,plus,second,power,unit] at diff
    change Q*Q+1-polar d S I = (Q+1-T)*(Q+1+T) at diff
    grind
  have sf : polar d S F = Q*T := by
    rw [plus] at next
    unfold polar
    rw [second,power,next]
    grind
  rw [h.shift,h.add,h.scale,polarFlip d I F,h.shift,si,sf,second,power,unit]
  change Q*Q+Q*Q*1+Q*(T*T-2*Q)+(-T)*(-T)*Q+(-T)*(Q*T+Q*T) = 0
  grind

#print axioms polarFlip
#print axioms Quadratic.zero
#print axioms Quadratic.diag
#print axioms Quadratic.subtract
#print axioms Quadratic.add
#print axioms Quadratic.scale
#print axioms Quadratic.square
#print axioms Quadratic.shift
#print axioms Quadratic.relation
end
end ThetaWitness.OrdinaryModel.Cubic
