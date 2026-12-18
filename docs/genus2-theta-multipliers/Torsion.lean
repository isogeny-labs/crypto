import Basis

namespace ThetaIntersection
open Lean.Grind ThetaWitness
open ThetaCover.Diagram (mapZero mapNeg)

variable {X Y : Type} [IntModule X] [IntModule Y]

/-- Equal geometric torsion counts, also at levels divisible by the
    characteristic. The target is divisible and every point is torsion. -/
structure Levels (X Y : Type) [IntModule X] [IntModule Y] : Prop where
  count : ∀ n : Int, 0 < n → ∃ (xs : List X) (ys : List Y),
    xs.Nodup ∧ xs.length = ys.length ∧
    (∀ x, x ∈ xs ↔ n • x = 0) ∧ (∀ y, y ∈ ys ↔ n • y = 0)
  torsion : ∀ y : Y, ∃ n : Int, 0 < n ∧ n • y = 0
  divide : ∀ n : Int, 0 < n → ∀ y : Y, ∃ z, n • z = y

namespace Levels

theorem common (div : ∀ n : Int, 0 < n → ∀ y : Y, ∃ z, n • z = y)
    (y : Y) (m : Nat) :
    ∃ z : Y, ∀ i : Int, 0 < i → i ≤ (m:Int)+1 → ∃ b : Int, b • (i • z) = y := by
  induction m with
  | zero =>
    refine ⟨y,?_⟩
    intro i hi le
    exact ⟨1,by rw [show i = 1 by omega,IntModule.one_zsmul,IntModule.one_zsmul]⟩
  | succ m ih =>
    obtain ⟨z,h⟩ := ih
    obtain ⟨w,hw⟩ := div ((m:Int)+2) (by omega) z
    refine ⟨w,?_⟩
    intro i hi le
    by_cases e : i = (m:Int)+2
    · obtain ⟨b,hb⟩ := h 1 (by decide) (by omega)
      exact ⟨b,by rw [e,hw]; rwa [IntModule.one_zsmul] at hb⟩
    obtain ⟨b,hb⟩ := h i hi (by omega)
    refine ⟨b*((m:Int)+2),?_⟩
    rw [← hb,← hw,← IntModule.mul_zsmul,← IntModule.mul_zsmul,
      ← IntModule.mul_zsmul]
    congr 1
    grind

theorem lengthGrid {A B C : Type} (l : List A) (r : List B) (f : A → B → C) :
    (l.flatMap (fun a => r.map (f a))).length = l.length * r.length := by
  induction l with
  | nil => simp
  | cons a l ih => simp [ih,Nat.succ_mul,Nat.add_comm]

omit [IntModule X] in
theorem gridBound {A B : Type} (xs : List A) (ys : List B) (labels : List X)
    (nodup : xs.Nodup) (f : Nat → A → B × X)
    (inj : ∀ i a b, f i a = f i b → a = b)
    (disj : ∀ i j : Nat, i < j → j ≤ labels.length → ∀ a b, f i a ≠ f j b)
    (mem : ∀ i a, a ∈ xs → (f i a).1 ∈ ys ∧ (f i a).2 ∈ labels) :
    (labels.length+1)*xs.length ≤ ys.length*labels.length := by
  let l := List.range (labels.length+1)
  have nd : (l.flatMap (fun i => xs.map (f i))).Nodup := by
    apply List.pairwise_flatMap.mpr
    constructor
    · intro i _
      exact List.Pairwise.map _ (fun a b h eq => h (inj i a b eq)) nodup
    · apply List.Pairwise.imp_of_mem _ List.pairwise_lt_range
      intro i j _ hj lt x hx y hy
      obtain ⟨a,_,rfl⟩ := List.mem_map.mp hx
      obtain ⟨b,_,rfl⟩ := List.mem_map.mp hy
      exact disj i j lt (Nat.le_of_lt_succ (List.mem_range.mp hj)) a b
  have sub : l.flatMap (fun i => xs.map (f i)) ⊆
      ys.flatMap (fun y => labels.map (Prod.mk y)) := by
    intro p hp
    obtain ⟨i,_,h⟩ := List.mem_flatMap.mp hp
    obtain ⟨a,ha,rfl⟩ := List.mem_map.mp h
    exact List.mem_flatMap.mpr ⟨_,(mem i a ha).1,List.mem_map.mpr ⟨_,(mem i a ha).2,rfl⟩⟩
  have e := nd.length_le_of_subset sub
  rw [lengthGrid,lengthGrid,List.length_range] at e
  exact e

/-- Each fiber is labelled by differences from one representative.
    A missed y gives more disjoint translates than the available labels. -/
theorem onto (h : Levels X Y) {F : X → Y} (add : ∀ x y, F (x+y) = F x + F y)
    {k : Int} (pos : 0 < k) (ker : ∀ x, F x = 0 → k • x = 0) (y : Y) :
    ∃ x, F x = y := by
  apply Classical.byContradiction
  intro miss
  obtain ⟨labels,_,_,_,hl,_⟩ := h.count k pos
  obtain ⟨z,hz⟩ := common h.divide y labels.length
  obtain ⟨n,hn,nz⟩ := h.torsion z
  obtain ⟨xs,ys,nd,eq,hx,hy⟩ := h.count n hn
  have pick (u : Y) : ∃ x, ∀ a, F a = u → F x = u := by
    by_cases e : ∃ x, F x = u
    · obtain ⟨x,ex⟩ := e
      exact ⟨x,fun _ _ => ex⟩
    exact ⟨0,fun a ha => False.elim (e ⟨a,ha⟩)⟩
  let rep := fun u => Classical.choose (pick u)
  have repEq (x : X) : F (rep (F x)) = F x := Classical.choose_spec (pick (F x)) x rfl
  let f := fun (i : Nat) (x : X) => (F x + (i:Int) • z,x - rep (F x))
  have inj (i : Nat) (a b : X) (e : f i a = f i b) : a = b := by
    simp only [f,Prod.mk.injEq] at e
    have r : F a = F b := by grind
    rw [r] at e
    grind
  have disj (i j : Nat) (lt : i < j) (le : j ≤ labels.length) (a b : X) :
      f i a ≠ f j b := by
    intro e
    obtain ⟨v,hv⟩ := hz ((j:Int)-i) (by omega) (by omega)
    apply miss
    refine ⟨v • (a-b),?_⟩
    have l := congrArg Prod.fst e
    simp only [f] at l
    rw [mapCoeff add,AddCommGroup.sub_eq_add_neg,add,mapNeg add,← hv,IntModule.sub_zsmul]
    congr 1
    grind
  have mem (i : Nat) (a : X) (ha : a ∈ xs) : (f i a).1 ∈ ys ∧ (f i a).2 ∈ labels := by
    rw [hy,hl]
    constructor
    · change n • (F a + (i:Int) • z) = 0
      rw [IntModule.zsmul_add,← mapCoeff add,(hx a).mp ha,mapZero add,
        ← IntModule.mul_zsmul,Int.mul_comm,IntModule.mul_zsmul,nz,IntModule.zsmul_zero,
        AddCommMonoid.add_zero]
    · apply ker
      change F (a - rep (F a)) = 0
      rw [AddCommGroup.sub_eq_add_neg,add,mapNeg add,repEq]
      grind
  have bound := gridBound xs ys labels nd f inj disj mem
  have nonempty : 0 < xs.length := List.length_pos_of_mem ((hx 0).mpr (IntModule.zsmul_zero n))
  rw [← eq,Nat.mul_comm xs.length] at bound
  exact Nat.not_le_of_gt (Nat.mul_lt_mul_of_pos_right (Nat.lt_succ_self _) nonempty) bound

end Levels

#print axioms Levels.common
#print axioms Levels.lengthGrid
#print axioms Levels.gridBound
#print axioms Levels.onto

end ThetaIntersection
