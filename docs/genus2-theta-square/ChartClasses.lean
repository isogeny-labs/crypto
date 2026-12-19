import ChartPoints

noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]

def pairSum (p q : Aff c) := abel c (some p) + abel c (some q)

omit [IsAlgClosed K] in
theorem pairSum_iff (p q r s : Aff c) (h : conjugate c p ≠ q) :
    pairSum c r s = pairSum c p q ↔ (r = p ∧ s = q) ∨ (r = q ∧ s = p) := by
  unfold pairSum
  constructor
  · intro e
    rcases uniquePair c _ _ _ _ (Outside.ne_zero c ((out_pair c p q).mpr h)) e with k|k
    · obtain rfl := Option.some.inj k
      exact Or.inl ⟨rfl,Option.some.inj (abel_injective c (add_left_cancel e))⟩
    · obtain rfl := Option.some.inj k
      rw [add_comm (abel c (some p))] at e
      exact Or.inr ⟨rfl,Option.some.inj (abel_injective c (add_left_cancel e))⟩
  · rintro (⟨rfl,rfl⟩ | ⟨rfl,rfl⟩)
    · rfl
    · exact add_comm _ _

omit [IsAlgClosed K] in
theorem Presents.eq_sum {d : Datum c} {p q r s : Aff c} (h : Presents c d p q)
    (k : Presents c d r s) : pairSum c r s = pairSum c p q := by
  apply (pairSum_iff c p q r s (Presents.ne c h)).mpr
  have a := Presents.same c h k
  have b := Presents.same c (Presents.swap c h) k
  have x := Presents.same c k h
  have y := Presents.same c (Presents.swap c k) h
  grind

def datumClass (d : Datum c) : Pic c :=
  pairSum c (find_pair c d).choose (find_pair c d).choose_spec.choose

theorem Presents.value {d : Datum c} {p q : Aff c} (h : Presents c d p q) :
    datumClass c d = pairSum c p q :=
  Presents.eq_sum c h (find_pair c d).choose_spec.choose_spec

theorem outside_datum (d : Datum c) : Outside c (datumClass c d) :=
  (out_pair c _ _).mpr (Presents.ne c (find_pair c d).choose_spec.choose_spec)

theorem datum_injective : Function.Injective (datumClass c) := by
  intro d e h
  obtain ⟨p,q,g⟩ := find_pair c d
  obtain ⟨r,s,k⟩ := find_pair c e
  rw [Presents.value c g,Presents.value c k] at h
  rcases (pairSum_iff c p q r s (Presents.ne c g)).mp h.symm with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
  · exact Presents.unique c g k
  · exact Presents.unique c g (Presents.swap c k)

def quadraticChart : Datum c ≃ {z // Outside c z} :=
  Equiv.ofBijective (fun d => ⟨datumClass c d,outside_datum c d⟩) (by
    constructor
    · exact fun _ _ e => datum_injective c (congrArg Subtype.val e)
    · rintro ⟨z,hz⟩
      obtain ⟨p,q,h,rfl⟩ := out_rep c hz
      obtain ⟨d,k⟩ := presents_exists c p q h
      exact ⟨d,Subtype.ext (Presents.value c k)⟩)

theorem chart_range (z : Pic c) : Outside c z ↔ ∃ d, datumClass c d = z := by
  constructor
  · intro h
    obtain ⟨d,e⟩ := (quadraticChart c).surjective ⟨z,h⟩
    exact ⟨d,congrArg Subtype.val e⟩
  · rintro ⟨d,rfl⟩
    exact outside_datum c d

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.quadraticChart
