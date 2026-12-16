import Bridge
import Endpoint

/-! From an arbitrary integral Prym matrix to minimality of the witness. -/
namespace ThetaMinimum
open ThetaWitness ThetaEndpoint

/-- All entries here are scaled by six. No individual column norm or
    common residue is assumed. The swapped rows encode forward descent. -/
structure Restriction (m : Mat) (k : Int) : Prop where
  lattice : integral m
  exchange : conjugate m = mm (sym 0 1) m
  gram : mm (mm (star m) (sym 2 (-1))) m = sym (72*k) (-36*k)
  plane : ∀ z, ∃ t, onAnti m z = anti t

def pack (v : Col) : Q := (3*v.x,v.z,3*v.y,v.w)
def columns (a b : Col) : Mat := (pack a,pack b,gal (pack a),gal (pack b))

private theorem unpack {v : Q} (h : entryOK v) :
    ∃ w : Col, v = pack w ∧ (w.x-w.z)%2 = 0 ∧
         (w.y-w.w)%2 = 0 ∧ (w.z-w.w)%3 = 0 := by
  obtain ⟨i,j,k,l⟩ := v
  simp only [entryOK,Bool.and_eq_true,beq_iff_eq] at h
  refine ⟨⟨i/3,k/3,j,l⟩,?_⟩
  refine ⟨Prod.ext (by change i = 3*(i/3); omega) (Prod.ext rfl (Prod.ext ?_ rfl)),?_,?_,?_⟩
  all_goals simp only [pack]; omega

private theorem exchanged {i j l n : Q}
    (h : conjugate (i,j,l,n) = mm (sym 0 1) (i,j,l,n)) : gal i = l ∧ gal j = n := by
  have e : ∀ x y : Q, addQ (mulQ (0,0,0,0) x) (mulQ (1,0,0,0) y) = y := by
    intro ⟨a,b,c,d⟩ ⟨t,u,v,w⟩
    simp [addQ,mulQ]
  have h1 := congrArg (fun m : Mat => m.1) h
  have h2 := congrArg (fun m : Mat => m.2.1) h
  simp only [conjugate,sym,mm,e] at h1 h2
  exact ⟨h1,h2⟩

/-- Read the two diagonal real terms and one full off-diagonal pairing. -/
theorem expandGram (a b : Col) :
    let m := columns a b
    let g := mm (mm (star m) (sym 2 (-1))) m
    g.1.1 = 18*norm p a ∧ g.2.2.2.1 = 18*norm p b ∧
    g.2.1.1 = 18*(a.x*b.x+a.z*b.z+p*(a.y*b.y+a.w*b.w)) ∧
    g.2.1.2.2.1 = 18*alternating a b := by
  simp only [columns,pack,mm,star,sym,gal,bar,addQ,mulQ,norm,alternating]
  refine ⟨?_,?_,?_,?_⟩ <;> grind

private theorem diagonalResidue (a b : Col) :
    let m := columns a b
    let t := onAnti m (1,0)
    let w := onAnti m (0,1)
    t.1.2.1 = residue (2*(a.x-b.x+7*(a.y-b.y))) ∧
    t.2.2.1 = residue (2*(a.x-b.x+7*(a.y-b.y))) ∧
    w.1.2.2 = residue (2*(a.x-b.x-7*(a.y-b.y))) ∧
    w.2.2.2 = residue (2*(a.x-b.x-7*(a.y-b.y))) := by
  simp [onAnti,columns,pack,addQ,mulQ,gal,onLift]
  all_goals refine ⟨?_,?_⟩ <;> congr 1 <;> omega

theorem commonResidue (a b : Col)
    (h : ∀ z, ∃ t, onAnti (columns a b) z = anti t) :
    (a.x-b.x)%3 = 0 ∧ (a.y-b.y)%3 = 0 := by
  obtain ⟨x,hx⟩ := h (1,0)
  obtain ⟨y,hy⟩ := h (0,1)
  have eq := diagonalResidue a b
  dsimp only at eq
  rw [hx,hy] at eq
  obtain ⟨a1,a2,b1,b2⟩ := eq
  have nz : ∀ i j : Fin 3, i=j → -i=j → j=0 := by decide
  have r1 := nz x.1 _ a1 a2
  have r2 := nz y.2 _ b1 b2
  have u := congrArg Fin.val r1
  have v := congrArg Fin.val r2
  simp only [residue,Fin.val_zero] at u v
  omega

/-- From actual B-Gram, descent and plane tests to the earlier lower bound. -/
theorem restrictionBound {m : Mat} {k : Int} (h : Restriction m k)
    (pos : 0 < k) : p+1 ≤ k := by
  obtain ⟨i,j,l,n⟩ := m
  obtain ⟨ok,ex,gram,plane⟩ := h
  obtain ⟨rfl,rfl⟩ := exchanged ex
  simp only [integral,Bool.and_eq_true] at ok
  obtain ⟨a,rfl,ax,ay,az⟩ := unpack ok.1.1.1
  obtain ⟨b,rfl,bx,by',bz⟩ := unpack ok.1.1.2
  have eq := expandGram a b
  dsimp only at eq
  change mm (mm (star (columns a b)) (sym 2 (-1))) (columns a b) = _ at gram
  rw [gram] at eq
  simp only [sym] at eq
  refine lowerBound (by decide : 0 < p) (by decide) pos
    (a:=a) (b:=b) ⟨?_,ax,ay,az⟩ ⟨?_,bx,by',bz⟩ ?_ ?_ (commonResidue a b plane).2
  all_goals omega

/-- The forward restriction on the Prym may be taken after adjunction
    for a map in the opposite direction. This hypothesis imposes no
    lower bound and requires no chosen ordinary numerator. -/
def Restricts {dir : Fin 3} {X Y M L P U : Type} (h : Covers dir X Y M L P U) :=
  ∀ (k : Int) (f : M), 0 < k → h.pullTarget f = h.scaleP k h.lambda →
    ∃ m : Mat, Restriction m k

/-- For either direction, a map at the indicated multiplier and the
    lower bound for every competing positive multiplier. -/
theorem minimum {dir : Fin 3} {X Y M L P U : Type}
    (h : Covers dir X Y M L P U) (hd : dir ≠ 0) (r : Restricts h) :
    (∃ f : M, h.pullTarget f = h.scaleP 1638609504 h.lambda) ∧
    ∀ (k : Int) (f : M), 0 < k → h.pullTarget f = h.scaleP k h.lambda →
      1638609504 ≤ k := by
  constructor
  · obtain ⟨f,eq,_⟩ := polarizedDescent h hd
    exact ⟨f,eq⟩
  · intro k f pos scale
    obtain ⟨m,hm⟩ := r k f pos scale
    exact restrictionBound hm pos

/-- The restriction assumptions on the lower-bound side hold for the
    computed forward matrix. -/
theorem witnessRestriction : Restriction forward 1638609504 := by
  refine ⟨pryms.1,pryms.2.2.1,weights.1,?_⟩
  intro z
  exact ⟨prym 1 z,antiAction 1 (by decide) z⟩

/-- Sharpness for the integral matrix problem, with no cover hypotheses. -/
theorem matrixMinimum :
    (∃ m : Mat, Restriction m 1638609504) ∧
    ∀ k : Int, 0 < k → (∃ m, Restriction m k) → 1638609504 ≤ k := by
  refine ⟨⟨forward,witnessRestriction⟩,?_⟩
  rintro k pos ⟨m,hm⟩
  exact restrictionBound hm pos

#print axioms expandGram
#print axioms commonResidue
#print axioms restrictionBound
#print axioms minimum
#print axioms witnessRestriction
#print axioms matrixMinimum

end ThetaMinimum
