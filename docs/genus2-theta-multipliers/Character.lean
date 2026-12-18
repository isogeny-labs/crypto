import Frobenius
import Divisors

/-! The sign of Frobenius on the kernel of pullback is determined by
    its conjugation of the cyclic deck group and its action on constants. -/
namespace ThetaWitness
open Lean.Grind ThetaCover ThetaCover.Sheets
open ThetaCover.Diagram (Three mapZero mapNeg)

variable {g : Diagram} {d : Fin 3}

/-- Geometric Frobenius on points is induced by the arithmetic action
    on coefficients. We need that action on functions with diagonal divisor. -/
structure BaseAction (h : Divisors g) (ar : Arithmetic d g) where
  represent : ∀ x, ∃ a, h.deg a = 0 ∧ h.down a = x
  add : ∀ a b, h.deg a = 0 → h.deg b = 0 → h.down (a+b) = h.down a + h.down b
  principal : ∀ {f a}, f ≠ 0 → h.c.σ f = f → h.div f = diag a → h.down a = 0
  φ : h.K → h.K
  nonzero : ∀ {f}, f ≠ 0 → φ f ≠ 0
  mul : ∀ f t, φ (f*t) = φ f * φ t
  constants : ∀ {c}, c ≠ 0 → h.div c = diag 0 → φ c = c ^ p.toNat
  diagonal : ∀ {f a}, f ≠ 0 → h.div f = diag a →
    ∃ b, h.deg b = 0 ∧ h.div (φ f) = diag b ∧ h.down b = ar.FA (h.down a)
  split : d = 1 → ∀ u, h.c.σ (φ u) = φ (h.c.σ u)
  exchange : d = 2 → ∀ u, h.c.σ (φ u) = φ (h.c.σ (h.c.σ u))

namespace BaseAction
variable {h : Divisors g} {ar : Arithmetic d g} (r : BaseAction h ar)

private theorem prod {K : Type} [Field K] {a b : K} (ha : a ≠ 0) (hb : b ≠ 0) :
    a*b ≠ 0 := fun e => hb ((Field.of_mul_eq_zero e).resolve_left ha)

theorem power {K : Type} [Field K] {c : K} (hc : c*c*c = 1) :
    c ^ p.toNat = c*c := by
  have periodic : ∀ n : Nat, c ^ (3*n) = 1 := by
    intro n
    induction n with
    | zero => rw [Nat.mul_zero,Semiring.pow_zero]
    | succ n ih =>
      rw [Nat.mul_succ,Semiring.pow_add,ih,Semiring.one_mul,
        show 3 = 2+1 from rfl,Semiring.pow_succ,Semiring.pow_two,hc]
  rw [show p.toNat = 3*546203167+2 by decide,Semiring.pow_add,periodic,
    Semiring.one_mul,Semiring.pow_two]

theorem ratio {u : h.K} {a : h.L} (hu : u ≠ 0) (div : h.div u = diag a) :
    ∃ c : h.K, c ≠ 0 ∧ h.div c = diag 0 ∧ c*c*c = 1 ∧ h.c.σ u = c*u := by
  have hi : u⁻¹ ≠ 0 := fun e => hu (Field.inv_eq_zero_iff.mp e)
  let c := h.c.σ u * u⁻¹
  have nz : c ≠ 0 := prod (h.c.ne hu) hi
  have dc : h.div c = diag 0 := by
    have same : h.div (h.c.σ u) = h.div u := by rw [h.equiv hu,div]; rfl
    unfold c
    rw [h.mul (h.c.ne hu) hi,same,← h.mul hu hi,
      Field.mul_inv_cancel hu,h.emptyOne]
  have eq : h.c.σ u = c*u := by
    unfold c
    rw [Semiring.mul_assoc,Field.inv_mul_cancel hu,Semiring.mul_one]
  refine ⟨c,nz,dc,?_,eq⟩
  have fixed := h.fixed nz dc
  have cyc := h.c.cycle u
  rw [eq,h.c.mul,fixed,eq,h.c.mul,fixed,h.c.mul,fixed,eq] at cyc
  have e := congrArg (fun x => x*u⁻¹) cyc
  change c*(c*(c*u))*u⁻¹ = u*u⁻¹ at e
  simp only [Semiring.mul_assoc,Field.mul_inv_cancel hu,Semiring.mul_one] at e
  rw [Semiring.mul_assoc]
  exact e

theorem functionOfKernel {a : h.L} (deg : h.deg a = 0) (zero : g.i (h.down a) = 0) :
    ∃ u : h.K, u ≠ 0 ∧ h.div u = diag a := by
  have one : (1 : h.K) ≠ 0 := Ne.symm Field.zero_ne_one
  have eq : h.up (diag a) = h.up (h.div 1) := by rw [← h.pull _ deg,zero,h.trivial one]
  have de : degree h.deg (diag a) = 0 := by simp [degree,diag,deg]
  obtain ⟨u,hu,e⟩ := (h.equal _ _ de (h.principal one)).mp eq
  rw [h.emptyOne] at e
  exact ⟨u,hu,by simpa only [sum,diag,AddCommMonoid.zero_add] using e.symm⟩

include r in
/-- A pullback-trivial class has Frobenius sign −d. Fixed products
    descend to principal divisors on the base. -/
theorem sign {x : g.A} (zero : g.i x = 0) :
    (d = 1 → ar.FA x = -x) ∧ (d = 2 → ar.FA x = x) := by
  obtain ⟨a,da,rfl⟩ := r.represent x
  obtain ⟨u,hu,du⟩ := functionOfKernel da zero
  obtain ⟨c,hc,dc,cube,eq⟩ := ratio hu du
  obtain ⟨b,db,dv,fb⟩ := r.diagonal hu du
  have hv := r.nonzero hu
  have pc : r.φ c = c*c := (r.constants hc dc).trans (power cube)
  constructor
  · intro hd
    have fixed : h.c.σ (u * r.φ u) = u * r.φ u := by
      rw [h.c.mul,r.split hd,eq,r.mul,pc]
      calc
        _ = c*c*c * (u*r.φ u) := by grind
        _ = _ := by rw [cube,Semiring.one_mul]
    have dv' : h.div (u * r.φ u) = diag (a+b) := by
      rw [h.mul hu hv,du,dv]; rfl
    have base := r.principal (prod hu hv) fixed dv'
    rw [r.add a b da db,fb] at base
    grind
  · intro hd
    have twist : h.c.σ (r.φ u) = c*r.φ u := by
      rw [r.exchange hd,eq,h.c.mul,h.fixed hc dc,eq,r.mul,pc,r.mul,pc]
      calc
        _ = c*c*c * (c*r.φ u) := by grind
        _ = _ := by rw [cube,Semiring.one_mul]
    have fixed : h.c.σ (u*u * r.φ u) = u*u * r.φ u := by
      rw [h.c.mul,h.c.mul,eq,twist]
      calc
        _ = c*c*c * (u*u*r.φ u) := by grind
        _ = _ := by rw [cube,Semiring.one_mul]
    have dv' : h.div (u*u * r.φ u) = diag (a+a+b) := by
      rw [h.mul (prod hu hu) hv,h.mul hu hu,du,dv]; rfl
    have base := r.principal (prod (prod hu hu) hv) fixed dv'
    have daa : h.deg (a+a) = 0 := by rw [h.add,da]; rfl
    rw [r.add _ _ daa db,r.add _ _ da da,fb] at base
    have three := g.triple (h.down a)
    rw [zero,mapZero g.uAdd] at three
    grind

end BaseAction

namespace Arithmetic
variable (ar : Arithmetic d g)

/-- Applying F² − 1 to a kernel point eliminates its Prym component. -/
theorem squareKernel (hd : d ≠ 0) (a : g.A) (z : Plane)
    (e : g.theta (a,ar.ell z,-ar.ell z) = 0) :
    g.i (ar.FA (ar.FA a) - a) = 0 := by
  have twice : onPlane d (onPlane d z) = z := by
    have sq : ∀ b i j, b ≠ 0 → onPlane b (onPlane b (i,j)) = (i,j) := by decide
    exact sq d z.1 z.2 hd
  rw [g.thetaSplit] at e
  have eq := congrArg ar.F (congrArg ar.F e)
  simp only [ar.fAdd,ar.pullI,ar.onAntiDiagonal hd,mapZero ar.fAdd,twice] at eq
  rw [AddCommGroup.sub_eq_add_neg,g.iAdd,mapNeg g.iAdd]
  grind

def deltaV (d : Fin 3) (v : V3) := subV (onV d (onV d v)) v

theorem readDelta (v : V3) :
    ar.read (deltaV d v) = ar.FA (ar.FA (ar.read v)) - ar.read v := by
  rw [ar.ordinaryAction,ar.ordinaryAction]
  have plus : ∀ i j : Fin 3, i-j+j = i := by decide
  have e := ar.readAdd (deltaV d v) v
  simp only [deltaV,subV,subPlane,addV,sumPlane,plus] at e
  exact (AddCommGroup.sub_eq_iff.mpr e).symm

theorem signedDelta (v : V3)
    (one : d = 1 → onV d (deltaV d v) = addV (deltaV d v) (deltaV d v))
    (two : d = 2 → onV d (deltaV d v) = deltaV d v) (hd : d ≠ 0) :
    v.2.1 = 0 := by
  obtain ⟨⟨i,j⟩,⟨l,k⟩⟩ := v
  revert d i j l k
  decide +kernel

theorem projection {h : Divisors g} (r : BaseAction h ar) (hd : d ≠ 0)
    (v : V3) (z : Plane) (e : g.theta (ar.read v,ar.ell z,-ar.ell z) = 0) :
    ∃ w, ar.ord w = ar.read v := by
  have diff := ar.squareKernel hd _ z e
  rw [← ar.readDelta] at diff
  have sign := r.sign diff
  have zero : v.2.1 = 0 := by
    refine signedDelta v ?_ ?_ hd
    · intro one
      apply ar.readInj
      rw [← ar.ordinaryAction,sign.1 one,ar.readAdd]
      have three := ar.readThree (deltaV d v)
      unfold Three at three
      grind
    · intro two
      apply ar.readInj
      rw [← ar.ordinaryAction,sign.2 two]
  refine ⟨(v.1.1,v.1.2,v.2.2),congrArg ar.read ?_⟩
  exact Prod.ext rfl (Prod.ext zero.symm rfl)

end Arithmetic

#print axioms BaseAction.power
#print axioms BaseAction.ratio
#print axioms BaseAction.functionOfKernel
#print axioms BaseAction.sign
#print axioms Arithmetic.squareKernel
#print axioms Arithmetic.readDelta
#print axioms Arithmetic.signedDelta
#print axioms Arithmetic.projection

end ThetaWitness
