import Restriction
import TargetCounts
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
  have e : ∀ x y : Q, addQ (mulAt p (0,0,0,0) x) (mulAt p (1,0,0,0) y) = y := by
    intro ⟨a,b,c,d⟩ ⟨t,u,v,w⟩
    simp [addQ,mulAt]
  have h1 := congrArg (fun m : Mat => m.1) h
  have h2 := congrArg (fun m : Mat => m.2.1) h
  simp only [conjugate,sym,mm,mmAt,e] at h1 h2
  exact ⟨h1,h2⟩

/-- Read the two diagonal real terms and one full off-diagonal pairing. -/
theorem expandGram (a b : Col) :
    let m := columns a b
    let g := mm (mm (star m) (sym 2 (-1))) m
    g.1.1 = 18*norm p a ∧ g.2.2.2.1 = 18*norm p b ∧
    g.2.1.1 = 18*(a.x*b.x+a.z*b.z+p*(a.y*b.y+a.w*b.w)) ∧
    g.2.1.2.2.1 = 18*alternating a b := by
  simp only [columns,pack,mm,mmAt,star,sym,gal,bar,addQ,mulAt,norm,alternating]
  refine ⟨?_,?_,?_,?_⟩ <;> grind

private theorem diagonalResidue (a b : Col) :
    let m := columns a b
    let t := onAnti m (1,0)
    let w := onAnti m (0,1)
    t.1.2.1 = residue (2*(a.x-b.x+7*(a.y-b.y))) ∧
    t.2.2.1 = residue (2*(a.x-b.x+7*(a.y-b.y))) ∧
    w.1.2.2 = residue (2*(a.x-b.x-7*(a.y-b.y))) ∧
    w.2.2.2 = residue (2*(a.x-b.x-7*(a.y-b.y))) := by
  simp [onAnti,columns,pack,addQ,negQ,gal,onLift]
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


/-- A family of false positives for the column equations if the
    intersection is omitted. The characteristic is denoted by r. -/
theorem omittedIntersection (h t r : Int) (field : r = 3*h^2-t^2)
    (mh : h%3 = 0) (mt : t%3 = 1) (small : t^2 < h^2) :
    let a : Col := ⟨2*h,0,2*h,0⟩
    let b : Col := ⟨t-h,1,-t-h,-1⟩
    let k := 2*h^2
    0 < k ∧ k < r ∧ Below r k a ∧ Below r k b ∧
      a.x*b.x+a.z*b.z+r*(a.y*b.y+a.w*b.w) = -2*k ∧
      alternating a b = 0 ∧ (a.y-b.y)%3 ≠ 0 := by
  have := Int.sq_nonneg t
  dsimp only
  refine ⟨by omega,by omega,⟨?_,?_,?_,?_⟩,⟨?_,?_,?_,?_⟩,?_,?_,?_⟩
  all_goals try simp only [norm,alternating]
  all_goals first | omega | grind

/-- At r=23 the plus lift is again 7. Both cases use the same onAnti
    computation because multiplication by the scalar -1 is independent
    of the characteristic. -/
theorem rejected23 :
    let a : Col := ⟨6,0,6,0⟩
    let b : Col := ⟨-5,1,-1,-1⟩
    let m := columns a b
    (7*7+23)%9 = 0 ∧ 18 < (23 : Int) ∧ Below 23 18 a ∧ Below 23 18 b ∧
      a.x*b.x+a.z*b.z+23*(a.y*b.y+a.w*b.w) = -36 ∧ alternating a b = 0 ∧
      integral m ∧ conjugate m = mmAt 23 (sym 0 1) m ∧
      mmAt 23 (mmAt 23 (star m) (sym 2 (-1))) m = sym (72*18) (-36*18) ∧
      (∀ i j : Fin 3, let y := onAnti m (i,j); y = anti y.1.2 ↔ i = 0) ∧
      onAnti m (1,0) = ((true,2,2),(true,2,1)) ∧
      ¬ (∀ z, ∃ w, onAnti m z = anti w) := by
  dsimp only
  have u := omittedIntersection 3 (-2) 23 (by decide) (by decide) (by decide) (by decide)
  dsimp only at u
  refine ⟨rfl,by decide,u.2.2.1,u.2.2.2.1,u.2.2.2.2.1,u.2.2.2.2.2.1,rfl,rfl,rfl,by decide +kernel,rfl,?_⟩
  intro test
  exact u.2.2.2.2.2.2 (commonResidue _ _ test).2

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

/-- A forward geometric presentation names the given map and its adjoint.
    It does not mention a multiplier or any of the four matrix tests. -/
def Presented {d e : Fin 3} {K H : Triple → Plane → Prop}
    (s : DeckData d K) (t : DeckData e H)
    (F : s.geom.Z → t.geom.Z) (G : t.geom.Z → s.geom.Z) : Prop :=
  ∃ m : Mat, ∃ b : ThetaIntersection.Separated s t, ∃ g : ThetaIntersection.Geometry b m,
    b.map = F ∧ g.dual = G

theorem fromPresentation {d e : Fin 3} {K H : Triple → Plane → Prop}
    {s : DeckData d K} {t : DeckData e H} {F : s.geom.Z → t.geom.Z}
    {G : t.geom.Z → s.geom.Z} {k : Int} (hs : d = 1) (ht : e = 2) (hk : 0 < k)
    (p : Presented s t F G) (scale : ∀ z, G (F z) = k • z) :
    ∃ m : Mat, Restriction m k := by
  obtain ⟨m,h,g,rfl,rfl⟩ := p
  exact ⟨m,ThetaIntersection.matrixLattice g.transport,ThetaIntersection.rowExchange g hs ht,
    ThetaIntersection.weightedGram g hk scale,ThetaIntersection.preserves g.transport (by rw [hs]; decide)⟩

/-- The comparison data belong to the fixed pair of objects. In reverse
    order the two adjunction relations agree after relabelling. -/
structure Restricts {dir : Fin 3} {P : Type} (h : Covers dir P) where
  characteristic : Lean.Grind.IsCharP h.models.k p.toNat
  identified : ∀ y, ∃ x, h.ambient.ident x = y
  direct : dir = 1 →
    (∀ z, h.ambient.rows.align.ident (h.polar.ell.back z) = z) ∧
    ThetaIntersection.EllipticLaws h.polar.ell ∧ h.rightKer.geom.ReflectionTrace
  reverse : dir = 2 →
    ThetaIntersection.CountInput h.leftKer.geom h.rightKer.geom ∧
    ∃ c : ThetaIntersection.Alignment h.rightKer h.leftKer, ∃ a : ThetaIntersection.Polar c,
      (∀ z, c.ident (a.back z) = z) ∧
      (∀ z, h.leftKer.ar.pi (c.ident z) = c.ident (h.rightKer.ar.pi z)) ∧
      ThetaIntersection.EllipticLaws a ∧
      ∀ {F G}, h.polar.ell.law.rel .W .Z F G → a.law.rel .Z .W F G

theorem reverseMap {dir : Fin 3} {P : Type} {h : Covers dir P}
    (identified : ∀ y, ∃ x, h.ambient.ident x = y)
    {c : ThetaIntersection.Alignment h.rightKer h.leftKer} (pol : ThetaIntersection.Polar c)
    (counts : ThetaIntersection.CountInput h.leftKer.geom h.rightKer.geom)
    {k : Int} (pos : 0 < k) (f : Hom h.models)
    (scale : ∀ z, f.dual (f.point z) = k • z) :
    (∀ z, f.point (f.dual z) = k • z) ∧
    (∀ z, h.leftKer.ar.F (f.dual z) = f.dual (h.rightKer.ar.F z)) := by
  have ker (x) (zero : f.point x = 0) : k • x = 0 := by
    rw [← scale,zero,ThetaCover.Diagram.mapZero
      (h.polar.ell.law.additive (h.polar.ell.law.swap f.adjoint))]
  have undo (y) : h.ambient.ident (h.polar.back y) = y := by
    obtain ⟨x,rfl⟩ := identified y
    rw [h.polar.undo x]
  have onto := counts.onto (a:=h.polar.back) (b:=c.ident) (c:=h.ambient.ident) (d:=pol.back)
    (h.polar.ell.law.additive (h.polar.ell.law.swap h.polar.identify))
    c.add h.ambient.add (pol.law.additive (pol.law.swap pol.identify))
    undo pol.undo f.add pos ker
  constructor
  · intro z
    obtain ⟨x,rfl⟩ := onto z
    rw [scale,mapCoeff f.add]
  · intro z
    obtain ⟨x,rfl⟩ := onto z
    rw [f.equiv,scale,scale,mapCoeff h.leftKer.ar.fAdd]

/-- Extract the restriction from the very same competing map. In the
    reverse direction, transport the full equation by surjectivity. -/
theorem competing {dir : Fin 3} {P : Type} {h : Covers dir P}
    (r : Restricts h) (hd : dir ≠ 0) (k : Int) (f : Hom h.models)
    (pos : 0 < k) (eq : h.pullTarget f = h.scaleP k h.lambda) :
    ∃ m : Mat, Restriction m k := by
  have scale : ∀ z, f.dual (f.point z) = k • z := by
    intro z
    rw [← h.pull,eq,h.principal]
  letI := r.characteristic
  have cases3 : dir = 1 ∨ dir = 2 := by omega
  rcases cases3 with a | b
  · obtain ⟨redo,law,tr⟩ := r.direct a
    let data := h.polar.forwardComparison r.identified redo law tr
    exact fromPresentation a (by rw [a]; decide) pos
      (data.present h.models.k f.adjoint f.equiv) scale
  · obtain ⟨counts,c,pol,redo,equiv,law,agree⟩ := r.reverse b
    let data := h.polar.reverseComparison r.identified (pol:=pol) redo equiv law
    obtain ⟨dualScale,rat⟩ := reverseMap (h:=h) r.identified pol counts pos f scale
    have adj := agree (h.polar.ell.law.swap f.adjoint)
    exact fromPresentation (by rw [b]; decide) b pos (data.present h.models.k adj rat) dualScale

/-- For either direction, a map at the indicated multiplier and the
    lower bound for every competing positive multiplier. -/
theorem minimum {dir : Fin 3} {P : Type}
    (h : Covers dir P) (hd : dir ≠ 0) (r : Restricts h) :
    (∃ f : Hom h.models, h.pullTarget f = h.scaleP 1638609504 h.lambda) ∧
    ∀ (k : Int) (f : Hom h.models), 0 < k → h.pullTarget f = h.scaleP k h.lambda →
      1638609504 ≤ k := by
  constructor
  · obtain ⟨f,eq,_⟩ := polarizedDescent h hd
    exact ⟨f,eq⟩
  · intro k f pos scale
    obtain ⟨m,hm⟩ := competing r hd k f pos scale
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
#print axioms omittedIntersection
#print axioms rejected23
#print axioms restrictionBound
#print axioms fromPresentation
#print axioms reverseMap
#print axioms competing
#print axioms minimum
#print axioms witnessRestriction
#print axioms matrixMinimum

end ThetaMinimum
