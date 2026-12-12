import Std
namespace Omissions

-- V is the list domain of omitted labels, I the possible positive
-- distances, B the still unseen second sum. No independence is assumed.
variable {V I B : Type}

def rows (vs : List V) (is : List I) (hit : V → I → Bool) :=
  (vs.map (fun v => (is.filter (hit v)).length)).sum

theorem many (vs : List V) (is : List I) (hit : V → I → Bool) (d : Nat)
    (h : ∀ v ∈ vs, d ≤ (is.filter (hit v)).length) :
    vs.length * d ≤ rows vs is hit := by
  induction vs with
  | nil => simp [rows]
  | cons v vs ih =>
    have a := h v (by simp)
    have b := ih (fun u m => h u (by simp [m]))
    simp only [rows, List.map_cons, List.sum_cons, List.length_cons,
      Nat.add_mul, Nat.one_mul] at *
    omega

theorem peel (vs : List V) (is : List I) (hit : V → I → Bool) (i : I) :
    rows vs (i::is) hit =
      (vs.filter (fun v => hit v i)).length + rows vs is hit := by
  induction vs with
  | nil => simp [rows]
  | cons v vs ih =>
    unfold rows at *
    cases h : hit v i <;>
      simp only [List.map_cons, List.sum_cons, List.filter_cons, h,
        Bool.false_eq_true, ↓reduceIte, List.length_cons] at ih ⊢ <;> omega

-- A fixed distance sends distinct omitted labels to distinct sums.
theorem distinct (vs : List V) (test : V → Bool) (f : V → B)
    (hn : vs.Nodup) (inj : ∀ v u, f v = f u → v = u) :
    ((vs.filter test).map f).Nodup := by
  induction vs with
  | nil => simp
  | cons v vs ih =>
    obtain ⟨out,tail⟩ := List.nodup_cons.mp hn
    rw [List.filter_cons]
    split
    · rw [List.map_cons, List.nodup_cons]
      refine ⟨?_, ih tail⟩
      intro m
      obtain ⟨u,mu,eq⟩ := List.mem_map.mp m
      have uv := inj u v eq
      subst u
      exact out (List.mem_filter.mp mu).1
    · exact ih tail

theorem forced (vs : List V) (is : List I) (bad : List B)
    (hit : V → I → Bool) (f : I → V → B) (d : Nat)
    (hn : vs.Nodup)
    (inj : ∀ i ∈ is, ∀ v u, f i v = f i u → v = u)
    (degree : ∀ v ∈ vs, d ≤ (is.filter (hit v)).length)
    (witness : ∀ i ∈ is, ∀ v ∈ vs, hit v i = true → f i v ∈ bad) :
    vs.length * d ≤ is.length * bad.length := by
  refine Nat.le_trans (many vs is hit d degree) ?_
  clear degree
  induction is with
  | nil => induction vs with
    | nil => simp [rows]
    | cons v vs ih => simpa [rows] using ih (List.nodup_cons.mp hn).2
  | cons i is ih =>
    have t := ih (fun j m => inj j (by simp [m]))
      (fun j m => witness j (by simp [m]))
    have hn' := distinct vs (fun v => hit v i) (f i) hn (inj i (by simp))
    have hsub : (vs.filter (fun v => hit v i)).map (f i) ⊆ bad := by
      intro b hb
      obtain ⟨v,hv,rfl⟩ := List.mem_map.mp hb
      obtain ⟨m,h⟩ := List.mem_filter.mp hv
      exact witness i (by simp) v m h
    have h := hn'.length_le_of_subset hsub
    rw [List.length_map] at h
    rw [peel, List.length_cons, Nat.add_mul, Nat.one_mul]
    omega

end Omissions
#print axioms Omissions.forced
