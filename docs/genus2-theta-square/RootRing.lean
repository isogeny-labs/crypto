import DoubleCover

noncomputable section
open Filter
namespace ThetaSquare.Affine
variable {K X Y : Type} [Field K]

def rootCoords (A : Coord K X) (π : Y → X) (r : Y → K) : Option A → Y → K
  | none => r
  | some b => fun y => b.val (π y)

def rootRing (A : Coord K X) (π : Y → X) (r : Y → K) : Coord K Y :=
  generated (rootCoords A π r)

variable {A : Coord K X} {π : Y → X} {r : Y → K} {x : X}

theorem root_regular (A : Coord K X) (π : Y → X) (r : Y → K) (y : Y) :
    Loc (rootRing A π r) y r :=
  global (coord_mem (rootCoords A π r) none)

theorem forget_regular (A : Coord K X) (π : Y → X) (r : Y → K) (y : Y) :
    RegularAt (rootRing A π r) A π y :=
  fun b hb => global (coord_mem (rootCoords A π r) (some ⟨b,hb⟩))

theorem root_split {a b : X → K} (ha : Loc A x a) (hb : Loc A x b)
    (rel : ∀ y, r y ^ 2 = a (π y) + r y * b (π y))
    (h : ∀ᶠ z in around A x, TwoRoots π r z) :
    SplitAt A (rootRing A π r) π r x := by
  refine ⟨h,?_⟩
  intro f hf
  induction hf using Algebra.adjoin_induction with
  | mem u e =>
    obtain ⟨i,rfl⟩ := e
    cases i with
    | none => exact ⟨_,_,const A x 0,const A x 1,by simp [rootCoords]⟩
    | some b => exact ⟨_,_,global b.property,const A x 0,by simp [rootCoords]⟩
  | algebraMap k =>
    exact ⟨_,_,const A x k,const A x 0,fun _ => by simp⟩
  | add u v _ _ h k =>
    obtain ⟨p,q,hp,hq,e⟩ := h
    obtain ⟨t,w,ht,hw,g⟩ := k
    exact ⟨_,_,hp.add ht,hq.add hw,fun y => by rw [Pi.add_apply,e,g]; ring⟩
  | mul u v _ _ h k =>
    obtain ⟨p,q,hp,hq,e⟩ := h
    obtain ⟨t,w,ht,hw,g⟩ := k
    refine ⟨_,_,(hp.mul ht).add (ha.mul (hq.mul hw)),
      ((hp.mul hw).add (hq.mul ht)).add (hb.mul (hq.mul hw)),fun y => ?_⟩
    rw [Pi.mul_apply,e,g]
    linear_combination q (π y) * w (π y) * rel y

end ThetaSquare.Affine
