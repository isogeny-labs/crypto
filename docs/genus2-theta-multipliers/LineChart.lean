import LineClass

/-! Relate the two affine charts of the cubic to cofinite neighborhoods.
    Shrinking around a point may remove its negative but must retain the point. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

def side : Point a b → Bool
  | .origin => true
  | .aff .. => false

def curve (P : Point a b) : Patch k (Point a b) Bool where
  dom := onPatch (side P)
  coord := entry (side P)

theorem here (P : Point a b) : (curve P).dom P := by cases P <;> exact True.intro

def Often (U : Point a b → Prop) : Prop :=
  Generic a b (fun x y => U (point a b x y))

theorem oftenAll (h : ∀ P, U P) : Often U := Generic.all fun _ _ _ => h _

theorem separate (e : P ≠ Q) (d : (curve P).dom Q) :
    ∃ j, (curve P).coord j P ≠ (curve P).coord j Q := by
  cases P with
  | origin =>
    cases Q with
    | origin => exact (e rfl).elim
    | aff x y h => exact ⟨true,Ne.symm (fun r => d (Field.inv_eq_zero_iff.mp r))⟩
  | aff u v h =>
    cases Q with
    | origin => exact False.elim d
    | aff x y g =>
      by_cases p : u = x
      · exact ⟨true,show v ≠ y from fun t => e (by subst x; subst y; rfl)⟩
      exact ⟨false,p⟩

theorem avoid (P Q : Point a b) : Atlas.Near (curve P) P (fun z => z = Q → P = Q) := by
  by_cases e : P = Q
  · exact (neighborhood (here P)).mono fun _ _ _ => e
  by_cases d : (curve P).dom Q
  · obtain ⟨j,u⟩ := separate e d
    have p := ((Atlas.Poly.var (c:=curve P) j).add
      (.const (-((curve P).coord j Q)))).frac (here P)
    refine (p.nonzero (by grind)).mono ?_
    rintro _ n rfl
    exact False.elim (n (by grind))
  refine (neighborhood (here P)).mono ?_
  rintro _ h rfl
  exact (d h).elim

theorem avoidList (P : Point a b) (s : List (Point a b)) :
    Atlas.Near (curve P) P (fun z => z ∈ s → P = z) := by
  induction s with
  | nil => exact (neighborhood (here P)).mono fun _ _ h => (List.not_mem_nil h).elim
  | cons Q t ih =>
    apply ((avoid P Q).both ih).mono
    intro z h hz
    rcases List.mem_cons.mp hz with rfl|l
    · exact h.1 rfl
    exact h.2 l

theorem shrink (H : Closed k) (h : Often U) (t : U P) : Atlas.Near (curve P) P U := by
  obtain ⟨s,l⟩ := h
  let root (x : k) := (H.square (poly a b x)).choose
  let plus := fun x => point a b x (root x)
  let minus := fun x => point a b x (-(root x))
  apply (avoidList P (.origin :: (s.map plus ++ s.map minus))).mono
  intro z hz
  suffices z ∈ (.origin :: (s.map plus ++ s.map minus)) ∨ U z by
    exact this.elim (fun h => hz h ▸ t) id
  cases z with
  | origin => exact .inl (by simp)
  | aff x y e =>
    by_cases m : x ∈ s
    · left
      have p : root x * root x = poly a b x := (H.square _).choose_spec
      rcases signs e p with g|g
      · have hx : plus x = .aff x y e := by unfold plus; rw [← g,point_eq e]
        exact List.mem_cons_of_mem _ (List.mem_append_left _ (List.mem_map.mpr ⟨_,m,hx⟩))
      have hx : minus x = .aff x y e := by unfold minus; rw [← g,point_eq e]
      exact List.mem_cons_of_mem _ (List.mem_append_right _ (List.mem_map.mpr ⟨_,m,hx⟩))
    have u := l x m y e
    change U (point a b x y) at u
    rw [point_eq e] at u
    exact .inr u

def evalAt (P : Point a b) (l : k → k → k) (Q : Point a b) :=
  l ((curve P).coord false Q) ((curve P).coord true Q)

theorem centerEval (P : Point a b) (l : k → k → k) : evalAt P l P = valueAt P l := by
  cases P <;> rfl

theorem evalAff (P : Point a b) (l : k → k → k) (e : y*y = poly a b x) :
    evalAt P l (point a b x y) = localChart P l x y := by
  rw [point_eq e]
  cases P <;> rfl

theorem toChart (P : Point a b) (w : PlanePoly l) : Atlas.Poly (curve P) (evalAt P l) := by
  induction w with
  | const c => exact .const c
  | left => exact .var false
  | right => exact .var true
  | sum _ _ u v => exact u.add v
  | times _ _ u v => exact u.mul v

#print axioms here
#print axioms oftenAll
#print axioms separate
#print axioms avoid
#print axioms avoidList
#print axioms shrink
#print axioms centerEval
#print axioms evalAff
#print axioms toChart
end
end ThetaSections.Line
