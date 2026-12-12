import CanonicalVisitCounts

namespace StructuralEdgeBounds

open DirectOrderReplay (PreparedTerm Polynomial ParentChoice distinct ordinaryTerm ordinaryBucket
  declarativeSupport supportSize)

/-- The multiplicative property used of residues of a prime field. -/
def FieldResidues (p : Nat) : Prop :=
  2 ≤ p ∧ ∀ a b : Nat, a % p ≠ 0 → b % p ≠ 0 → (a * b) % p ≠ 0

theorem zero_exponent (p x : Nat) (field : FieldResidues p) :
    ProjectiveBatch.powMod p x 0 = 1 := by
  rw [DirectOrderReplay.powMod_correct, Nat.pow_zero, Nat.mod_eq_of_lt]
  have := field.1
  omega

private theorem power_nonzero (p x e : Nat) (field : FieldResidues p)
    (safe : e = 0 ∨ x % p ≠ 0) : x^e % p ≠ 0 := by
  cases e with
  | zero =>
    rw [Nat.pow_zero, Nat.mod_eq_of_lt]
    · decide
    · have := field.1
      omega
  | succ e =>
    have nz : x % p ≠ 0 := safe.resolve_left (by omega)
    induction e with
    | zero => simpa using nz
    | succ e ih =>
      rw [Nat.pow_succ]
      exact field.2 _ _ (ih (Or.inr nz)) nz

private theorem product_nonzero (p : Nat) (factors : List (Nat × Nat))
    (field : FieldResidues p) (safe : ∀ pair ∈ factors, pair.2 = 0 ∨ pair.1 % p ≠ 0) :
    ((factors.map fun (x,e) => x^e).foldr (· * ·) 1) % p ≠ 0 := by
  induction factors with
  | nil =>
    have size := field.1
    simp [Nat.mod_eq_of_lt (show 1 < p by omega)]
  | cons pair rest ih =>
    obtain ⟨x,e⟩ := pair
    exact field.2 _ _ (power_nonzero p x e field (safe (x,e) (by simp)))
      (ih (fun pair h => safe pair (List.mem_cons_of_mem _ h)))

theorem singleton_survives (p : Nat) (terms : List PreparedTerm) (values key : List Nat)
    (term : PreparedTerm) (field : FieldResidues p)
    (singleton : terms.filter (fun t => t.bucket == key) = [term])
    (coefficient : term.coefficient % p ≠ 0)
    (safe : ∀ pair ∈ values.zip term.assignedPowers, pair.2 = 0 ∨ pair.1 % p ≠ 0) :
    ordinaryBucket terms values key % p ≠ 0 := by
  simp only [ordinaryBucket, singleton, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    Nat.add_zero, ordinaryTerm]
  exact field.2 _ _ coefficient (product_nonzero _ _ field safe)

inductive Samples : List (Array Nat) → List Nat → Prop
  | nil : Samples [] []
  | cons : v ∈ domain.toList → Samples domains vs → Samples (domain :: domains) (v :: vs)

def allowedPowers (p : Nat) : List (Array Nat) → List Nat → Bool
  | [], [] => true
  | domain :: ds, e :: es =>
      (e == 0 || domain.all (fun v => v % p != 0)) && allowedPowers p ds es
  | _, _ => false

private theorem allowed_safe (p : Nat) {domains : List (Array Nat)} {values : List Nat}
    (sample : Samples domains values) (powers : List Nat) (allowed : allowedPowers p domains powers = true) :
    ∀ pair ∈ values.zip powers, pair.2 = 0 ∨ pair.1 % p ≠ 0 := by
  induction sample generalizing powers with
  | nil => simp
  | @cons v domain ds vs mem _ ih =>
    cases powers with
    | nil => simp
    | cons e es =>
      simp only [allowedPowers, Bool.and_eq_true] at allowed
      rintro ⟨x,k⟩ inZip
      rcases List.mem_cons.mp inZip with eq | tail
      · cases eq
        have eligible := allowed.1
        simp only [Bool.or_eq_true] at eligible
        rcases eligible with zero | nz
        · exact Or.inl (beq_iff_eq.mp zero)
        · right
          have all := Array.all_eq_true_iff_forall_mem.mp nz v (by simpa using mem)
          exact bne_iff_ne.mp all
      · exact ih es allowed.2 _ tail

def projectedBuckets (terms : List PreparedTerm) : List (List Nat) :=
  distinct (terms.map PreparedTerm.bucket)

def guaranteedBucket (p : Nat) (domains : List (Array Nat)) (terms : List PreparedTerm)
    (key : List Nat) : Bool :=
  match terms.filter (fun t => t.bucket == key) with
  | [term] => term.coefficient % p != 0 && allowedPowers p domains term.assignedPowers
  | _ => false

def guaranteedSupport (p : Nat) (domains : List (Array Nat)) (terms : List PreparedTerm) : Nat :=
  ((projectedBuckets terms).filter (guaranteedBucket p domains terms)).length

private theorem filter_le_of_imp {α : Type} (xs : List α) (f g : α → Bool)
    (implies : ∀ x ∈ xs, f x = true → g x = true) :
    (xs.filter f).length ≤ (xs.filter g).length := by
  induction xs with
  | nil => simp
  | cons x rest ih =>
    have tail := ih (fun y hy yes => implies y (List.mem_cons_of_mem _ hy) yes)
    cases fx : f x with
    | false => cases gx : g x <;> simp [List.filter_cons, fx, gx] <;> omega
    | true =>
      have gx := implies x (by simp) fx
      simp [List.filter_cons, fx, gx, tail]

theorem support_upper (p : Nat) (terms : List PreparedTerm) (values : List Nat) :
    supportSize p terms values ≤ (projectedBuckets terms).length := by
  rw [DirectOrderReplay.supportSize_correct]
  exact List.length_filter_le _ _

theorem support_lower (p : Nat) (terms : List PreparedTerm) (domains : List (Array Nat))
    (values : List Nat) (sample : Samples domains values) (field : FieldResidues p) :
    guaranteedSupport p domains terms ≤ supportSize p terms values := by
  rw [DirectOrderReplay.supportSize_correct]
  apply filter_le_of_imp
  intro key _ guaranteed
  unfold guaranteedBucket at guaranteed
  split at guaranteed
  next term singleton =>
    simp only [Bool.and_eq_true] at guaranteed
    exact bne_iff_ne.mpr (singleton_survives p terms values key term field singleton
      (bne_iff_ne.mp guaranteed.1) (allowed_safe p sample _ guaranteed.2))
  next _ => simp at guaranteed

#print axioms zero_exponent
#print axioms singleton_survives
#print axioms support_upper
#print axioms support_lower


private theorem singleton_filter (terms : List PreparedTerm) (unique : (terms.map PreparedTerm.bucket).Nodup)
    (term : PreparedTerm) (present : term ∈ terms) :
    terms.filter (fun t => t.bucket == term.bucket) = [term] := by
  induction terms with
  | nil => simp at present
  | cons head rest ih =>
    obtain ⟨different, tailUnique⟩ := List.nodup_cons.mp unique
    rcases List.mem_cons.mp present with rfl | mem
    · have filtered : rest.filter (fun t => t.bucket == term.bucket) = [] := by
        apply List.filter_eq_nil_iff.mpr
        intro other member equal
        exact different (List.mem_map.mpr ⟨other, member, beq_iff_eq.mp equal⟩)
      simp [filtered]
    · have differentKey : head.bucket ≠ term.bucket := fun eq =>
        different (List.mem_map.mpr ⟨term, mem, eq.symm⟩)
      simp [differentKey, ih tailUnique mem]

private theorem distinct_of_unique {α : Type} [DecidableEq α] (xs : List α) (unique : xs.Nodup) :
    distinct xs = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    obtain ⟨different, tailUnique⟩ := List.nodup_cons.mp unique
    simp [distinct, ih tailUnique, different]

/-- Before any assignment, distinct normalized monomials are all guaranteed. -/
theorem root_structural_exact (p : Nat) (terms : List PreparedTerm)
    (unique : (terms.map PreparedTerm.bucket).Nodup)
    (unassigned : ∀ t ∈ terms, t.assignedPowers = [])
    (nonzero : ∀ t ∈ terms, t.coefficient % p ≠ 0) (field : FieldResidues p) :
    guaranteedSupport p [] terms = terms.length ∧
      supportSize p terms [] = terms.length ∧ (projectedBuckets terms).length = terms.length := by
  have upper : (projectedBuckets terms).length = terms.length := by
    simp [projectedBuckets, distinct_of_unique _ unique]
  have all : (projectedBuckets terms).filter (guaranteedBucket p [] terms) = projectedBuckets terms := by
    apply List.filter_eq_self.mpr
    intro key known
    have source : key ∈ terms.map PreparedTerm.bucket :=
      (DirectOrderReplay.mem_distinct _ _).mp known
    obtain ⟨term, mem, rfl⟩ := List.mem_map.mp source
    simp [guaranteedBucket, singleton_filter terms unique term mem, unassigned term mem,
      nonzero term mem, allowedPowers]
  have lower : guaranteedSupport p [] terms = terms.length := by
    rw [guaranteedSupport, all, upper]
  have fromBelow := support_lower p terms [] [] Samples.nil field
  have fromAbove := support_upper p terms []
  exact ⟨lower, Nat.le_antisymm (by simpa [upper] using fromAbove) (by simpa [lower] using fromBelow), upper⟩

open DirectOrderReplay (Polynomial projectTerms)

theorem root_projects_distinct (poly : Polynomial) (arity : Nat) (axes : List Nat)
    (unique : (poly.terms.map Prod.fst).Nodup)
    (shape : ∀ term ∈ poly.terms, term.1.size = arity)
    (covers : ∀ i, i < arity → i ∈ axes) :
    ((projectTerms poly [] axes).map PreparedTerm.bucket).Nodup := by
  simp only [projectTerms, List.map_map, Function.comp_def]
  rw [List.Nodup, List.pairwise_map] at unique ⊢
  apply unique.imp_of_mem
  intro left right hl hr neq same
  refine neq (Array.ext ((shape left hl).trans (shape right hr).symm) ?_)
  intro i li ri
  have atIndex := List.map_inj_left.mp same i (covers i (by simpa [shape left hl] using li))
  simpa [getElem!_pos left.1 i li, getElem!_pos right.1 i ri] using atIndex

theorem projected_root_exact (poly : Polynomial) (arity : Nat) (axes : List Nat)
    (unique : (poly.terms.map Prod.fst).Nodup)
    (shape : ∀ term ∈ poly.terms, term.1.size = arity)
    (covers : ∀ i, i < arity → i ∈ axes)
    (nonzero : ∀ term ∈ poly.terms, term.2 % poly.modulus ≠ 0)
    (field : FieldResidues poly.modulus) :
    guaranteedSupport poly.modulus [] (projectTerms poly [] axes) = poly.terms.length ∧
      supportSize poly.modulus (projectTerms poly [] axes) [] = poly.terms.length ∧
      (projectedBuckets (projectTerms poly [] axes)).length = poly.terms.length := by
  have root := root_structural_exact poly.modulus (projectTerms poly [] axes)
    (root_projects_distinct poly arity axes unique shape covers)
    (by intro term mem; obtain ⟨_, _, rfl⟩ := List.mem_map.mp mem; rfl)
    (by intro term mem; obtain ⟨raw, h, rfl⟩ := List.mem_map.mp mem; exact nonzero raw h)
    field
  simpa only [projectTerms, List.length_map] using root

#print axioms projected_root_exact


private theorem Samples.append {a b : List (Array Nat)} {x y : List Nat}
    (left : Samples a x) (right : Samples b y) : Samples (a ++ b) (x ++ y) := by
  induction left with
  | nil => exact right
  | cons mem _ ih => exact .cons mem ih

private theorem sample_replicate (domain : Array Nat) (values : List Nat)
    (all : ∀ v ∈ values, v ∈ domain.toList) :
    Samples (List.replicate values.length domain) values := by
  induction values with
  | nil => exact .nil
  | cons x rest ih =>
    exact .cons (all x (by simp)) (ih (fun v m => all v (List.mem_cons_of_mem _ m)))

open DirectOrderReplay (ParentChoice chainChoices cartesian parentLists widthAt childCosts parentSupport)
open CanonicalVisitCounts (choicesFor childCount replaySlices)

private theorem choice_samples (domain : Array Nat) (count : Nat) (choice : ParentChoice)
    (mem : choice ∈ chainChoices domain count) :
    Samples (List.replicate count domain) choice.residues := by
  obtain ⟨ranks, found, rfl⟩ := List.mem_map.mp mem
  have valid := (CanonicalHistogram.mem_tuples domain.size count ranks).mp found
  let values := (DirectOrderReplay.choiceFromRanks domain ranks).residues
  have length : values.length = count := by
    simp [values, DirectOrderReplay.choiceFromRanks, valid.1]
  rw [← length]
  apply sample_replicate
  intro v hv
  obtain ⟨rank, picked, rfl⟩ := List.mem_map.mp hv
  have inRange := valid.2.2 rank (List.mem_reverse.mp picked)
  simp [getElem!_pos domain rank inRange, Array.getElem_mem]

def assignedDomains (slices : List (Array Nat × Nat)) : List (Array Nat) :=
  slices.flatMap fun (domain, n) => List.replicate n domain

private theorem replay_samples (slices : List (Array Nat × Nat)) (parents : List ParentChoice)
    (found : parents ∈ parentLists [] (choicesFor slices)) :
    Samples (assignedDomains slices) (parents.flatMap ParentChoice.residues) := by
  simp only [DirectOrderReplay.parentLists_cartesian, List.reverse_nil, List.nil_append,
    List.map_id'] at found
  induction slices generalizing parents with
  | nil =>
    have nil : parents = [] := by simpa [choicesFor, cartesian] using found
    subst parents
    exact .nil
  | cons slice rest ih =>
    obtain ⟨domain, n⟩ := slice
    simp only [choicesFor, List.map_cons, cartesian, List.mem_flatMap] at found
    obtain ⟨choice, choiceMem, inMap⟩ := found
    obtain ⟨tail, tailMem, rfl⟩ := List.mem_map.mp inMap
    exact (choice_samples domain n choice choiceMem).append (ih tail tailMem)

private theorem child_cost_bounds (p : Nat) (terms : List PreparedTerm) (slices : List (Array Nat × Nat))
    (j : Nat) (parents : List ParentChoice) (mem : parents ∈ parentLists [] (choicesFor slices))
    (field : FieldResidues p) :
    widthAt parents j * guaranteedSupport p (assignedDomains slices) terms ≤
      (childCosts p terms j parents).sum ∧
    (childCosts p terms j parents).sum ≤ widthAt parents j * (projectedBuckets terms).length := by
  have lower := support_lower p terms (assignedDomains slices) (parents.flatMap ParentChoice.residues)
    (replay_samples slices parents mem) field
  have upper := support_upper p terms (parents.flatMap ParentChoice.residues)
  simp only [childCosts, List.sum_replicate_nat, parentSupport]
  rw [← DirectOrderReplay.supportSize_correct]
  exact ⟨Nat.mul_le_mul_left _ lower, Nat.mul_le_mul_left _ upper⟩

private theorem sum_mono {α : Type} (xs : List α) (f g : α → Nat)
    (bounds : ∀ x ∈ xs, f x ≤ g x) : (xs.map f).sum ≤ (xs.map g).sum := by
  induction xs with
  | nil => simp
  | cons x rest ih =>
    exact Nat.add_le_add (bounds x (by simp)) (ih (fun y mem => bounds y (List.mem_cons_of_mem _ mem)))

private theorem sum_scale (xs : List Nat) (factor : Nat) :
    (xs.map fun x => x * factor).sum = xs.sum * factor := by
  induction xs with
  | nil => simp
  | cons x rest ih => simp [ih, Nat.add_mul]

private theorem sum_child_costs (p : Nat) (terms : List PreparedTerm) (j : Nat)
    (parents : List (List ParentChoice)) :
    ((parents.flatMap (childCosts p terms j)).sum) =
      (parents.map fun parts => (childCosts p terms j parts).sum).sum := by
  induction parents with
  | nil => rfl
  | cons parts rest ih =>
    simp [List.flatMap_cons, DirectOrderReplay.sum_append, ih]

theorem canonical_edge_interval (p : Nat) (terms : List PreparedTerm) (slices : List (Array Nat × Nat))
    (j : Nat) (field : FieldResidues p) :
    childCount slices j * guaranteedSupport p (assignedDomains slices) terms ≤
      ((parentLists [] (choicesFor slices)).flatMap (childCosts p terms j)).sum ∧
    ((parentLists [] (choicesFor slices)).flatMap (childCosts p terms j)).sum ≤
      childCount slices j * (projectedBuckets terms).length := by
  let parents := parentLists [] (choicesFor slices)
  rw [sum_child_costs, ← CanonicalVisitCounts.product_child_count slices j]
  have lower := sum_mono parents _ _ (fun parts mem => (child_cost_bounds p terms slices j parts mem field).1)
  have upper := sum_mono parents _ _ (fun parts mem => (child_cost_bounds p terms slices j parts mem field).2)
  have factor (n : Nat) : (parents.map (fun ps => widthAt ps j * n)).sum =
      (parents.map (fun ps => widthAt ps j)).sum * n := by
    simpa [List.map_map, Function.comp_def] using sum_scale (parents.map (fun ps => widthAt ps j)) n
  rw [factor] at lower upper
  exact ⟨lower, upper⟩

def replayTerms (poly : Polynomial) (chains : List (List Nat)) (counts : List Nat) : List PreparedTerm :=
  let slices := chains.zip counts
  let assigned := slices.flatMap (fun (axes, count) => axes.take count)
  let remaining := (slices.flatMap (fun (axes, count) => axes.drop count)) ++ [poly.domains.size - 1]
  projectTerms poly assigned remaining

def structuralEdge (poly : Polynomial) (chains : List (List Nat)) (counts : List Nat)
    (j : Nat) : Nat × Nat :=
  if poly.domains.any (·.isEmpty) then (0, 0)
  else
    let slices := replaySlices poly chains counts
    let terms := replayTerms poly chains counts
    let visits := childCount slices j
    (visits * guaranteedSupport poly.modulus (assignedDomains slices) terms,
      visits * (projectedBuckets terms).length)

theorem replay_edge_interval (poly : Polynomial) (chains : List (List Nat)) (counts edges : List Nat)
    (slot j : Nat) (edge : edges[slot]? = some j) (cache : Option DirectOrderReplay.PowerTable)
    (verified : DirectOrderReplay.CacheSound poly.modulus cache) (field : FieldResidues poly.modulus) :
    let interval := structuralEdge poly chains counts j
    let weight := (DirectOrderReplay.replayRow poly chains counts edges cache).1[slot]?.getD 0
    interval.1 ≤ weight ∧ weight ≤ interval.2 := by
  have nonempty : edges.isEmpty = false := by cases edges <;> simp_all
  by_cases empty : poly.domains.any (·.isEmpty) = true
  · simp [structuralEdge, DirectOrderReplay.replayRow, empty, List.getElem?_map, edge]
  · simp only [structuralEdge, DirectOrderReplay.replayRow, nonempty, Bool.false_or, if_neg empty]
    rw [DirectOrderReplay.visit_weight _ _ verified _ _ _ _ _ (by simp) slot j edge]
    simp only [List.getElem?_map, edge, Option.map_some, Option.getD_some, Nat.zero_add]
    exact (by
      simpa [replayTerms, choicesFor, replaySlices, List.map_map, Function.comp_def] using
        canonical_edge_interval poly.modulus (replayTerms poly chains counts) (replaySlices poly chains counts)
          j field)

private theorem root_zip (chains : List (List Nat)) :
    chains.zip (List.replicate chains.length 0) = chains.map (fun chain => (chain, 0)) := by
  induction chains with
  | nil => rfl
  | cons chain rest ih => simp [List.replicate_succ, ih]

theorem replay_root_exact (poly : Polynomial) (chains : List (List Nat)) (edges : List Nat)
    (arity : Nat) (slot j : Nat) (edge : edges[slot]? = some j)
    (unique : (poly.terms.map Prod.fst).Nodup)
    (shape : ∀ term ∈ poly.terms, term.1.size = arity)
    (covers : ∀ i, i < arity → i ∈ chains.flatten ++ [poly.domains.size - 1])
    (nonzero : ∀ term ∈ poly.terms, term.2 % poly.modulus ≠ 0)
    (nonempty : poly.domains.any (·.isEmpty) = false) (field : FieldResidues poly.modulus) :
    let counts := List.replicate chains.length 0
    (DirectOrderReplay.replayRow poly chains counts edges).1[slot]?.getD 0 =
      childCount (replaySlices poly chains counts) j * poly.terms.length := by
  let counts := List.replicate chains.length 0
  have terms : replayTerms poly chains counts = projectTerms poly [] (chains.flatten ++ [poly.domains.size - 1]) := by
    have noAssigned : chains.flatMap (fun _ => ([] : List Nat)) = [] :=
      List.flatMap_eq_nil_iff.mpr (fun _ _ => rfl)
    simp [replayTerms, counts, root_zip, List.flatMap_map, Function.comp_def, List.flatMap_id, noAssigned]
  have domains : assignedDomains (replaySlices poly chains counts) = [] := by
    simp [assignedDomains, replaySlices, counts, root_zip, List.flatMap_map, Function.comp_def]
  have exactRoot := projected_root_exact poly arity (chains.flatten ++ [poly.domains.size - 1])
    unique shape covers nonzero field
  have interval := replay_edge_interval poly chains counts edges slot j edge none trivial field
  simp only [structuralEdge, nonempty, Bool.false_eq_true, ↓reduceIte, terms, domains,
    exactRoot.1, exactRoot.2.2] at interval
  exact Nat.le_antisymm interval.2 interval.1

#print axioms canonical_edge_interval
#print axioms replay_edge_interval
#print axioms replay_root_exact

private def zeroRankExample : Polynomial :=
  ⟨5, #[#[0,1], #[0,1], #[1]], [(#[0,0,0], 1), (#[1,0,1], 2)]⟩

#guard structuralEdge zeroRankExample [[0],[1]] [1,0] 1 == (4, 8)
#guard (DirectOrderReplay.replayRow zeroRankExample [[0],[1]] [1,0] [1]).1 == [6]

end StructuralEdgeBounds
