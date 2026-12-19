import SurfaceField

/-! Regular representatives and evaluation of rational functions. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

structure JRep (z : Pic c) (r : Mer c) (f : Pic c → K) : Prop where
  regular : JLoc c z f
  eq : regular.rat c = r

def JGood (z : Pic c) (r : Mer c) : Prop := ∃ f, JRep c z r f

def JUnit (z : Pic c) (r : Mer c) : Prop := r ≠ 0 ∧ JGood c z r ∧ JGood c z r⁻¹

variable {z y : Pic c} {f g : Pic c → K} {r s : Mer c}

theorem JLoc.rep (h : JLoc c z f) : JRep c z (h.rat c) f := ⟨h,rfl⟩

theorem JRep.good (h : JRep c z r f) : JGood c z r := ⟨_,h⟩

theorem JRep.near (h : JRep c z r f) : ∀ᶠ x in 𝓝 z, JRep c x r f :=
  (h.regular.near c).mono fun _ a => ⟨a,h.eq⟩

theorem JRep.congr (h : JRep c z r f) (e : ∀ᶠ x in 𝓝 z, f x = g x) :
    JRep c z r g :=
  ⟨h.regular.change c e,((rat_eq c h.regular _).mpr (e.filter_mono (gen_le c z))).symm.trans h.eq⟩

theorem JRep.iff_eq (h : JRep c z r f) (k : JRep c y s g) :
    r = s ↔ ∀ᶠ x in generalJ c, f x = g x := by
  rw [← h.eq,← k.eq]
  exact rat_eq c _ _

theorem JRep.agree (h : JRep c z r f) (k : JRep c z r g) : f z = g z :=
  h.regular.agree c k.regular ((h.iff_eq c k).mp rfl)

theorem JRep.agree_near (h : JRep c z r f) (k : JRep c z r g) :
    ∀ᶠ x in 𝓝 z, f x = g x :=
  ((h.near c).and (k.near c)).mono fun _ u => u.1.agree c u.2

theorem JRep.ne (h : JRep c z r f) (n : f z ≠ 0) : r ≠ 0 :=
  h.eq ▸ h.regular.rat_ne c n

theorem JRep.add (h : JRep c z r f) (k : JRep c z s g) :
    JRep c z (r+s) (fun y => f y + g y) :=
  ⟨h.regular.add c k.regular,congrArg₂ (· + ·) h.eq k.eq⟩

theorem JRep.sub (h : JRep c z r f) (k : JRep c z s g) :
    JRep c z (r-s) (fun y => f y - g y) :=
  ⟨h.regular.sub c k.regular,congrArg₂ (· - ·) h.eq k.eq⟩

theorem JRep.neg (h : JRep c z r f) :
    JRep c z (-r) (fun y => -f y) := ⟨h.regular.neg c,congrArg Neg.neg h.eq⟩

theorem JRep.mul (h : JRep c z r f) (k : JRep c z s g) :
    JRep c z (r*s) (fun y => f y * g y) :=
  ⟨h.regular.mul c k.regular,congrArg₂ (· * ·) h.eq k.eq⟩

theorem JRep.inv (h : JRep c z r f) (n : f z ≠ 0) :
    JRep c z r⁻¹ (fun y => (f y)⁻¹) :=
  ⟨h.regular.inv c n, (inv_eq_of_mul_eq_one_right (rat_inverse c h.regular n)).symm.trans
    (congrArg Inv.inv h.eq)⟩

theorem JRep.div (h : JRep c z r f) (k : JRep c z s g) (n : g z ≠ 0) :
    JRep c z (r/s) (fun y => f y / g y) := by
  simpa only [div_eq_mul_inv] using h.mul c (k.inv c n)

theorem JRep.unit (h : JRep c z r f) (n : f z ≠ 0) : JUnit c z r :=
  ⟨h.ne c n,h.good c,(h.inv c n).good c⟩

theorem rep_one (z : Pic c) : JRep c z 1 (fun _ => 1) := (jConst c z 1).rep c

theorem rep_zero (z : Pic c) : JRep c z 0 (fun _ => 0) := (jConst c z 0).rep c

theorem JRep.unit_iff (h : JRep c z r f) : JUnit c z r ↔ f z ≠ 0 := by
  refine ⟨?_,h.unit c⟩
  rintro ⟨n,_,g,k⟩ e
  have t := h.mul c k
  rw [mul_inv_cancel₀ n] at t
  have := t.agree c (rep_one c z)
  exact zero_ne_one ((by rw [e,zero_mul] : 0 = f z * g z).trans this)

theorem JRep.pow (h : JRep c z r f) (n : ℕ) :
    JRep c z (r^n) (fun y => (f y)^n) := by
  induction n with
  | zero => simpa only [pow_zero] using rep_one c z
  | succ n ih => simpa only [pow_succ] using ih.mul c h

end ThetaSquare.Quintic
