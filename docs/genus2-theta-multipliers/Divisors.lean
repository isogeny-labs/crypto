import Diagram

/-! Cubic descent on the geometric function field. All degree-zero divisor
    classes are taken over the algebraic closure of the constant field. -/
namespace ThetaCover
open Lean.Grind

structure Cubic (K : Type) [Field K] where
  σ : K → K
  add : ∀ x y, σ (x+y) = σ x + σ y
  mul : ∀ x y, σ (x*y) = σ x * σ y
  one : σ 1 = 1
  cycle : ∀ x, σ (σ (σ x)) = x
  moves : ∃ a, σ a ≠ a

namespace Cubic
variable {K : Type} [Field K] (c : Cubic K)

def norm (f : K) := f * c.σ f * c.σ (c.σ f)
def trace (f x : K) := x + f * c.σ x + f * c.σ f * c.σ (c.σ x)

theorem ne {f : K} (h : f ≠ 0) : c.σ f ≠ 0 := by
  have hz : c.σ 0 = 0 := by
    have e := c.add 0 0
    grind
  intro bad
  apply h
  calc
    f = c.σ (c.σ (c.σ f)) := (c.cycle f).symm
    _ = 0 := by rw [bad,hz,hz]

private theorem separate (x y z b d : K) (xy : y ≠ x) (xz : z ≠ x)
    (h0 : 1 + b * 1 + d * 1 = 0)
    (h1 : x + b*y + d*z = 0) (h2 : x*x + b*(y*y) + d*(z*z) = 0) : False := by
  have zero : (y-x)*(z-x) = 0 := by
    calc
      _ = (x*x + b*(y*y) + d*(z*z)) - (y+z)*(x+b*y+d*z) +
        y*z*(1+b*1+d*1) := by grind
      _ = 0 := by rw [h2,h1,h0]; grind
  rcases Field.of_mul_eq_zero zero with e | e <;> grind

/-- The weighted trace cannot vanish on all of 1,a,a² for a moved by σ. -/
theorem nonzeroTrace (f : K) : ∃ x, c.trace f x ≠ 0 := by
  obtain ⟨a,ha⟩ := c.moves
  have ha' : c.σ (c.σ a) ≠ a := by
    intro e
    have eq := congrArg c.σ e
    rw [c.cycle] at eq
    exact ha eq.symm
  by_cases h : c.trace f 1 = 0
  · by_cases k : c.trace f a = 0
    · refine ⟨a*a,fun e => ?_⟩
      simp only [trace,c.one] at h
      simp only [trace,c.mul] at e
      exact separate a _ _ f (f*c.σ f) ha ha' h k e
    · exact ⟨a,k⟩
  · exact ⟨1,h⟩

/-- The norm-one equation, with the convention u = f σ(u). -/
theorem solve (f : K) (h : c.norm f = 1) : ∃ u : K, u ≠ 0 ∧ u = f * c.σ u := by
  obtain ⟨x,hx⟩ := c.nonzeroTrace f
  refine ⟨c.trace f x,hx,?_⟩
  calc
    c.trace f x = c.norm f * x + f * c.σ x + f * c.σ f * c.σ (c.σ x) := by
      rw [h,Semiring.one_mul,trace]
    _ = f * c.σ (c.trace f x) := by
      simp only [trace,norm,c.add,c.mul,c.cycle]
      grind

end Cubic

/-- Choosing one point in each geometric fiber of the étale cover
    identifies the divisor group with three copies of the base group L. -/
abbrev Sheets (L : Type) := L × L × L

namespace Sheets
variable {L : Type}
def diag (a : L) : Sheets L := (a,a,a)
def rotate (x : Sheets L) : Sheets L := (x.2.1,x.2.2,x.1)
def sum [IntModule L] (x y : Sheets L) : Sheets L :=
  (x.1+y.1,x.2.1+y.2.1,x.2.2+y.2.2)
def degree (deg : L → Int) (x : Sheets L) := deg x.1 + deg x.2.1 + deg x.2.2

theorem diagonal {x : Sheets L} (h : rotate x = x) : x = diag x.1 := by
  obtain ⟨a,b,c⟩ := x
  simp only [rotate,Prod.mk.injEq] at h
  exact Prod.ext rfl (Prod.ext h.1 h.2.2.symm)

theorem total [IntModule L] {d : L → Int} (hd : ∀ x y, d (x+y) = d x + d y)
    (x y : Sheets L) : degree d (sum x y) = degree d x + degree d y := by
  simp only [degree,sum,hd]
  omega

end Sheets
open Sheets


/-- On a projective curve nonzero constants are exactly the functions
    with empty divisor. Include zero without evaluating its divisor. -/
def Constant {K L : Type} [Field K] [IntModule L] (div : K → Sheets L) (u : K) :=
  u = 0 ∨ div u = diag 0

/-- Every nonconstant polynomial over the constants is onto the constants.
    The leading coefficient is separate and the tail is in descending order. -/
def Closed {K L : Type} [Field K] [IntModule L] (div : K → Sheets L) : Prop :=
  ∀ (a : K) (tail : List K) (b : K), a ≠ 0 → Constant div a →
    tail ≠ [] → (∀ x ∈ tail, Constant div x) → Constant div b →
    ∃ u, Constant div u ∧ tail.foldl (fun t v => t*u+v) a = b

/-- Divisor presentation of the two geometric Picard groups. The two class
    maps are only constrained on degree zero. The last two laws are pullback
    of principal divisors and compatibility of pullback with divisor classes. -/
structure Divisors (g : Diagram) where
  K : Type
  L : Type
  [fieldK : Field K]
  [groupL : IntModule L]
  c : Cubic K
  deg : L → Int
  add : ∀ a b, deg (a+b) = deg a + deg b
  div : K → Sheets L
  mul : ∀ {f u}, f ≠ 0 → u ≠ 0 → div (f*u) = sum (div f) (div u)
  principal : ∀ {f}, f ≠ 0 → degree deg (div f) = 0
  fixed : ∀ {f}, f ≠ 0 → div f = diag 0 → c.σ f = f
  tame : (1 : K)+1+1 ≠ 0
  closed : Closed div
  up : Sheets L → g.Z
  down : L → g.A
  represent : ∀ z, ∃ x, degree deg x = 0 ∧ up x = z
  deck : ∀ x, degree deg x = 0 → up (rotate x) = g.deck (up x)
  equal : ∀ x y, degree deg x = 0 → degree deg y = 0 →
    (up x = up y ↔ ∃ f : K, f ≠ 0 ∧ x = sum y (div f))
  trivial : ∀ {u}, u ≠ 0 → up (div u) = 0
  pullFunction : ∀ a, deg a = 0 → down a = 0 →
    ∃ v : K, v ≠ 0 ∧ c.σ v = v ∧ div v = diag a
  pull : ∀ a, deg a = 0 → g.i (down a) = up (diag a)

attribute [instance] Divisors.fieldK Divisors.groupL

namespace Divisors
variable {g : Diagram} (h : Divisors g)

/-- The local rings prove this law in LocalRings.deckLaw. -/
def Equivariant : Prop := ∀ {f}, f ≠ 0 → h.div (h.c.σ f) = rotate (h.div f)

private theorem product {K : Type} [Field K] {a b : K} (ha : a ≠ 0) (hb : b ≠ 0) :
    a*b ≠ 0 := fun e => hb ((Field.of_mul_eq_zero e).resolve_left ha)


theorem emptyOne : h.div 1 = diag 0 := by
  have nonzero : (1 : h.K) ≠ 0 := Ne.symm Field.zero_ne_one
  have m := h.mul nonzero nonzero
  rw [Semiring.mul_one] at m
  have restrict : ∀ y : Sheets h.L, y = sum y y → y = diag 0 := by
    intro ⟨a,b,c⟩ e
    simp only [sum,diag,Prod.mk.injEq] at e ⊢
    grind
  exact restrict _ m

theorem root {f : h.K} (hf : f ≠ 0) (d : h.div f = diag 0) :
    ∃ u : h.K, u ≠ 0 ∧ h.div u = diag 0 ∧ u*u*u*f = 1 := by
  have z : Constant h.div 0 := .inl rfl
  obtain ⟨u,c,e⟩ := h.closed f [0,0,0] 1 hf (.inr d) (by simp)
    (by simp [z]) (.inr h.emptyOne)
  simp only [List.foldl_cons,List.foldl_nil] at e
  have ne : u ≠ 0 := by
    intro bad
    apply Field.zero_ne_one (α := h.K)
    rw [bad] at e
    grind
  exact ⟨u,ne,c.resolve_left ne,by grind⟩

theorem unity : ∃ w : h.K, w ≠ 0 ∧ w ≠ 1 ∧ h.div w = diag 0 ∧ w*w*w = 1 := by
  have one : Constant h.div 1 := .inr h.emptyOne
  obtain ⟨w,c,e⟩ := h.closed 1 [1,1] 0 (Ne.symm Field.zero_ne_one) one (by simp)
    (by simp [one]) (.inl rfl)
  simp only [List.foldl_cons,List.foldl_nil] at e
  have z : w ≠ 0 := by
    intro bad
    apply Field.zero_ne_one (α := h.K)
    rw [bad] at e
    grind
  have n : w ≠ 1 := by
    intro bad
    apply h.tame
    rw [bad] at e
    grind
  refine ⟨w,z,n,c.resolve_left z,?_⟩
  calc
    w*w*w = ((1*w+1)*w+1)*(w-1)+1 := by grind
    _ = 1 := by rw [e]; grind

private theorem telescope {L : Type} [IntModule L] (x y : Sheets L)
    (e : rotate x = sum x y) : sum (sum y (rotate y)) (rotate (rotate y)) = diag 0 := by
  simp only [rotate,sum,Prod.mk.injEq] at e
  simp only [sum,rotate,diag,Prod.mk.injEq]
  grind

theorem normEmpty (action : h.Equivariant) (x : Sheets h.L) {f : h.K} (hf : f ≠ 0)
    (e : rotate x = sum x (h.div f)) : h.div (h.c.norm f) = diag 0 := by
  rw [Cubic.norm,h.mul (product hf (h.c.ne hf)) (h.c.ne (h.c.ne hf)),
    h.mul hf (h.c.ne hf),action (h.c.ne hf),action hf]
  exact telescope x _ e

theorem normalize (action : h.Equivariant) (x : Sheets h.L) {f : h.K} (hf : f ≠ 0)
    (e : rotate x = sum x (h.div f)) :
    ∃ u : h.K, u ≠ 0 ∧ h.c.norm u = 1 ∧ h.div u = h.div f := by
  have hn : h.c.norm f ≠ 0 := product (product hf (h.c.ne hf)) (h.c.ne (h.c.ne hf))
  obtain ⟨a,ha,da,cube⟩ := h.root hn (h.normEmpty action x hf e)
  refine ⟨a*f,product ha hf,?_,?_⟩
  · have fix := h.fixed ha da
    rw [Cubic.norm,h.c.mul,fix,h.c.mul,fix]
    unfold Cubic.norm at cube
    grind
  · rw [h.mul ha hf,da]
    simp only [sum,diag,AddCommMonoid.zero_add]

private theorem corrected {L : Type} [IntModule L] (x y z : Sheets L)
    (e : rotate x = sum x y) (u : z = sum y (rotate z)) :
    rotate (sum x z) = sum x z := by
  simp only [rotate,sum,Prod.mk.injEq] at *
  grind

include h in
theorem descend (action : h.Equivariant) : g.Descent := by
  intro z hz
  obtain ⟨x,hx,rfl⟩ := h.represent z
  have hr : degree h.deg (rotate x) = 0 := by
    simp only [degree,rotate] at hx ⊢
    omega
  obtain ⟨f,hf,e⟩ := (h.equal _ _ hr hx).mp ((h.deck x hx).trans hz)
  obtain ⟨a,ha,norm,da⟩ := h.normalize action x hf e
  obtain ⟨u,hu,eq⟩ := h.c.solve a norm
  have du : h.div u = sum (h.div f) (rotate (h.div u)) := by
    have b := congrArg h.div eq
    rw [h.mul ha (h.c.ne hu),da,action hu] at b
    exact b
  have fix := diagonal (corrected x _ _ e du)
  have deg : degree h.deg (sum x (h.div u)) = 0 := by
    rw [total h.add,hx,h.principal hu]; rfl
  have base : h.deg (sum x (h.div u)).1 = 0 := by
    rw [fix] at deg
    simp only [degree,diag] at deg
    omega
  refine ⟨h.down (sum x (h.div u)).1,?_⟩
  rw [h.pull _ base,← fix]
  exact (h.equal _ _ deg hx).mpr ⟨u,hu,rfl⟩

/-- Two functions with the same divisor have constant ratio. If one
    is fixed by the deck transformation, so is the other. -/
theorem fixedOfSame {u v : h.K} (hu : u ≠ 0) (hv : v ≠ 0)
    (e : h.div u = h.div v) (fix : h.c.σ v = v) : h.c.σ u = u := by
  have hi : v⁻¹ ≠ 0 := fun bad => hv (Field.inv_eq_zero_iff.mp bad)
  have empty : h.div (u*v⁻¹) = diag 0 := by
    rw [h.mul hu hi,e,← h.mul hv hi,Field.mul_inv_cancel hv,h.emptyOne]
  have ratio := h.fixed (product hu hi) empty
  have recover : u*v⁻¹*v = u := by rw [Semiring.mul_assoc,Field.inv_mul_cancel hv,Semiring.mul_one]
  calc
    h.c.σ u = h.c.σ (u*v⁻¹*v) := congrArg h.c.σ recover.symm
    _ = u := by rw [h.c.mul,ratio,fix,recover]

include h in
/-- Apply the same norm-one equation to a nontrivial constant cube root
    of unity. The eigenfunction has invariant divisor but cannot be fixed. -/
theorem kernelPoint (action : h.Equivariant) : ∃ a : g.A, a ≠ 0 ∧ g.i a = 0 := by
  obtain ⟨w,hw,nontriv,dw,cube⟩ := h.unity
  have fw := h.fixed hw dw
  have n : h.c.norm w = 1 := by rw [Cubic.norm,fw,fw,cube]
  obtain ⟨u,hu,eu⟩ := h.c.solve w n
  have invariant : rotate (h.div u) = h.div u := by
    have e := congrArg h.div eu
    rw [h.mul hw (h.c.ne hu),dw,action hu] at e
    simpa only [sum,diag,AddCommMonoid.zero_add,rotate] using e.symm
  have d := diagonal invariant
  have deg : h.deg (h.div u).1 = 0 := by
    have a := h.principal hu
    rw [d] at a
    simp only [degree,diag] at a
    omega
  refine ⟨h.down (h.div u).1,?_,by rw [h.pull _ deg,← d,h.trivial hu]⟩
  intro zero
  obtain ⟨v,hv,fv,dv⟩ := h.pullFunction _ deg zero
  have fu := h.fixedOfSame hu hv (d.trans dv.symm) fv
  rw [fu] at eu
  have eq := congrArg (fun x : h.K => x*u⁻¹) eu
  change u*u⁻¹ = w*u*u⁻¹ at eq
  rw [Semiring.mul_assoc w,Field.mul_inv_cancel hu,Semiring.mul_one] at eq
  exact nontriv eq.symm

include h in
theorem threePoints (action : h.Equivariant) : ∃ f : Fin 3 → g.A, Function.Injective f ∧ ∀ i, g.i (f i) = 0 := by
  obtain ⟨a,ha,k⟩ := h.kernelPoint action
  have e := g.triple a
  rw [k,Diagram.mapZero g.uAdd] at e
  have h2 : a+a ≠ 0 := by
    intro b
    rw [b,AddCommMonoid.zero_add] at e
    exact ha e.symm
  have h1 : a+a ≠ a := by
    intro b
    have cancel : a+a+-a = a+-a := congrArg (fun z => z + -a) b
    rw [AddCommMonoid.add_assoc,AddCommGroup.add_neg_cancel,AddCommMonoid.add_zero] at cancel
    exact ha cancel
  let f := fun i : Fin 3 => if i = 0 then (0 : g.A) else if i = 1 then a else a+a
  have cases3 : ∀ i : Fin 3, i = 0 ∨ i = 1 ∨ i = 2 := by decide
  refine ⟨f,?_,?_⟩
  · intro i j eq
    rcases cases3 i with rfl | rfl | rfl <;> rcases cases3 j with rfl | rfl | rfl <;>
      simp [f] at eq ⊢ <;> grind
  · intro i
    rcases cases3 i with rfl | rfl | rfl <;>
      simp [f,Diagram.mapZero g.iAdd,g.iAdd,k,AddCommMonoid.zero_add]

include h in
/-- Nine disjoint translates of the same three ordinary points.
    This argument does not use the dual kernel. -/
theorem twentySeven (action : h.Equivariant) (t : g.Torsion) :
    ∃ f : Fin 27 → g.Kernel, Function.Injective f := by
  obtain ⟨v,inj,kill⟩ := h.threePoints action
  have existsA : ∀ n, ∃ a, g.theta (a,t.ell n,-t.ell n) = 0 :=
    fun n => g.antiPreimage (h.descend action) _ (t.ellThree n)
  let a n := Classical.choose (existsA n)
  have zero : ∀ n, g.theta (a n,t.ell n,-t.ell n) = 0 :=
    fun n => Classical.choose_spec (existsA n)
  have kernel (i : Fin 3) (j : Fin 9) :
      g.theta (v i+a j,t.ell j,-t.ell j) = 0 := by
    rw [g.thetaSplit,g.iAdd,kill,AddCommMonoid.zero_add,← g.thetaSplit]
    exact zero j
  let row (n : Fin 27) : Fin 3 := ⟨n.val / 9,by omega⟩
  let col (n : Fin 27) : Fin 9 := ⟨n.val % 9,by omega⟩
  refine ⟨fun n => ⟨_,kernel (row n) (col n)⟩,?_⟩
  intro x y e
  have j : col x = col y := t.ellInj (congrArg (fun z : g.Kernel => z.val.2.1) e)
  have vEq : v (row x) + a (col x) = v (row y) + a (col y) :=
    congrArg (fun z : g.Kernel => z.val.1) e
  rw [j] at vEq
  have i : row x = row y := inj (by grind)
  have u := congrArg Fin.val i
  have w := congrArg Fin.val j
  simp only [row,col] at u w
  omega

include h in
theorem coversLabels (action : h.Equivariant) (t : g.Torsion) (code : g.Kernel → Fin 27)
    (inj : Function.Injective code) (a : Fin 27) : ∃ x, code x = a := by
  obtain ⟨f,hf⟩ := h.twentySeven action t
  obtain ⟨n,e⟩ := Diagram.fills (fun i => code (f i)) (fun _ _ eq => hf (inj eq)) a
  exact ⟨f n,e⟩

#print axioms Cubic.ne
#print axioms Cubic.nonzeroTrace
#print axioms Cubic.solve
#print axioms Sheets.diagonal
#print axioms Sheets.total
#print axioms emptyOne
#print axioms root
#print axioms unity
#print axioms normEmpty
#print axioms normalize
#print axioms descend
#print axioms fixedOfSame
#print axioms kernelPoint
#print axioms threePoints
#print axioms twentySeven
#print axioms coversLabels

end Divisors
end ThetaCover
