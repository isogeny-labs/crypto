import Representatives
import Tangents
import Mathlib.Topology.KrullDimension
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.NormNum
import Mathlib.Algebra.BigOperators.Group.Multiset.Basic

/-!
The Abel map takes values in the actual affine ideal class group.
Geometry collects the remaining surface inputs. Neither class coverage
nor the dimensions of the polynomial sections use that interface.
-/

namespace ThetaSquare
open Set Order TopologicalSpace

/-- A closed continuous map injective outside two points from a space of dimension at least n
into an irreducible space of dimension at most n is surjective. -/
theorem fills {X Y : Type} [TopologicalSpace X] [TopologicalSpace Y]
    [IrreducibleSpace Y] [T1Space X] (f : X → Y) (b c : X)
    (collisions : ∀ x y, f x = f y → x = y ∨ x = b ∨ x = c)
    (cont : Continuous f) (closed : IsClosedMap f) (n : ℕ)
    (source : (n : WithBot ℕ∞) ≤ topologicalKrullDim X)
    (target : topologicalKrullDim Y < ((n+1 : ℕ) : WithBot ℕ∞)) :
    Function.Surjective f := by
  let F : IrreducibleCloseds X → IrreducibleCloseds Y := fun s =>
    ⟨f '' (s : Set X), s.isIrreducible.image f cont.continuousOn, closed _ s.isClosed⟩
  have mono : StrictMono F := by
    intro s t h
    refine lt_of_le_not_ge (image_mono (show (s : Set X) ⊆ t from h.le)) ?_
    intro he
    have split := isPreirreducible_iff_isClosed_union_isClosed.mp
      t.isIrreducible.isPreirreducible
    have single : ∀ w : X, ¬ (t : Set X) ⊆ {w} := by
      intro w hw
      obtain ⟨z,hz⟩ := s.isIrreducible.nonempty
      apply h.not_ge
      intro x hx
      have ez : z = w := hw (h.le hz)
      have ex : x = w := hw hx
      rw [← ez] at ex
      exact ex.symm ▸ hz
    have sub : (t : Set X) ⊆ (s : Set X) ∪ ({b} ∪ {c}) := by
      intro x hx
      obtain ⟨z,hz,e⟩ := he (show f x ∈ F t from ⟨x,hx,rfl⟩)
      rcases collisions x z e.symm with rfl | hb | hc
      · exact Or.inl hz
      · exact Or.inr (Or.inl hb)
      · exact Or.inr (Or.inr hc)
    have small := (split _ _ s.isClosed (isClosed_singleton.union isClosed_singleton)
      sub).resolve_left h.not_ge
    exact single c ((split _ _ isClosed_singleton isClosed_singleton small).resolve_left (single b))
  intro y
  by_contra miss
  let U : IrreducibleCloseds Y :=
    ⟨univ, IrreducibleSpace.isIrreducible_univ Y, isClosed_univ⟩
  have proper : ∀ s, F s < U := by
    intro s
    refine lt_of_le_not_ge (Set.subset_univ _) ?_
    intro h
    obtain ⟨x,_,e⟩ := h (show y ∈ U from trivial)
    exact miss ⟨x,e⟩
  apply (not_lt_of_ge source)
  apply krullDim_lt_coe_iff.mpr
  intro p
  have h := krullDim_lt_coe_iff.mp target
    ((p.map F mono).snoc U (show (p.map F mono).last < U from by
      simpa using proper p.last))
  simpa using h


/-- Zariski data for a proper family with values in an irreducible surface.
No assertion on fibers or on the restriction map is included. -/
structure SurfaceFamily {X Y : Type} (f : X → Y) where
  sourceTopology : TopologicalSpace X
  pointsClosed : @T1Space X sourceTopology
  targetTopology : TopologicalSpace Y
  irreducible : @IrreducibleSpace Y targetTopology
  sourceDim : (2 : WithBot ℕ∞) ≤ @topologicalKrullDim X sourceTopology
  targetDim : @topologicalKrullDim Y targetTopology < (3 : WithBot ℕ∞)
  regular : @Continuous X Y sourceTopology targetTopology f
  proper : @IsClosedMap X Y sourceTopology targetTopology f

/-- Homogeneous coordinates of the canonical direction. -/
def direction {K : Type} [Field K] {f : Polynomial K}
    (p : Option {z : K × K // z.2 ^ 2 = f.eval z.1}) : K × K :=
  match p with
  | none => (0,1)
  | some z => (1,z.val.1)

variable {K : Type} [Field K] [CharZero K]
variable (c : Quintic.Model K)

-- B represents Pic(J). The point group is the affine ideal class group.
structure Geometry (B : Type) [AddCommGroup B] where
  D : B
  translate : Quintic.Pic c → B → B
  inversePull : B → B
  -- Class of the reduced codimension-one part of a closed support.
  reduced : Set (Quintic.Pic c) → B
  originClass : D = reduced (Set.range (Quintic.abel c))
  move : ∀ x S, translate x (reduced S) = reduced ((fun u => u + x) ⁻¹' S)
  reverse : ∀ S, inversePull (reduced S) = reduced ((fun u => -u) ⁻¹' S)
  picZero : AddSubgroup B
  algebraic : ∀ x, translate x D - D ∈ picZero
  res : B →+ (Quintic.Pic c)
  degree : B →+ ℤ
  flat : ∀ b, b ∈ picZero → degree b = 0
  family : SurfaceFamily (fun x : Quintic.Pic c => (⟨translate x D - D, algebraic x⟩ : picZero))
  -- Divisor of a nonzero restricted theta section, with its support.
  zeros : ∀ x, (∃ r, ¬ ∃ s, Quintic.abel c r + x = Quintic.abel c s) → ∃ E : Multiset (Quintic.Points c),
    (E.card : ℤ) = degree (translate x D) ∧
    res (translate x D) = (E.map (Quintic.abel c)).sum ∧
    (∀ r, r ∈ E ↔ ∃ s, Quintic.abel c r + x = Quintic.abel c s) ∧
    -- Geometric link from a repeated zero to a first-order principal part.
    (¬ E.Nodup → ∃ r s, Quintic.abel c r + x = Quintic.abel c s ∧
      Quintic.PrincipalPart c r s)

variable {B : Type} [AddCommGroup B] (g : Geometry c B)

theorem infinity : Quintic.abel c none = 0 := rfl

omit [CharZero K] in
theorem branch (x : K) (h : c.f.eval x = 0) :
    let p : Quintic.Points c := some ⟨(x,0), by simp [h]⟩
    Quintic.bar c p = p := by
  simp [Quintic.bar,Quintic.conjugate]

theorem Geometry.zero : g.translate 0 g.D = g.D := by
  rw [g.originClass, g.move]
  simp

theorem Geometry.compose (x z : Quintic.Pic c) :
    g.translate x (g.translate z g.D) = g.translate (x + z) g.D := by
  rw [g.originClass, g.move, g.move, g.move]
  congr 1
  ext u
  simp [add_assoc]

theorem Geometry.inversion (z : Quintic.Pic c) :
    g.inversePull (g.translate z g.D) = g.translate (-z) g.D := by
  rw [g.originClass, g.move, g.reverse, g.move]
  congr 1
  ext u
  change (∃ p, Quintic.abel c p = -u + z) ↔ ∃ p, Quintic.abel c p = u + -z
  constructor <;> rintro ⟨p,h⟩ <;> exact ⟨Quintic.bar c p, by rw [Quintic.neg_bar,h]; abel⟩

variable [IsAlgClosed K]

theorem nonzeroPoint : ∃ p, Quintic.abel c p ≠ 0 := by
  obtain ⟨y,hy⟩ := IsAlgClosed.exists_pow_nat_eq (c.f.eval 0) zero_lt_two
  exact ⟨some ⟨(0,y),hy⟩,Quintic.finite_ne c _⟩

theorem embedding : Function.Injective (Quintic.abel c) := by
  intro p q e
  obtain ⟨r,hr⟩ : ∃ r, Quintic.abel c p + Quintic.abel c r ≠ 0 := by
    by_cases h : Quintic.abel c p = 0
    · obtain ⟨r,hr⟩ := nonzeroPoint c
      exact ⟨r, by rwa [h,zero_add]⟩
    · exact ⟨none, by rwa [infinity c,add_zero]⟩
  have a := Quintic.uniquePair c p r q r hr (by rw [e])
  have b := Quintic.uniquePair c q r p r (by rwa [← e]) (by rw [e])
  grind

omit [CharZero K] in
theorem thirdPoint (p q : Quintic.Points c) : ∃ r, r ≠ p ∧ r ≠ q := by
  classical
  let coord : Quintic.Points c → K := fun r => ((r).map (fun z => z.val.1)).getD 0
  obtain ⟨t,ht⟩ := Infinite.exists_notMem_finset ({coord p,coord q} : Finset K)
  obtain ⟨y,hy⟩ := IsAlgClosed.exists_pow_nat_eq (c.f.eval t) zero_lt_two
  let r : Quintic.Points c := (some ⟨(t,y),hy⟩)
  have hr : coord r = t := by simp [coord, r]
  refine ⟨r, ?_, ?_⟩
  · intro h
    exact ht (by rw [← hr,h]; simp)
  · intro h
    exact ht (by rw [← hr,h]; simp)

/-- Affine class coverage is independent of all surface hypotheses. -/
theorem effective (x : Quintic.Pic c) :
    ∃ p q, Quintic.abel c p + Quintic.abel c q = x :=
  Quintic.covers c x

/- Every class has a reduced representative to which the affine
pole-space dimension formula applies, in all integer degrees. -/
theorem classRiemannRoch (x : Quintic.Pic c) :
    ∃ (p q : Quintic.Points c) (red : Quintic.Reduced c p q),
      (-(Quintic.abel c p + Quintic.abel c q)) = x ∧
      (-(Quintic.abel c (Quintic.bar c p) +
        Quintic.abel c (Quintic.bar c q))) = -x ∧
      ∀ d : ℤ, (Module.finrank K (Quintic.sections c p q red d) : ℤ) -
        Module.finrank K (Quintic.sections c (Quintic.bar c p) (Quintic.bar c q)
          (Quintic.reduced_bar c p q red) (2-d)) = d - 1 := by
  obtain ⟨p,q,red,h⟩ :
      ∃ p q : Quintic.Points c, Quintic.Reduced c p q ∧
        (Quintic.abel c p + Quintic.abel c q) = -x := by
    by_cases hx : x = 0
    · exact ⟨none,none,Or.inl rfl,by simp [Quintic.abel,hx]⟩
    obtain ⟨p,q,h⟩ := effective c (-x)
    refine ⟨p,q,Or.inr (Or.inr ?_),h⟩
    intro he
    rw [← he,Quintic.neg_bar,add_neg_cancel] at h
    exact neg_ne_zero.mpr hx h.symm
  refine ⟨p,q,red,by rw [h,neg_neg],?_,Quintic.riemannRoch c p q red⟩
  rw [Quintic.neg_bar,Quintic.neg_bar,← neg_add,neg_neg,h]

omit [IsAlgClosed K] in
theorem tangent (r s : Quintic.Points c) (ne : r ≠ s) (h : Quintic.PrincipalPart c r s) :
    direction r = direction s := by
  rw [← (Quintic.part_iff c r s ne).mp h]
  cases r <;> rfl

theorem properCut (x : Quintic.Pic c) (hx : x ≠ 0) :
    ∃ r, ¬ ∃ s, Quintic.abel c r + x = Quintic.abel c s := by
  obtain ⟨p,q,e⟩ := effective c (-x)
  obtain ⟨r,hp,hq⟩ := thirdPoint c p q
  refine ⟨r, ?_⟩
  rintro ⟨s,hs⟩
  apply (not_or_intro hp hq)
  apply Quintic.uniquePair c p q r (Quintic.bar c s) (by rw [e]; exact neg_ne_zero.mpr hx)
  rw [Quintic.neg_bar, ← hs, e]
  abel

/-- Infinity and a finite branch meet with different canonical directions.
This one translate determines the degree of every translate. -/
theorem selfDegree : g.degree g.D = 2 := by
  obtain ⟨t,ht⟩ := IsAlgClosed.exists_root c.f (by
    intro he
    have hn := c.quintic
    simp [Polynomial.natDegree, he] at hn)
  change c.f.eval t = 0 at ht
  let p : Quintic.Points c := (some ⟨(t,0), by simp [ht]⟩)
  let w : Quintic.Points c := none
  have hw : Quintic.abel c w = 0 := infinity c
  have hne : p ≠ w := by simp [p,w]
  have hp : Quintic.abel c p ≠ 0 := fun h => hne (embedding c (h.trans hw.symm))
  have order : Quintic.abel c p + Quintic.abel c p = 0 := by
    have h := Quintic.neg_bar c p
    rw [show Quintic.bar c p = p from branch c t ht] at h
    exact (congrArg (fun z => z + Quintic.abel c p) h).trans (neg_add_cancel _)
  have pairs : ∀ r s, Quintic.abel c r + Quintic.abel c p = Quintic.abel c s →
      (r = p ∧ s = w) ∨ (r = w ∧ s = p) := by
    intro r s h
    have h' : Quintic.abel c p = -Quintic.abel c p := eq_neg_of_add_eq_zero_left order
    have hr := Quintic.uniquePair c p w r (Quintic.bar c s) (by rwa [hw,add_zero])
      (by rw [Quintic.neg_bar, ← h, hw, add_zero]; calc
            _ = -Quintic.abel c p := by abel
            _ = _ := h'.symm)
    rcases hr with rfl | rfl
    · exact Or.inl ⟨rfl,embedding c (by rw [← h, order, hw])⟩
    · exact Or.inr ⟨rfl,embedding c (by rw [← h, hw, zero_add])⟩
  obtain ⟨E,hd,_,supp,simple⟩ := g.zeros _ (properCut c _ hp)
  have nd : E.Nodup := by
    by_contra bad
    obtain ⟨r,s,h,part⟩ := simple bad
    have ne : r ≠ s := by
      rintro rfl
      exact hp (add_left_cancel (h.trans (add_zero _).symm))
    have same := tangent c r s ne part
    rcases pairs r s h with ⟨rfl,rfl⟩|⟨rfl,rfl⟩ <;>
      simp [direction,p,w] at same
  have eq : E = {p,w} := by
    apply (Multiset.Nodup.ext nd (by simp [hne])).mpr
    intro r
    rw [supp]
    simp only [Multiset.insert_eq_cons, Multiset.mem_cons, Multiset.mem_singleton]
    constructor
    · rintro ⟨s,h⟩
      exact (pairs r s h).imp And.left And.left
    · rintro (rfl | rfl)
      · exact ⟨w,order.trans hw.symm⟩
      · exact ⟨p,by rw [hw,zero_add]⟩
  have flat := g.flat _ (g.algebraic (Quintic.abel c p))
  rw [map_sub, ← hd,eq] at flat
  norm_num at flat
  omega

theorem cut (x : Quintic.Pic c) (hx : x ≠ 0) :
    ∃ u v, g.res (g.translate x g.D) = Quintic.abel c u + Quintic.abel c v ∧
    ∀ r, (r = u ∨ r = v) ↔ ∃ s, Quintic.abel c r + x = Quintic.abel c s := by
  obtain ⟨E,hdeg,hres,hs,_⟩ := g.zeros x (properCut c x hx)
  have hd : g.degree (g.translate x g.D - g.D) = 0 := g.flat _ (g.algebraic x)
  rw [map_sub, selfDegree c g, ← hdeg] at hd
  obtain ⟨u,v,rfl⟩ := Multiset.card_eq_two.mp (show E.card = 2 by omega)
  refine ⟨u,v,?_,fun r => ?_⟩
  · rw [hres]
    simp
  · simpa using hs r

omit [CharZero K] [IsAlgClosed K] in
private theorem pair {u v p q : Quintic.Points c} (h : ∀ r, (r = u ∨ r = v) ↔ (r = p ∨ r = q)) :
    (u = p ∧ v = q) ∨ (u = q ∧ v = p) := by
  have hu := (h u).mp (.inl rfl)
  have hv := (h v).mp (.inr rfl)
  have hp := (h p).mpr (.inl rfl)
  have hq := (h q).mpr (.inr rfl)
  grind

def delta (x : Quintic.Pic c) := g.translate x g.D - g.D

theorem restrictAway (x : Quintic.Pic c) (hx : x ≠ 0) :
    g.res (g.translate x g.D) = -x := by
  obtain ⟨p,q,e⟩ := effective c (-x)
  obtain ⟨u,v,d,h⟩ := cut c g x hx
  have supp : ∀ r, (r = u ∨ r = v) ↔ (r = p ∨ r = q) := by
    intro r
    rw [h]
    constructor
    · rintro ⟨s,hs⟩
      apply Quintic.uniquePair c p q r (Quintic.bar c s) (by rw [e]; exact neg_ne_zero.mpr hx)
      rw [Quintic.neg_bar, ← hs, e]
      abel
    · rintro (rfl|rfl)
      · exact ⟨Quintic.bar c q, by rw [Quintic.neg_bar, ← neg_neg x, ← e]; abel⟩
      · exact ⟨Quintic.bar c p, by rw [Quintic.neg_bar, ← neg_neg x, ← e]; abel⟩
  rw [d, ← e]
  rcases pair c supp with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
  · rfl
  · exact add_comm _ _

/-- The translation family fills Pic⁰((Quintic.Pic c)). -/
theorem allClasses (b : g.picZero) :
    ∃ x, delta c g x = b.val := by
  let f : Quintic.Pic c → g.picZero := fun x => ⟨delta c g x, g.algebraic x⟩
  let _ := g.family.sourceTopology
  let _ := g.family.targetTopology
  let _ := g.family.irreducible
  let _ := g.family.pointsClosed
  have collisions : ∀ x y, f x = f y → x = y ∨ x = 0 ∨ x = -g.res g.D := by
    intro x y e
    by_cases hx : x = 0
    · exact Or.inr (Or.inl hx)
    have h : g.translate x g.D = g.translate y g.D :=
      sub_left_inj.mp (congrArg Subtype.val e)
    have eq := congrArg g.res h
    rw [restrictAway c g x hx] at eq
    by_cases hy : y = 0
    · rw [hy, Geometry.zero c g] at eq
      exact Or.inr (Or.inr (by rw [← eq,neg_neg]))
    rw [restrictAway c g y hy] at eq
    exact Or.inl (neg_injective eq)
  obtain ⟨x,h⟩ := fills f 0 (-g.res g.D) collisions g.family.regular g.family.proper 2
    g.family.sourceDim (by simpa using g.family.targetDim) b
  exact ⟨x, congrArg Subtype.val h⟩

/-- A subgroup containing every value except possibly one contains that
value too here. This recovers the normalized self-restriction without
assuming the adjunction isomorphism. -/
theorem originRestriction : g.res g.D = 0 := by
  obtain ⟨p,hp⟩ := nonzeroPoint c
  obtain ⟨r,hr,hw⟩ := thirdPoint c p (none)
  obtain ⟨x,hx,hxc⟩ : ∃ x : Quintic.Pic c, x ≠ 0 ∧ x ≠ -g.res g.D := by
    by_cases he : Quintic.abel c p = -g.res g.D
    · exact ⟨Quintic.abel c r, fun h => hw (embedding c (h.trans (infinity c).symm)),
        fun h => hr (embedding c (h.trans he.symm))⟩
    · exact ⟨_,hp,he⟩
  let y := -g.res g.D - x
  have hy : y ≠ 0 := sub_ne_zero.mpr (Ne.symm hxc)
  obtain ⟨z,hz⟩ := allClasses c g ⟨_,g.picZero.add_mem (g.algebraic x) (g.algebraic y)⟩
  change delta c g z = delta c g x + delta c g y at hz
  have h := congrArg g.res hz
  unfold delta at h
  rw [map_add, map_sub, map_sub, map_sub, restrictAway c g x hx, restrictAway c g y hy] at h
  have zero : g.res (g.translate z g.D) = 0 := by
    apply sub_left_inj.mp (show g.res (g.translate z g.D) - g.res g.D = 0 - g.res g.D from ?_)
    rw [h]
    unfold y
    abel
  by_cases he : z = 0
  · rwa [he, Geometry.zero c g] at zero
  rw [restrictAway c g z he] at zero
  exact (neg_ne_zero.mpr he zero).elim

theorem restrictDelta (x : Quintic.Pic c) : g.res (delta c g x) = -x := by
  by_cases hx : x = 0
  · simp [hx, delta, Geometry.zero c g]
  rw [delta, map_sub, restrictAway c g x hx, originRestriction, sub_zero]

theorem faithful (u v : B) (hu : u ∈ g.picZero) (hv : v ∈ g.picZero)
    (h : g.res u = g.res v) : u = v := by
  obtain ⟨x,hx⟩ := allClasses c g ⟨u,hu⟩
  obtain ⟨y,hy⟩ := allClasses c g ⟨v,hv⟩
  change delta c g x = u at hx
  change delta c g y = v at hy
  rw [← hx, ← hy, restrictDelta, restrictDelta, neg_inj] at h
  exact hx.symm.trans ((congrArg (delta c g) h).trans hy)

theorem deltaAdd (x y : Quintic.Pic c) : delta c g (x+y) = delta c g x + delta c g y := by
  apply faithful c g _ _ (g.algebraic _) (g.picZero.add_mem (g.algebraic x) (g.algebraic y))
  rw [map_add]
  change g.res (delta c g (x+y)) = g.res (delta c g x) + g.res (delta c g y)
  rw [restrictDelta, restrictDelta, restrictDelta]
  abel

theorem translated (L : B) (theta : ∃ z, L = g.translate z g.D) (x : Quintic.Pic c) :
    g.translate x L = delta c g x + L := by
  obtain ⟨z,rfl⟩ := theta
  rw [Geometry.compose c g, ← sub_add_cancel (g.translate (x+z) g.D) g.D]
  change delta c g (x+z) + _ = _
  rw [deltaAdd]
  unfold delta
  abel

theorem square (L : B) (theta : ∃ z, L = g.translate z g.D) (x y : Quintic.Pic c) :
    g.translate x L + g.translate y L = g.translate (x+y) L + L := by
  simp only [translated c g L theta, deltaAdd]
  abel

theorem stabilizer (L : B) (theta : ∃ z, L = g.translate z g.D) (x : Quintic.Pic c) :
    g.translate x L = L ↔ x = 0 := by
  rw [translated c g L theta, add_eq_right]
  constructor
  · intro h
    have h0 : delta c g 0 = 0 := by simp [delta, Geometry.zero c g]
    have e := congrArg g.res (h.trans h0.symm)
    rwa [restrictDelta, restrictDelta, neg_inj] at e
  · rintro rfl
    simp [delta, Geometry.zero c g]

theorem twoTorsion (L : B) (theta : ∃ z, L = g.translate z g.D)
    (x : Quintic.Pic c) (order : x+x = 0) :
    g.translate x L + g.translate x L = L + L := by
  rw [square c g L theta, order, (stabilizer c g L theta 0).mpr rfl]

theorem counterexample (L : B) (theta : ∃ z, L = g.translate z g.D)
    (_symmetry : g.inversePull L = L) :
    ∃ x : Quintic.Pic c, x+x = 0 ∧ g.translate x L ≠ L := by
  obtain ⟨t,ht⟩ := IsAlgClosed.exists_root c.f (by intro he; have hn := c.quintic; simp [Polynomial.natDegree, he] at hn)
  change c.f.eval t = 0 at ht
  let p : Quintic.Points c := (some ⟨(t,0), by simp [ht]⟩)
  have fixed : Quintic.bar c p = p := branch c t ht
  have h := Quintic.neg_bar c p
  rw [fixed] at h
  refine ⟨Quintic.abel c p, ?_, ?_⟩
  · exact (congrArg (fun z => z + Quintic.abel c p) h).trans (neg_add_cancel _)
  · intro e
    have eq := embedding c (((stabilizer c g L theta _).mp e).trans (infinity c).symm)
    exact (show p ≠ none by simp [p]) eq

omit [IsAlgClosed K] in
theorem symmetricBase : g.inversePull g.D = g.D := by
  simpa only [neg_zero, Geometry.zero c g] using Geometry.inversion c g 0

theorem failsOnBase : ∃ x : Quintic.Pic c, x+x = 0 ∧ g.translate x g.D ≠ g.D :=
  counterexample c g g.D ⟨0, (Geometry.zero c g).symm⟩ (symmetricBase c g)

end ThetaSquare
#print axioms ThetaSquare.counterexample
#print axioms ThetaSquare.square
#print axioms ThetaSquare.stabilizer
#print axioms ThetaSquare.twoTorsion
#print axioms ThetaSquare.failsOnBase
#print axioms ThetaSquare.faithful
#print axioms ThetaSquare.cut
#print axioms ThetaSquare.embedding
#print axioms ThetaSquare.Geometry.inversion
#print axioms ThetaSquare.originRestriction
#print axioms ThetaSquare.selfDegree
#print axioms ThetaSquare.effective
#print axioms ThetaSquare.properCut
#print axioms ThetaSquare.fills
#print axioms ThetaSquare.allClasses

#print axioms ThetaSquare.classRiemannRoch
#print axioms ThetaSquare.tangent
