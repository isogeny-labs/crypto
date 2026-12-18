import ModelField

/-! A trace certificate from three points in the minus eigenspace. -/
namespace ThetaWitness.OrdinaryModel
open Lean.Grind ThetaCover.Diagram

variable {X : Type} [IntModule X]

private theorem least {x : X} (n : Nat) (pos : 0 < n) (h : (n:Int) • x = 0) :
    ∃ d : Nat, 0 < d ∧ (d:Int) • x = 0 ∧
      ∀ m : Nat, 0 < m → (m:Int) • x = 0 → d ≤ m := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases e : ∃ m : Nat, m < n ∧ 0 < m ∧ (m:Int) • x = 0
    · obtain ⟨m,lt,pm,hm⟩ := e
      exact ih m lt pm hm
    exact ⟨n,pos,h,fun m pm hm => Nat.le_of_not_gt fun lt => e ⟨m,lt,pm,hm⟩⟩

theorem annihilator {x : X} (nx : x ≠ 0) {n : Nat} (pr : IsPrime n)
    (k : (n:Int) • x = 0) {m : Int} (e : m • x = 0) : (n:Int) ∣ m := by
  obtain ⟨d,pd,kd,minimal⟩ := least n (by have := pr.1; omega) k
  have divides (w : Int) (hw : w • x = 0) : (d:Int) ∣ w := by
    have lo := Int.emod_nonneg w (show (d:Int) ≠ 0 by omega)
    have hi := Int.emod_lt_of_pos w (show 0 < (d:Int) by omega)
    apply Int.dvd_iff_emod_eq_zero.mpr
    have eq : (w%d) • x = 0 := by
      rw [Int.emod_def,IntModule.sub_zsmul,Int.mul_comm (d:Int),
        IntModule.mul_zsmul,kd,IntModule.zsmul_zero,hw]
      grind
    by_cases z : w%d = 0
    · exact z
    have h := minimal (w%d).toNat (by omega) (by rw [Int.toNat_of_nonneg lo]; exact eq)
    omega
  obtain ⟨b,eb⟩ := Int.ofNat_dvd.mp (divides n k)
  rcases pr.2 d b eb.symm with u | u
  · rw [u,Int.natCast_one,IntModule.one_zsmul] at kd
    exact False.elim (nx kd)
  rw [u,Nat.mul_one] at eb
  rw [eb]
  exact divides m e

private theorem primeCheck (k n : Nat) (pn : 1 < n) (bound : n < (k+2)*(k+2))
    (test : ∀ i : Fin k, n % (i.val+2) ≠ 0) : IsPrime n := by
  refine ⟨pn,?_⟩
  have big {a : Nat} (d : a ∣ n) (h : 1 < a) : k+2 ≤ a := by
    by_cases e : a < k+2
    · have ne := test ⟨a-2,by omega⟩
      change n % (a-2+2) ≠ 0 at ne
      rw [show a-2+2=a by omega] at ne
      exact False.elim (ne (Nat.dvd_iff_mod_eq_zero.mp d))
    omega
  intro a b hab
  have ha : a ≠ 0 := by intro e; rw [e,Nat.zero_mul] at hab; omega
  have hb : b ≠ 0 := by intro e; rw [e,Nat.mul_zero] at hab; omega
  by_cases e : 1 < a ∧ 1 < b
  · have l := big (show a ∣ n from ⟨b,hab.symm⟩) e.1
    have r := big (show b ∣ n from ⟨a,by rw [Nat.mul_comm,hab]⟩) e.2
    have := Nat.mul_le_mul l r
    omega
  omega

theorem primes : IsPrime 7 ∧ IsPrime 23539 ∧ IsPrime 51673 :=
  ⟨primeCheck 1 _ (by decide) (by decide) (by decide +kernel),
   primeCheck 228 _ (by decide) (by decide) (by decide +kernel),
   primeCheck 228 _ (by decide) (by decide) (by decide +kernel)⟩

private theorem coprime {a b n : Int} (x y : Int) (h : a*x+b*y=1)
    (u : a ∣ n) (v : b ∣ n) : a*b ∣ n := by
  obtain ⟨c,hc⟩ := u
  obtain ⟨d,hd⟩ := v
  exact ⟨x*d+y*c,by grind⟩

theorem pin {T : Int} (low : -2*p ≤ T) (high : T ≤ 2*p)
    (a : 7 ∣ p*p+1+T) (b : 23539 ∣ p*p+1+T) (c : 51673 ∣ p*p+1+T) :
    T = 3-2*p := by
  have z := coprime 25614 (-81677) (by decide)
    (coprime (-10088) 3 (by decide) a b) c
  clear a b c
  obtain ⟨j,hj⟩ := z
  unfold p at *
  omega

structure Source (F : X → X) where
  V : X → X
  P : X → X
  fAdd : ∀ x y, F (x+y) = F x + F y
  vAdd : ∀ x y, V (x+y) = V x + V y
  pAdd : ∀ x y, P (x+y) = P x + P y
  onto : ∀ x, ∃ y, F y = x
  fv : ∀ x, F (V x) = p • x
  vf : ∀ x, V (F x) = p • x
  exchange : ∀ x, P (F x) = F x - F (P x)
  sevenths : ∀ x : X, ∃ y, (7:Int) • y = x
  T : Int
  low : -2*p ≤ T
  high : T ≤ 2*p
  trace : ∀ x, P (F (F x)) + P (V (V x)) = T • P x

namespace Source
variable {F : X → X} (s : Source F)

def Test (l : Nat) := ∃ x : X, x ≠ 0 ∧ (l:Int) • x = 0 ∧ s.P x = x ∧ F (F x) = -x

theorem divides {l : Nat} (pr : IsPrime l) (t : s.Test l) :
    (l:Int) ∣ p*p+1+s.T := by
  obtain ⟨x,nx,k,hx,fx⟩ := t
  have a : s.V (s.V (F (F x))) = (p*p) • x := by
    rw [s.vf,mapCoeff s.vAdd,s.vf,IntModule.mul_zsmul]
  rw [fx,mapNeg s.vAdd,mapNeg s.vAdd] at a
  have b := congrArg s.P a
  rw [mapNeg s.pAdd,mapCoeff s.pAdd,hx] at b
  have e := s.trace x
  rw [fx,mapNeg s.pAdd,hx] at e
  apply annihilator nx pr k
  rw [IntModule.add_zsmul,IntModule.add_zsmul,IntModule.one_zsmul,← b,← e]
  grind

theorem exactTrace (u : s.Test 7) (v : s.Test 23539) (w : s.Test 51673) :
    s.T = 3-2*p :=
  pin s.low s.high (s.divides primes.1 u) (s.divides primes.2.1 v) (s.divides primes.2.2 w)

def factor (eq : s.T = 3-2*p) : SevenFactor F :=
  ⟨s.V,s.P,s.fAdd,s.vAdd,s.pAdd,s.onto,s.fv,s.vf,s.exchange,by rw [← eq]; exact s.trace,s.sevenths⟩

end Source

theorem residue {x : X} (k : (7:Int) • x = 0) (m : Int) : m • x = (m%7) • x := by
  rw [Int.emod_def,IntModule.sub_zsmul,Int.mul_comm 7,
      IntModule.mul_zsmul,k,IntModule.zsmul_zero]
  grind

private theorem inverseSeven (b : Int) (nz : ¬ 7 ∣ b) : ∃ d : Int, b*d%7 = 1 := by
  by_cases h : b%7 = 1
  · exact ⟨1,by omega⟩
  by_cases j : b%7 = 2
  · exact ⟨4,by omega⟩
  by_cases k : b%7 = 3
  · exact ⟨5,by omega⟩
  by_cases l : b%7 = 4
  · exact ⟨2,by omega⟩
  by_cases m : b%7 = 5
  · exact ⟨3,by omega⟩
  exact ⟨6,by omega⟩

structure Basis (F P : X → X) where
  x : X
  y : X
  nx : x ≠ 0
  kx : (7:Int) • x = 0
  ky : (7:Int) • y = 0
  px : P x = x
  py : P y = y
  fx : F (F x) = -x
  fy : F (F y) = -y
  sep : ∀ a : Int, y ≠ a • x

namespace Basis
variable {F P : X → X} (b : Basis F P)

theorem independent {u v : Int} (e : u • b.x = v • b.y) : 7 ∣ u ∧ 7 ∣ v := by
  by_cases h : 7 ∣ v
  · obtain ⟨a,ha⟩ := h
    rw [ha,Int.mul_comm,IntModule.mul_zsmul,b.ky,IntModule.zsmul_zero] at e
    exact ⟨annihilator b.nx primes.1 b.kx e,⟨a,ha⟩⟩
  obtain ⟨d,k⟩ := inverseSeven v h
  apply False.elim
  apply b.sep (d*u)
  rw [IntModule.mul_zsmul,e,← IntModule.mul_zsmul,Int.mul_comm d,residue b.ky,k,
      IntModule.one_zsmul]

def point (i : Fin 49) : X :=
  (↑(i.val%7) : Int) • b.x + (↑(i.val/7) : Int) • b.y

theorem injective : Function.Injective b.point := by
  intro i j e
  let u (n : Fin 49) := (↑(n.val%7):Int)
  let v (n : Fin 49) := (↑(n.val/7):Int)
  have eq : (u i - u j) • b.x = (v j - v i) • b.y := by
    rw [IntModule.sub_zsmul,IntModule.sub_zsmul]
    change u i • b.x + v i • b.y = u j • b.x + v j • b.y at e
    grind
  have h := b.independent eq
  simp only [u,v] at h
  apply Fin.ext
  omega

theorem killed (i : Fin 49) : (7:Int) • b.point i = 0 := by
  have aux (x : X) (k : (7:Int) • x = 0) (a : Int) : (7:Int) • (a • x) = 0 := by
    rw [← IntModule.mul_zsmul,Int.mul_comm,IntModule.mul_zsmul,k,IntModule.zsmul_zero]
  rw [point,IntModule.zsmul_add,aux _ b.kx,aux _ b.ky,AddCommMonoid.add_zero]

theorem inAxis (add : ∀ x y, P (x+y) = P x + P y) (i : Fin 49) :
    P (b.point i) = b.point i := by
  simp only [point,add,mapCoeff add,b.px,b.py]

theorem minus (add : ∀ x y, F (x+y) = F x + F y) (i : Fin 49) :
    F (F (b.point i)) = -b.point i := by
  simp only [point,add,mapCoeff add,b.fx,b.fy,IntModule.zsmul_neg]
  grind

end Basis

def Bound (P : X → X) :=
  ∃ f : {x : X // P x = x ∧ (7:Int) • x = 0} → Fin 49, Function.Injective f

theorem rational {F : X → X} (r : SevenFactor F) (b : Basis F r.P)
    (idem : ∀ x, r.P (r.P x) = r.P x) (bound : Bound r.P) : r.RationalSeven := by
  obtain ⟨f,hf⟩ := bound
  let mark (i : Fin 49) : {x : X // r.P x = x ∧ (7:Int) • x = 0} :=
    ⟨b.point i,b.inAxis r.pAdd i,b.killed i⟩
  have inj : Function.Injective (fun i => f (mark i)) := fun _ _ e =>
    b.injective (congrArg Subtype.val (hf e))
  apply r.torsionTest.mpr
  intro x hx
  let z : {x : X // r.P x = x ∧ (7:Int) • x = 0} := ⟨r.P x,idem x,by
    rw [← mapCoeff r.pAdd,hx,mapZero r.pAdd]⟩
  obtain ⟨i,hi⟩ := fills _ inj (f z)
  have eq : b.point i = r.P x := congrArg Subtype.val (hf hi)
  rw [r.project,← eq,b.minus r.fAdd]

#print axioms primes
#print axioms annihilator
#print axioms pin
#print axioms Source.divides
#print axioms Source.exactTrace
#print axioms Basis.independent
#print axioms Basis.injective
#print axioms rational
end ThetaWitness.OrdinaryModel
