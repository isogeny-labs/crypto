import FrameOrbit

/-! Interpolation on an orbit. The coefficients on the source are regular
    and constant on fibers. No target regularity is inferred here. -/
namespace ThetaSections
open Lean.Grind ThetaWitness.OrdinaryModel.Cubic
noncomputable section
variable {k : Type} [Field k] {n : Nat}
open Atlas
variable {X I J : Type} {C : J → Patch k X I} {q : X → X}
  {s : X → k} {W U V : X → Prop}
variable (a : Compatible C) (r : Sheets (space C) q n)
  (ow : (space C).opened W) (rs : (space C).reg W s)

def Sheets.coeffs (r : Sheets (space C) q n) (s g : X → k) (x : X) :=
  solveNodes (fun i => s (r.shift i x)) (fun i => g (r.shift i x))

include r in
theorem Sheets.evaluate (g : X → k) {x : X} (h : Region q W s (q x)) (y : X) (e : q y = q x) :
    value (r.coeffs s g x).1 (r.coeffs s g x).2 (s y) = g y := by
  obtain ⟨i,rfl⟩ := r.all x y e
  exact interpolate _ (r.separate h) _ i

include r in
theorem Sheets.unique {x : X} (h : Region q W s (q x))
    (b d : k) (u v : Fin n → k)
    (same : ∀ y, q y = q x → value b u (s y) = value d v (s y)) : b = d ∧ u = v :=
  powerUnique _ (r.separate h) _ _ _ _ fun i => same _ (r.same i x)

include r in
theorem Sheets.invariant (g : X → k) {x : X} (h : Region q W s (q x)) (y : X) (e : q y = q x) :
    r.coeffs s g y = r.coeffs s g x := by
  have t : Region q W s (q y) := e.symm ▸ h
  have eq := r.unique h (r.coeffs s g y).1 (r.coeffs s g x).1
    (r.coeffs s g y).2 (r.coeffs s g x).2 fun z hz =>
      (r.evaluate g t z (hz.trans e.symm)).trans (r.evaluate g h z hz).symm
  exact Prod.ext eq.1 eq.2

include a r ow rs in
theorem coeffRegular (rq : Regular (space C) (space C) q)
    (v : (space C).opened V) (good : ∀ y, V y → Region q W s y)
    (u : (space C).opened U) (inc : ∀ y, V y → U y)
    {g : X → k} (reg : (space C).reg (pre q U) g) :
    (space C).reg (pre q V) (fun x => (r.coeffs s g x).1) ∧
    ∀ i, (space C).reg (pre q V) (fun x => (r.coeffs s g x).2 i) := by
  have localCoeff (x : X) (h : V (q x)) :
      ∃ j, Near (C j) x (pre q V) ∧
        Frac (C j) x (fun z => (r.coeffs s g z).1) ∧
        ∀ i, Frac (C j) x (fun z => (r.coeffs s g z).2 i) := by
    obtain ⟨j,w,p,b,l⟩ := rq.cont V v x h
    have f := good _ h
    refine ⟨j,⟨w,p,b,l⟩,solveReg b.1
      (fun z i => s (r.shift i z)) (fun z i => g (r.shift i z)) (r.separate f) ?_ ?_⟩
    · exact fun i => (onChart a b.1 ((r.reg i).pull _ ow _ rs)
        (show W (r.shift i x) from f.1 _ (r.same i x))).2
    intro i
    have t : U (q (r.shift i x)) := by rw [r.same]; exact inc _ h
    exact (onChart a b.1 ((r.reg i).pull _ (rq.cont U u) _ reg) t).2
  constructor
  · intro x h
    obtain ⟨j,w,p,_⟩ := localCoeff x h
    exact asSection w p
  intro i x h
  obtain ⟨j,w,_,p⟩ := localCoeff x h
  exact asSection w (p i)

/-- Only scalar descent in arbitrarily small neighborhoods of one
    target point. The input open is measured on the source. -/
def ScalarAt (A : Space k X) (q : X → X) (y : X) : Prop :=
  ∀ U, A.opened (pre q U) → U y → ∃ V, A.opened V ∧ V y ∧
    (∀ z, V z → U z) ∧ ∀ g, A.reg (pre q V) (g ∘ q) → A.reg V g

theorem FiniteCover.scalar {A : Space k X} (p : FiniteCover A q) (y : X) :
    ScalarAt A q y := by
  intro U h t
  have op := p.quotient U h
  exact ⟨U,op,t,fun _ h => h,p.descend op⟩

include a r ow rs in
theorem fromScalar (rq : Regular (space C) (space C) q)
    (onto : ∀ y, ∃ x, q x = y)
    (v : (space C).opened V) (good : ∀ y, V y → Region q W s y)
    (down : ∀ g, (space C).reg (pre q V) (g ∘ q) → (space C).reg V g) :
    ∃ b : Frame (space C) q V, b.n = n := by
  let pick := fun y => (onto y).choose
  have sec (y) : q (pick y) = y := (onto y).choose_spec
  refine ⟨⟨n,fun x => powers n (s x),?_,?_⟩,rfl⟩
  · intro y h b d u t same
    have e := sec y
    exact r.unique (x:=pick y) (s:=s) (W:=W) (by rw [e]; exact good _ h)
      b d u t fun x p => same x (p.trans e)
  intro U u inc g reg
  let b := fun y => r.coeffs s g (pick y)
  have e (x : X) (h : V (q x)) : b (q x) = r.coeffs s g x :=
    r.invariant _ (good _ h) _ (sec _)
  have m := coeffRegular a r ow rs rq v good u inc reg
  have op := rq.cont V v
  refine ⟨fun y => (b y).1,fun y => (b y).2,down _ ?_,fun i => down _ ?_,?_⟩
  · apply (space C).glue op
    exact fun x h => ⟨_,_,op,h,fun _ h => h,m.1,fun z l => congrArg Prod.fst (e z l)⟩
  · apply (space C).glue op
    exact fun x h => ⟨_,_,op,h,fun _ h => h,m.2 i,fun z l => congrFun (congrArg Prod.snd (e z l)) i⟩
  intro x h
  change g x = value (b (q x)).1 (b (q x)).2 (s x)
  rw [e x h]
  exact (r.evaluate g (good _ h) x rfl).symm

include a r ow rs in
theorem basisFromScalar (rq : Regular (space C) (space C) q)
    (onto : ∀ y, ∃ x, q x = y) {y : X} (h : Region q W s y)
    (down : ScalarAt (space C) q y) : BasisAt (space C) q y := by
  intro U u t
  have reg := regionOpen a r ow rs
  let L := fun z => U z ∧ Region q W s z
  have op : (space C).opened (pre q L) := by
    intro x hx
    obtain ⟨j,w,p,b,l⟩ := u x hx.1
    obtain ⟨i,w',p',b',l'⟩ := reg x hx.2
    have m : Near (C j) x (pre q U) := ⟨w,p,b,l⟩
    exact ⟨j,m.both ((a.change x j i b.1 b'.1).near ⟨w',p',b',l'⟩)⟩
  obtain ⟨V,v,z,inc,d⟩ := down L op ⟨t,h⟩
  obtain ⟨b,_⟩ := fromScalar a r ow rs rq onto v (fun x f => (inc x f).2) d
  exact ⟨V,v,z,fun x f => (inc x f).1,⟨b⟩⟩

#print axioms Sheets.coeffs
#print axioms Sheets.evaluate
#print axioms Sheets.unique
#print axioms Sheets.invariant
#print axioms coeffRegular
#print axioms ScalarAt
#print axioms FiniteCover.scalar
#print axioms fromScalar
#print axioms basisFromScalar
end
end ThetaSections
