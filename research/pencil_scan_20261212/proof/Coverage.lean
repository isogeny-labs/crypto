import Std
namespace Coverage
variable {V I : Type}

def degree (cols : List I) (hit : V → I → Bool) (v : V) :=
  (cols.filter (hit v)).length

def load (vs : List V) (hit : V → I → Bool) (i : I) :=
  (vs.filter (fun v => hit v i)).length

def total (vs : List V) (cols : List I) (hit : V → I → Bool) :=
  (vs.map (degree cols hit)).sum

theorem rows (vs : List V) (cols : List I) (hit : V → I → Bool)
    (d : Nat) (h : ∀ v ∈ vs, d ≤ degree cols hit v) :
    vs.length * d ≤ total vs cols hit := by
  induction vs with
  | nil => simp [total]
  | cons v vs ih =>
    have a := h v (by simp)
    have b := ih (fun u m => h u (by simp [m]))
    simp only [total, List.map_cons, List.sum_cons, List.length_cons,
      Nat.add_mul, Nat.one_mul] at *
    omega

theorem splitCol (vs : List V) (cols : List I) (hit : V → I → Bool) (i : I) :
    total vs (i::cols) hit = load vs hit i + total vs cols hit := by
  induction vs with
  | nil => simp [total, load]
  | cons v vs ih =>
    unfold total load at *
    cases h : hit v i <;>
      simp only [degree, List.map_cons, List.sum_cons, List.filter_cons, h,
        Bool.false_eq_true, ↓reduceIte, List.length_cons] at ih ⊢ <;> omega

-- Columns outside the compressed approximation. A witnessed column
-- costs at most k except for exceptional columns, which can cost r.
theorem columns (vs : List V) (cols : List I) (hit : V → I → Bool)
    (bad exc : I → Bool) (k r : Nat)
    (hb : ∀ i ∈ cols, ∀ v ∈ vs, hit v i = true → bad i = true)
    (he : ∀ i ∈ cols, exc i = false → load vs hit i ≤ k)
    (hr : ∀ i ∈ cols, load vs hit i ≤ r) :
    total vs cols hit ≤
      (cols.filter bad).length * k + (cols.filter exc).length * r := by
  induction cols with
  | nil =>
    have z : total vs [] hit = 0 := by
      clear hb he hr
      induction vs with
      | nil => simp [total]
      | cons v vs ih => simp [total, degree] at ih ⊢; exact ih
    simp [z]
  | cons i cols ih =>
    have t := ih (fun j m => hb j (by simp [m]))
      (fun j m => he j (by simp [m])) (fun j m => hr j (by simp [m]))
    have a := hr i (by simp)
    have b := he i (by simp)
    have z : bad i = false → load vs hit i = 0 := by
      intro e
      have hf : vs.filter (fun v => hit v i) = [] := by
        apply List.eq_nil_iff_forall_not_mem.mpr
        intro v m
        obtain ⟨m', hm⟩ := List.mem_filter.mp m
        have h := hb i (by simp) v m' hm
        simp [e] at h
      simp [load,hf]
    rw [splitCol]
    cases u : bad i <;> cases w : exc i <;>
      simp [u, w, Nat.add_mul] at b z ⊢ <;> omega

-- Filter and count discarded vertices without an independence premise.
theorem remove (xs : List V) (f : V → Bool) :
    xs.length = (xs.filter f).length + (xs.filter (fun v => !(f v))).length := by
  induction xs with
  | nil => simp
  | cons v xs ih =>
    cases a : f v <;> simp [a] <;> omega

-- The decoder's candidate set vs is fixed by the message.
-- The deficient filter and witnesses may be chosen afterwards.
theorem residual (vs : List V) (cols : List I) (hit : V → I → Bool)
    (bad exc : I → Bool) (poor : V → Bool) (d k r : Nat)
    (hd : ∀ v ∈ vs, poor v = false → d ≤ degree cols hit v)
    (hb : ∀ i ∈ cols, ∀ v ∈ vs, hit v i = true → bad i = true)
    (he : ∀ i ∈ cols, exc i = false → load vs hit i ≤ k)
    (hr : ∀ i ∈ cols, load vs hit i ≤ r) :
    vs.length * d ≤ (vs.filter poor).length * d +
      (cols.filter bad).length * k + (cols.filter exc).length * r := by
  let good := vs.filter (fun v => !(poor v))
  have hg : ∀ v ∈ good, d ≤ degree cols hit v := by
    intro v m
    obtain ⟨hv, hp⟩ := List.mem_filter.mp m
    exact hd v hv (by simpa using hp)
  have a := rows good cols hit d hg
  have b : total good cols hit ≤ total vs cols hit := by
    unfold good
    clear a hg hd hb he hr
    induction vs with
    | nil => simp
    | cons v vs ih =>
      cases e : poor v <;> simp [total,e] at ih ⊢ <;> omega
  have c := columns vs cols hit bad exc k r hb he hr
  have e : vs.length * d = (vs.filter poor).length * d + good.length * d := by
    rw [← Nat.add_mul, remove vs poor]
  omega

end Coverage
#print axioms Coverage.rows
#print axioms Coverage.splitCol
#print axioms Coverage.columns
#print axioms Coverage.remove
#print axioms Coverage.residual
