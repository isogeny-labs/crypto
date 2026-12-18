import Order
import Witness

/-! Integral trace coordinates in the ordinary quadratic algebra at the witness. -/
namespace ThetaConductor
open ThetaWitness

def D : Int := 401292123

/-- Check square roots of zero in a balanced tree of residues. -/
def tree (m a : Nat) : Nat → Bool
  | 0 => (a*a)%m != 0 || a%m == 0
  | k+1 => tree m a k && tree m (a+2^k) k

theorem leaf (m a k x : Nat) (h : tree m a k) (lo : a ≤ x) (hi : x < a+2^k)
    (sq : x*x%m=0) : x%m=0 := by
  induction k generalizing a with
  | zero =>
    have e : x = a := by simp at hi; omega
    subst x
    simpa [tree,sq] using h
  | succ k ih =>
    simp only [tree,Bool.and_eq_true] at h
    rw [Nat.pow_succ] at hi
    by_cases e : x < a+2^k
    · exact ih a h.1 lo e
    · exact ih (a+2^k) h.2 (by omega) (by omega)

def Reduced (m : Int) : Prop := ∀ x : Int, m ∣ x*x → m ∣ x

theorem check (m k : Nat) (pos : 0 < m) (lt : m ≤ 2^k) (h : tree m 0 k) :
    Reduced m := by
  intro x hx
  have hr := Int.emod_nonneg x (show (m:Int) ≠ 0 by omega)
  have hs := Int.emod_lt_of_pos x (show (0:Int) < m by omega)
  let y := (x%m).toNat
  have e : (y:Int) = x%m := by unfold y; omega
  have sq : y*y%m=0 := by
    have ht : ((↑(y*y%m):Int)) = 0 := by
      rw [Int.natCast_emod,Int.natCast_mul,e,← Int.mul_emod]
      exact Int.dvd_iff_emod_eq_zero.mp hx
    omega
  have hz := leaf m 0 k y h (by omega) (by omega) sq
  rw [Nat.mod_eq_of_lt (show y<m by omega)] at hz
  rw [Int.dvd_iff_emod_eq_zero]
  omega

theorem join {a b : Int} (u v : Int) (bez : a*u+b*v=1) (ha : Reduced a) (hb : Reduced b) :
    Reduced (a*b) := by
  intro x hx
  obtain ⟨c,hc⟩ := ha x (Int.dvd_trans (Int.dvd_mul_right a b) hx)
  obtain ⟨d,hd⟩ := hb x (Int.dvd_trans (Int.dvd_mul_left a b) hx)
  exact ⟨u*d+v*c,by grind⟩

theorem reduced : Reduced (7*D) := by
  have a := join 1 (-2) (a:=7) (b:=3) (by decide)
    (check 7 3 (by decide) (by decide) (by decide))
    (check 3 2 (by decide) (by decide) (by decide))
  have b := join (-4) 5 (a:=21) (b:=17) (by decide) a
    (check 17 5 (by decide) (by decide) (by decide))
  have c := join (-745) 142 (a:=357) (b:=1873) (by decide) b
    (check 1873 11 (by decide) (by decide) (by decide +kernel))
  exact join (-1909) 303850 (a:=668661) (b:=4201) (by decide) c
    (check 4201 13 (by decide) (by decide) (by decide +kernel))

/-- t is the trace and v is minus the trace against the difference
    of Frobenius and its conjugate. -/
def Integral (t v : Int) := ∃ n : Int, v*v = 49*D*(4*n-t*t)
def lattice (f t v : Int) := ∃ a b : Int, t = 2*a+3*(f*b) ∧ v = 7*D*(f*b)

theorem normEq {t v n : Int} (h : v*v = 49*D*(4*n-t*t)) :
    ∃ b, v = 7*D*b ∧ t*t+D*(b*b)=4*n := by
  obtain ⟨b,hb⟩ := reduced v ⟨7*(4*n-t*t),by rw [h]; grind⟩
  refine ⟨b,hb,?_⟩
  apply Int.eq_of_mul_eq_mul_left (show 49*D ≠ 0 by decide)
  rw [hb] at h
  grind

theorem parity (t b n : Int) (h : t*t+D*(b*b)=4*n) : t%2=b%2 := by
  have sq (x : Int) : x*x%4 = x%2 := by
    rw [Int.mul_emod]
    rcases (show x%4=0 ∨ x%4=1 ∨ x%4=2 ∨ x%4=3 by omega) with e|e|e|e <;>
      rw [e] <;> omega
  have q := congrArg (fun x : Int => x%4) h
  change (t*t+D*(b*b))%4=(4*n)%4 at q
  rw [Int.add_emod,Int.mul_emod D,sq,sq,show D%4=3 by decide,Int.mul_emod_right] at q
  omega

theorem integralIff (t v : Int) : Integral t v ↔ lattice 1 t v := by
  constructor
  · rintro ⟨n,h⟩
    obtain ⟨b,hb,eq⟩ := normEq h
    have := parity t b n eq
    exact ⟨(t-3*b)/2,b,by omega,by rw [Int.one_mul,hb]⟩
  · rintro ⟨a,b,rfl,rfl⟩
    exact ⟨a*a+3*a*b+100323033*b*b,by unfold D; grind⟩

theorem noCubeRoot (v : Int) : v*v ≠ 49*D*(4*1-(-1)*(-1)) := by
  intro h
  obtain ⟨b,_,e⟩ := normEq (t:=-1) (n:=1) h
  unfold D at e
  omega

/-- A candidate order in trace coordinates. Only the additive lattice,
    integrality and the two required elements are needed for necessity. -/
structure Between (L : Int → Int → Prop) : Prop where
  one : L 2 0
  frob : L (3-2*p) (49*D)
  integral : ∀ {t v}, L t v → Integral t v
  add : ∀ {t v u w}, L t v → L u w → L (t+u) (v+w)
  scale : ∀ {t v}, L t v → ∀ m : Int, L (m*t) (m*v)

variable {L : Int → Int → Prop}

theorem Between.generate (h : Between L) (f : Int) (e : L (3*f) (7*D*f)) :
    ∀ {t v}, lattice f t v → L t v := by
  rintro _ _ ⟨a,b,rfl,rfl⟩
  have lin : 2*a+3*(f*b) = a*2+b*(3*f) := by grind
  rw [lin,show 7*D*(f*b) = a*0+b*(7*D*f) by grind]
  exact h.add (h.scale h.one a) (h.scale e b)

theorem Between.seven (h : Between L) : L (3*7) (7*D*7) := by
  have eq := h.add h.frob (h.scale h.one (p+9))
  rw [show 3*7 = (3-2*p)+(p+9)*2 by decide,
    show 7*D*7=49*D+(p+9)*0 by decide]
  exact eq

theorem inverseSeven (b : Int) (nz : b%7 ≠ 0) : ∃ u v : Int, u*b+v*7=1 := by
  rcases (show b%7=1 ∨ b%7=2 ∨ b%7=3 ∨ b%7=4 ∨ b%7=5 ∨ b%7=6 by omega)
    with h|h|h|h|h|h
  · exact ⟨1,(1-b)/7,by omega⟩
  · exact ⟨4,(1-4*b)/7,by omega⟩
  · exact ⟨5,(1-5*b)/7,by omega⟩
  · exact ⟨2,(1-2*b)/7,by omega⟩
  · exact ⟨3,(1-3*b)/7,by omega⟩
  · exact ⟨6,(1-6*b)/7,by omega⟩

theorem Between.full (h : Between L) {t v : Int} (e : L t v) (out : ¬ lattice 7 t v) :
    L (3*1) (7*D*1) := by
  obtain ⟨a,b,rfl,rfl⟩ := (integralIff _ _).mp (h.integral e)
  simp only [Int.one_mul] at e out
  have nz : b%7 ≠ 0 := by
    intro bad
    apply out
    exact ⟨a,b/7,by rw [show 7*(b/7)=b by omega],by rw [show 7*(b/7)=b by omega]⟩
  obtain ⟨u,w,bez⟩ := inverseSeven b nz
  have z := h.add (h.scale (h.add e (h.scale h.one (-a))) u) (h.scale h.seven w)
  rw [show 3*1 = u*(2*a+3*b+(-a)*2)+w*(3*7) by grind,
    show 7*D*1 = u*(7*D*b+(-a)*0)+w*(7*D*7) by grind]
  exact z

theorem classify (h : Between L) : L = lattice 7 ∨ L = lattice 1 := by
  by_cases contained : ∀ t v, L t v → lattice 7 t v
  · exact Or.inl (funext fun t => funext fun v => propext ⟨contained t v,h.generate 7 h.seven⟩)
  apply Or.inr
  have gen : L (3*1) (7*D*1) := by
    apply Classical.byContradiction
    intro bad
    apply contained
    intro t v e
    exact Classical.byContradiction fun out => bad (h.full e out)
  exact funext fun t => funext fun v =>
    propext ⟨fun e => (integralIff t v).mp (h.integral e),h.generate 1 gen⟩

theorem distinct : lattice 7 ≠ lattice 1 := by
  intro e
  have h : lattice 7 3 (7*D) := e.symm ▸ (show lattice 1 3 (7*D) from ⟨0,1,rfl,rfl⟩)
  obtain ⟨_,b,_,hb⟩ := h
  unfold D at hb
  omega

theorem excludeSeven {a b c d : Int} (e : ThetaOrder.Numerator p (R*7^2) a b c d) :
    False := by
  rw [← fieldData.2.2.2.2.1] at e
  exact ThetaOrder.minimalOrder (q:=p) e (Int.le_refl _) (by decide)

/-- Multiplication in the basis 1, fλ, with λ² = 3λ - 100323033.
    In trace coordinates the element is (t + v √(-D)/(7D))/2. -/
theorem product {f t v u w : Int} (l : lattice f t v) (r : lattice f u w) :
    ∃ x y, lattice f x y ∧ 98*D*x = 49*D*t*u-v*w ∧ 2*y = t*w+u*v := by
  obtain ⟨a,b,rfl,rfl⟩ := l
  obtain ⟨c,d,rfl,rfl⟩ := r
  let i := a*c-100323033*f*f*b*d
  let j := a*d+b*c+3*f*b*d
  exact ⟨2*i+3*(f*j),7*D*(f*j),⟨i,j,rfl,rfl⟩,
    by unfold i j D; grind,by unfold j; grind⟩

theorem realizes (f : Int) (hf : f = 1 ∨ f = 7) : Between (lattice f) := by
  constructor
  · exact ⟨1,0,by grind,by grind⟩
  · rcases hf with rfl|rfl
    · exact ⟨-p-9,7,by decide,by decide⟩
    · exact ⟨-p-9,1,by decide,by decide⟩
  · rintro _ _ ⟨a,b,rfl,rfl⟩
    exact (integralIff _ _).mpr ⟨a,f*b,by rw [Int.one_mul],by rw [Int.one_mul]⟩
  · rintro _ _ _ _ ⟨a,b,rfl,rfl⟩ ⟨c,d,rfl,rfl⟩
    exact ⟨a+c,b+d,by grind,by grind⟩
  · rintro _ _ ⟨a,b,rfl,rfl⟩ n
    exact ⟨n*a,n*b,by grind,by grind⟩

/-- Descend the denominator of a rational square root of an integer.
    For r = u mod d the same root has numerator n*d - (u/d)*u over r. -/
theorem integralRoot (d u n : Int) (pos : 0 < d) (sq : u*u = d*d*n) :
    d ∣ u := by
  by_cases hz : u%d = 0
  · exact Int.dvd_iff_emod_eq_zero.mpr hz
  have hr := Int.emod_nonneg u (Int.ne_of_gt pos)
  have small := Int.emod_lt_of_pos u pos
  let r := u%d
  let w := n*d-(u/d)*u
  have rp : 0 < r := by unfold r; omega
  have cross : w*d = r*u := by
    have e := Int.emod_add_mul_ediv u d
    unfold w r
    grind
  have next : w*w = r*r*n := by
    apply Int.eq_of_mul_eq_mul_left (Int.mul_ne_zero (Int.ne_of_gt pos) (Int.ne_of_gt pos))
    calc
      d*d*(w*w) = (w*d)*(w*d) := by grind
      _ = (r*r)*(u*u) := by rw [cross]; grind
      _ = _ := by rw [sq]; grind
  obtain ⟨b,eq⟩ := integralRoot r w n rp next
  refine ⟨b,?_⟩
  apply Int.eq_of_mul_eq_mul_left (Int.ne_of_gt rp)
  rw [← cross,eq]
  grind
termination_by d.toNat
decreasing_by omega

theorem squarefree {d : Int} (pos : 0 < d) (sq : d*d ∣ D) : d = 1 := by
  obtain ⟨k,e⟩ := sq
  obtain ⟨z,ez⟩ := reduced (7*d*k) ⟨7*k,by rw [e]; grind⟩
  have one : d*z = 1 := by
    apply Int.eq_of_mul_eq_mul_left (show 7*D ≠ 0 by decide)
    calc
      _ = d*(7*D*z) := by grind
      _ = 7*D*1 := by rw [← ez,e]; grind
  have hz : 0 < z := by
    by_cases le : z ≤ 0
    · have := Int.mul_nonpos_of_nonneg_of_nonpos (by omega : 0 ≤ d) le
      omega
    omega
  have := Int.mul_le_mul_of_nonneg_left (show 1 ≤ z by omega) (by omega : 0 ≤ d)
  omega

/-- A rational element (a+bλ)/d with integral trace and norm has no denominator. -/
theorem maximal {a b d t n : Int} (pos : 0 < d)
    (tr : d*t = 2*a+3*b)
    (norm : d*d*n = a*a+3*a*b+100323033*b*b) :
    d ∣ a ∧ d ∣ b := by
  have nz := Int.ne_of_gt pos
  have sq : (7*D*b)*(7*D*b) = d*d*(49*D*(4*n-t*t)) := by
    calc
      _ = 49*D*(4*(d*d*n)-(d*t)*(d*t)) := by rw [norm,tr]; unfold D; grind
      _ = _ := by grind
  obtain ⟨v,hv'⟩ := integralRoot _ _ _ pos sq
  have hv := hv'.symm
  have eq : Integral t v := by
    refine ⟨n,?_⟩
    apply Int.eq_of_mul_eq_mul_left (show d*d ≠ 0 from Int.mul_ne_zero nz nz)
    rw [← sq,hv',show d*d*(v*v) = d*v*(d*v) by grind]
  obtain ⟨i,j,it,iv⟩ := (integralIff _ _).mp eq
  rw [Int.one_mul] at it iv
  have bj : b = d*j := by
    apply Int.eq_of_mul_eq_mul_left (show 7*D ≠ 0 by decide)
    rw [← hv,iv]
    grind
  rw [it,bj] at tr
  exact ⟨⟨i,by grind⟩,⟨j,bj⟩⟩

#print axioms leaf
#print axioms check
#print axioms join
#print axioms reduced
#print axioms normEq
#print axioms parity
#print axioms integralIff
#print axioms noCubeRoot
#print axioms Between.generate
#print axioms Between.seven
#print axioms inverseSeven
#print axioms Between.full
#print axioms classify
#print axioms distinct
#print axioms excludeSeven
#print axioms product
#print axioms realizes
#print axioms integralRoot
#print axioms squarefree
#print axioms maximal

end ThetaConductor
