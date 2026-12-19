import LocalRep

/-! Local rings, units and the residue maps at classical points. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z y : Pic c} {f g : Pic c → K} {r s : Mer c}

def constantJ : K →+* Mer c where
  toFun k := (jConst c 0 k).rat c
  map_one' := rfl
  map_zero' := rfl
  map_add' _ _ := rfl
  map_mul' _ _ := rfl

instance merAlgebra : Algebra K (Mer c) := (constantJ c).toAlgebra

theorem rep_const (z : Pic c) (k : K) : JRep c z (constantJ c k) (fun _ => k) :=
  (jConst c z k).rep c

theorem JGood.near (h : JGood c z r) : ∀ᶠ x in 𝓝 z, JGood c x r := by
  obtain ⟨_,a⟩ := h
  exact (a.near c).mono fun _ u => u.good c

theorem good_open (r : Mer c) : IsOpen {z | JGood c z r} :=
  isOpen_iff_mem_nhds.mpr fun _ h => JGood.near c h

theorem gen_good (r : Mer c) : ∀ᶠ x in generalJ c, JGood c x r := by
  obtain ⟨f,z,h,rfl⟩ := rep_rat c r
  exact (((h.rep c).good c).near c).filter_mono (gen_le c z)

theorem JGood.add (h : JGood c z r) (k : JGood c z s) : JGood c z (r+s) := by
  obtain ⟨_,a⟩ := h
  obtain ⟨_,b⟩ := k
  exact (a.add c b).good c

theorem JGood.neg (h : JGood c z r) : JGood c z (-r) := by
  obtain ⟨_,a⟩ := h
  exact (a.neg c).good c

theorem JGood.mul (h : JGood c z r) (k : JGood c z s) : JGood c z (r*s) := by
  obtain ⟨_,a⟩ := h
  obtain ⟨_,b⟩ := k
  exact (a.mul c b).good c

theorem JGood.pow (h : JGood c z r) (n : ℕ) : JGood c z (r^n) := by
  obtain ⟨_,a⟩ := h
  exact (a.pow c n).good c

theorem JUnit.near (h : JUnit c z r) : ∀ᶠ x in 𝓝 z, JUnit c x r :=
  ((h.2.1.near c).and (h.2.2.near c)).mono fun _ a => ⟨h.1,a⟩

theorem JUnit.mul (h : JUnit c z r) (k : JUnit c z s) : JUnit c z (r*s) :=
  ⟨mul_ne_zero h.1 k.1,h.2.1.mul c k.2.1,by rw [mul_inv]; exact h.2.2.mul c k.2.2⟩

theorem JUnit.inv (h : JUnit c z r) : JUnit c z r⁻¹ :=
  ⟨inv_ne_zero h.1,h.2.2,by rw [inv_inv]; exact h.2.1⟩

theorem JUnit.div (h : JUnit c z r) (k : JUnit c z s) : JUnit c z (r/s) := by
  rw [div_eq_mul_inv]
  exact h.mul c (k.inv c)

def jRing (z : Pic c) : Subring (Mer c) where
  carrier := {r | JGood c z r}
  zero_mem' := (rep_zero c z).good c
  one_mem' := (rep_one c z).good c
  neg_mem' := JGood.neg c
  add_mem' := JGood.add c
  mul_mem' := JGood.mul c

open Classical in
def jval (z : Pic c) (r : Mer c) : K := if h : JGood c z r then h.choose z else 0

theorem JRep.value (h : JRep c z r f) : jval c z r = f z := by
  rw [jval,dite_eq_left (h.good c)]
  exact (h.good c).choose_spec.agree c h

theorem JGood.rep (h : JGood c z r) : JRep c z r (fun y => jval c y r) := by
  obtain ⟨_,a⟩ := h
  exact a.congr c ((a.near c).mono fun _ u => (u.value c).symm)

def residueJ (z : Pic c) : jRing c z →+* K where
  toFun r := jval c z r.val
  map_one' := (rep_one c z).value c
  map_zero' := (rep_zero c z).value c
  map_mul' a b := (((JGood.rep c a.property).mul c (JGood.rep c b.property)).value c)
  map_add' a b := (((JGood.rep c a.property).add c (JGood.rep c b.property)).value c)

theorem unit_stalk (x : jRing c z) : IsUnit x ↔ residueJ c z x ≠ 0 := by
  refine ⟨fun h => (h.map (residueJ c z)).ne_zero,fun n => ?_⟩
  have w := (JGood.rep c x.property).unit c n
  exact IsUnit.of_mul_eq_one (⟨x.val⁻¹,w.2.2⟩ : jRing c z)
    (Subtype.ext (mul_inv_cancel₀ w.1))

instance local_jRing (z : Pic c) : IsLocalRing (jRing c z) := by
  apply IsLocalRing.of_isUnit_or_isUnit_one_sub_self
  intro x
  rw [unit_stalk,unit_stalk,map_sub,map_one]
  by_cases h : residueJ c z x = 0
  · right
    rw [h,sub_zero]
    exact one_ne_zero
  exact Or.inl h

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.local_jRing
