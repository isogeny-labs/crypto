import RootRing
import Transitions

noncomputable section
open Filter ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T U : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
variable {A : Coord K T} {x : T} {F : T → Pic c}

theorem regular_constant (A : Coord K T) (x : T) (z : Pic c) :
    RegularJ c A x (fun _ => z) := by
  obtain ⟨b,h⟩ := move_finite c (Set.finite_singleton z)
  exact ⟨b,fun _ => readChart c (z+b),(datum_regular c).mp (regular_const _ _ _ _),
    Eventually.of_forall fun _ => read_value c (h z rfl)⟩

theorem RegularJ.point {p : T → Aff c} (h : RegularJ c A x F)
    (r : RegFinite c A x p) : RegularJ c A x (fun z => F z + addr c (p z)) := by
  obtain ⟨b,e⟩ := move_finite c ((Set.finite_singleton (F x + addr c (p x))).insert (F x))
  have a := h.chart c b (e _ (by simp))
  have g := a.add_point c r (by rw [add_right_comm]; exact e _ (by simp))
  exact ⟨b,g.change c (Eventually.of_forall fun _ => add_right_comm _ _ _)⟩

theorem regular_addr {p : T → Aff c} (r : RegFinite c A x p) :
    RegularJ c A x (fun z => addr c (p z)) := by
  simpa only [zero_add] using (regular_constant c A x 0).point c r

variable {B : Coord K U} {π : U → T} {r : U → K} {y : U}

theorem InChart.descend (s : SplitAt A B π r (π y))
    (g : InChart c B y (fun v => F (π v))) : InChart c A (π y) F := by
  have out := s.near (p := fun t => Outside c (F t))
    ((g.near c).mono fun _ h => h.out c)
  refine ⟨fun z => readChart c (F z),?_,out.mono fun _ h => read_value c h⟩
  rw [← datum_regular,datumRing,regular_iff]
  intro i
  exact s.descend (((datum_regular c).mpr (g.reg c)) _ (coord_mem _ i))

theorem RegularJ.descend (s : SplitAt A B π r (π y))
    (g : RegularJ c B y (fun v => F (π v))) : RegularJ c A (π y) F := by
  obtain ⟨a,h⟩ := g
  exact ⟨a,InChart.descend c (F := fun z => F z + a) s h⟩

end ThetaSquare.Quintic
