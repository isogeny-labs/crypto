import DirectOrderReplay
import Std.Data.HashMap.Lemmas

namespace DirectOrderReplay

def PowerTableSound (modulus : Nat) (table : PowerTable) : Prop :=
  ∀ (key : Nat × Nat) (value : Nat), table[key]? = some value → value = ProjectiveBatch.powMod modulus key.1 key.2

private theorem storePower_sound (modulus limit : Nat) (table : PowerTable) (key : Nat × Nat)
    (sound : PowerTableSound modulus table) : PowerTableSound modulus (storePower modulus limit table key) := by
  unfold storePower storePowerEntry
  split
  · intro query value found
    by_cases eq : key = query
    · subst query
      simpa [Std.HashMap.getElem?_insert] using found.symm
    · exact sound query value (by simpa [Std.HashMap.getElem?_insert, eq] using found)
  · exact sound

private theorem storePowerEntry_bound (entry : (Nat × Nat) → α) (limit : Nat)
    (table : Std.HashMap (Nat × Nat) α) (key : Nat × Nat)
    (bounded : table.size ≤ limit) : (storePowerEntry entry limit table key).size ≤ limit := by
  unfold storePowerEntry
  split
  · rename_i inserted
    simp only [Bool.and_eq_true, decide_eq_true_eq] at inserted
    have room : table.size < limit := inserted.1
    exact Nat.le_trans Std.HashMap.size_insert_le (by omega)
  · exact bounded

private theorem table_empty (modulus limit : Nat) :
    PowerTableSound modulus (∅ : PowerTable) ∧ (∅ : PowerTable).size ≤ limit := by
  refine ⟨?_, by simp⟩
  intro key value found
  simp at found

private theorem fold_invariant {α : Type u} {β : Type v} (f : α → β → α) (P : α → Prop)
    (step : ∀ acc x, P acc → P (f acc x)) (items : List β) (acc : α) (initial : P acc) :
    P (items.foldl f acc) := by
  induction items generalizing acc with
  | nil => exact initial
  | cons x rest ih => exact ih _ (step acc x initial)

theorem buildPowerEntries_bound (poly : Polynomial) (axes : List Nat) (limit : Nat)
    (entry : (Nat × Nat) → α) : (buildPowerEntries poly axes limit entry).size ≤ limit := by
  unfold buildPowerEntries
  split
  · simp
  · apply fold_invariant _ (fun (table : Std.HashMap (Nat × Nat) α) => table.size ≤ limit)
    · intro table axis initial
      rw [← Array.foldl_toList]
      apply fold_invariant _ (fun (table : Std.HashMap (Nat × Nat) α) => table.size ≤ limit)
      · intro acc residue sound
        apply fold_invariant _ (fun (table : Std.HashMap (Nat × Nat) α) => table.size ≤ limit)
        · intro current term valid
          exact storePowerEntry_bound _ _ _ _ valid
        · exact sound
      · exact initial
    · simp

theorem buildPowerTable_valid (poly : Polynomial) (axes : List Nat) (limit : Nat) :
    PowerTableSound poly.modulus (buildPowerTable poly axes limit) ∧
      (buildPowerTable poly axes limit).size ≤ limit := by
  unfold buildPowerTable buildPowerEntries
  split
  · exact table_empty _ _
  · apply fold_invariant _ (fun table => PowerTableSound poly.modulus table ∧ table.size ≤ limit)
    · intro table axis initial
      rw [← Array.foldl_toList]
      apply fold_invariant _ (fun table => PowerTableSound poly.modulus table ∧ table.size ≤ limit)
      · intro acc residue sound
        apply fold_invariant _ (fun table => PowerTableSound poly.modulus table ∧ table.size ≤ limit)
        · intro current term valid
          exact ⟨storePower_sound _ _ _ _ valid.1, storePowerEntry_bound _ _ _ _ valid.2⟩
        · exact sound
      · exact initial
    · exact table_empty _ _

theorem cachedPower_correct (modulus : Nat) (table : PowerTable) (key : Nat × Nat)
    (sound : PowerTableSound modulus table) :
    (cachedPower modulus table key).1 = ProjectiveBatch.powMod modulus key.1 key.2 := by
  unfold cachedPower
  split
  · rename_i value found
    exact sound key value found
  · rfl

theorem fold_first {α β γ : Type} (f : α × β → γ → α × β) (g : α → γ → α)
    (same : ∀ acc key, (f acc key).1 = g acc.1 key)
    (items : List γ) (init : α × β) :
    (items.foldl f init).1 = items.foldl g init.1 := by
  induction items generalizing init with
  | nil => rfl
  | cons key rest ih => simp only [List.foldl_cons, ih, same]

theorem cachedTerm_correct (modulus : Nat) (table : PowerTable) (residues : List Nat)
    (term : PreparedTerm) (sound : PowerTableSound modulus table) :
    (cachedTerm modulus table residues term).1 = termValue modulus residues term := by
  let step (acc : Nat × PowerUse) (key : Nat × Nat) :=
    let (power, used) := cachedPower modulus table key
    (acc.1 * power % modulus, acc.2.add used)
  have same (acc : Nat × PowerUse) (key : Nat × Nat) :
      (step acc key).1 = acc.1 * ProjectiveBatch.powMod modulus key.1 key.2 % modulus := by
    change acc.1 * (cachedPower modulus table key).1 % modulus = _
    rw [cachedPower_correct _ _ _ sound]
  have projection := fold_first step (fun acc key => acc * ProjectiveBatch.powMod modulus key.1 key.2 % modulus)
    same (residues.zip term.assignedPowers)
    (term.coefficient, ({} : PowerUse))
  change ((residues.zip term.assignedPowers).foldl step (term.coefficient, {})).1 % modulus = _
  rw [projection]
  rfl

theorem cachedCoefficients_correct (modulus : Nat) (table : PowerTable) (terms : List PreparedTerm)
    (residues : List Nat) (sound : PowerTableSound modulus table) :
    (cachedCoefficients modulus table terms residues).1 = coefficientMap modulus terms residues := by
  let step (acc : Std.HashMap (List Nat) Nat × PowerUse) (term : PreparedTerm) :=
    let (value, used) := cachedTerm modulus table residues term
    (addCoefficient modulus acc.1 term.bucket value, acc.2.add used)
  have same (acc : Std.HashMap (List Nat) Nat × PowerUse) (term : PreparedTerm) :
      (step acc term).1 = addTerm modulus residues acc.1 term := by
    change addCoefficient modulus acc.1 term.bucket (cachedTerm modulus table residues term).1 = _
    rw [cachedTerm_correct _ _ _ _ sound]
    rfl
  exact fold_first step _ same terms ({}, {})

def CacheSound (modulus : Nat) : Option PowerTable → Prop
  | none => True
  | some table => PowerTableSound modulus table

theorem evalSupport_correct (modulus : Nat) (cache : Option PowerTable) (terms : List PreparedTerm)
    (residues : List Nat) (sound : CacheSound modulus cache) :
    (evalSupport modulus cache terms residues).1 = supportSize modulus terms residues := by
  cases cache with
  | none => rfl
  | some table =>
    change (cachedCoefficients modulus table terms residues).1.fold
      (fun n _ c => if c = 0 then n else n + 1) 0 = _
    rw [cachedCoefficients_correct _ _ _ _ sound]
    rfl

#print axioms buildPowerTable_valid
#print axioms cachedPower_correct
#print axioms cachedTerm_correct
#print axioms evalSupport_correct

end DirectOrderReplay
