import Std

/-! Arithmetic of the integral Prym columns at the lower endpoint. -/
namespace ThetaEndpoint

structure Col where
  x : Int
  y : Int
  z : Int
  w : Int
  deriving DecidableEq

def norm (p : Int) (a : Col) := a.x^2 + a.z^2 + p * (a.y^2 + a.w^2)

structure Entry (p : Int) (a : Col) : Prop where
  length : norm p a = 4 * (p+1)
  twoX : (a.x-a.z)%2 = 0
  twoY : (a.y-a.w)%2 = 0
  three : (a.z-a.w)%3 = 0

/-- The polar form is recovered by expanding the length of the third column. -/
structure Triple (p : Int) (a b c : Col) : Prop where
  first : Entry p a
  second : Entry p b
  third : Entry p c
  sx : a.x+b.x+c.x = 0
  sy : a.y+b.y+c.y = 0
  sz : a.z+b.z+c.z = 0
  sw : a.w+b.w+c.w = 0
  shared : (a.y-b.y)%3 = 0

variable {p : Int} {a b c : Col}

theorem rotate (t : Triple p a b c) : Triple p b c a := by
  obtain ⟨ha,hb,hc,x,y,z,w,r⟩ := t
  exact ⟨hb,hc,ha,by omega,by omega,by omega,by omega,by omega⟩

theorem small (hp : 11 ≤ p) (h : Entry p a) : a.y^2 + a.w^2 ≤ 4 := by
  have hn := h.length
  unfold norm at hn
  have := Int.sq_nonneg a.x
  have := Int.sq_nonneg a.z
  by_cases e : 5 ≤ a.y^2 + a.w^2
  · have := Int.mul_le_mul_of_nonneg_left e (show 0 ≤ p by omega)
    omega
  · omega

private theorem box {x : Int} (h : x^2 ≤ 4) : -2 ≤ x ∧ x ≤ 2 := by
  have := Int.sq_nonneg (x-2)
  have := Int.sq_nonneg (x+2)
  grind

theorem window (hp : 11 ≤ p) (h : Entry p a) :
    -2 ≤ a.y ∧ a.y ≤ 2 ∧ -2 ≤ a.w ∧ a.w ≤ 2 := by
  have := small hp h
  have := Int.sq_nonneg a.y
  have := Int.sq_nonneg a.w
  exact ⟨(box (x:=a.y) (by omega)).1,(box (x:=a.y) (by omega)).2,box (by omega)⟩

private theorem threeSquare (x : Int) (h : x^2 % 3 = 0) : x % 3 = 0 := by
  have hx : x = 3 * (x / 3) + x % 3 := by omega
  have e : x^2 = 3 * (3*(x/3)^2 + 2*(x/3)*(x%3)) + (x%3)^2 := by grind
  have : x%3 = 0 ∨ x%3 = 1 ∨ x%3 = 2 := by omega
  rcases this with h0 | h1 | h2
  · exact h0
  · rw [h1] at e; omega
  · rw [h2] at e; omega

/-- The determinant of a real pair would have square 12 times a square. -/
theorem detImpossible (d k : Int) (pos : 0 < k) (h : d^2 = 12*k^2) : False := by
  have hd := threeSquare d (by omega)
  have hd' : d = 3*(d/3) := by omega
  have e : 3*(d/3)^2 = 4*k^2 := by grind
  have hk := threeSquare k (by omega)
  have hk' : k = 3*(k/3) := by omega
  exact detImpossible (d/3) (k/3) (by omega) (by grind)
termination_by k.toNat
decreasing_by omega

theorem realImpossible (hp : 11 ≤ p) (t : Triple p a b c)
    (ha : a.y = 0 ∧ a.w = 0) (hb : b.y = 0 ∧ b.w = 0)
    (hc : c.y = 0 ∧ c.w = 0) : False := by
  have na := t.first.length
  have nb := t.second.length
  have nc := t.third.length
  have cx : c.x = -(a.x+b.x) := by have := t.sx; omega
  have cz : c.z = -(a.z+b.z) := by have := t.sz; omega
  simp [norm, ha.1,ha.2,hb.1,hb.2,hc.1,hc.2,cx,cz] at na nb nc
  have dot : a.x*b.x+a.z*b.z = -2*(p+1) := by grind
  apply detImpossible (a.x*b.z-a.z*b.x) (p+1) (by omega)
  calc
    _ = (a.x^2+a.z^2)*(b.x^2+b.z^2) - (a.x*b.x+a.z*b.z)^2 := by grind
    _ = _ := by rw [na,nb,dot]; grind

theorem realBox (h : Entry p a) (e : a.y^2+a.w^2 = 4) :
    a.x^2+a.z^2 = 4 ∧ (-2 ≤ a.x ∧ a.x ≤ 2) ∧ (-2 ≤ a.z ∧ a.z ≤ 2) := by
  have n := h.length
  unfold norm at n
  rw [e] at n
  have := Int.sq_nonneg a.x
  have := Int.sq_nonneg a.z
  exact ⟨by omega, box (by omega), box (by omega)⟩

private theorem bounded (x : Int) (l : -4 ≤ x) (r : x ≤ 4) : x^2 ≤ 16 := by
  have := Int.mul_nonneg (show 0 ≤ 4-x by omega) (show 0 ≤ 4+x by omega)
  grind

theorem twoHeavy (hp : 11 ≤ p) (t : Triple p a b c)
    (ha : a.y^2+a.w^2 = 4) (hb : b.y^2+b.w^2 = 4)
    (hc : c.y = 0 ∧ c.w = 0) : False := by
  have := realBox t.first ha
  have := realBox t.second hb
  have := t.sx
  have := t.sz
  have := bounded c.x (by omega) (by omega)
  have := bounded c.z (by omega) (by omega)
  have n := t.third.length
  simp [norm,hc.1,hc.2] at n
  omega

private theorem vertical (hp : 11 ≤ p) (h : Entry p a) (y : a.y = 0) :
    a.w = 0 ∨ (a.y^2+a.w^2 = 4 ∧ (a.w = -2 ∨ a.w = 2)) := by
  have := window hp h
  have := h.twoY
  have : a.w = 0 ∨ a.w = -2 ∨ a.w = 2 := by omega
  grind

theorem extreme (hp : 11 ≤ p) (t : Triple p a b c) :
    (a.y = -2 ∨ a.y = 2) ∨ (b.y = -2 ∨ b.y = 2) ∨ (c.y = -2 ∨ c.y = 2) := by
  have := window hp t.first
  have := window hp t.second
  have := window hp t.third
  have := t.sy
  have := t.shared
  have := (rotate t).shared
  apply Classical.byContradiction
  intro h
  have ay : a.y = 0 := by omega
  have by0 : b.y = 0 := by omega
  have cy : c.y = 0 := by omega
  have := t.sw
  rcases vertical hp t.first ay with aw | ⟨na,aa⟩ <;>
    rcases vertical hp t.second by0 with bw | ⟨nb,bb⟩ <;>
      rcases vertical hp t.third cy with cw | ⟨nc,cc⟩
  · exact realImpossible hp t ⟨ay,aw⟩ ⟨by0,bw⟩ ⟨cy,cw⟩
  · omega
  · omega
  · exact twoHeavy hp (rotate t) nb nc ⟨ay,aw⟩
  · omega
  · exact twoHeavy hp (rotate (rotate t)) nc na ⟨by0,bw⟩
  · exact twoHeavy hp t na nb ⟨cy,cw⟩
  · omega

theorem head (hp : 11 ≤ p) (h : Entry p a) (ay : a.y = -2 ∨ a.y = 2) :
    a.w = 0 ∧ a.z = 0 ∧ (a.x = -2 ∨ a.x = 2) := by
  have hy : a.y^2 = 4 := by grind
  have hs := small hp h
  have hz := Int.sq_nonneg a.w
  have h0 : a.w^2 = 0 := by omega
  have hw : a.w * a.w = 0 := by grind
  have aw : a.w = 0 := (Int.mul_eq_zero.mp hw).elim id id
  have ⟨n,bx,bz⟩ := realBox h (by omega)
  have := h.three
  have az : a.z = 0 := by omega
  have := h.twoX
  have ax : a.x = -2 ∨ a.x = 0 ∨ a.x = 2 := by omega
  grind

private theorem side (hp : 11 ≤ p) (h : Entry p a) (y : a.y = -1 ∨ a.y = 1) :
    (a.w = -1 ∨ a.w = 1) ∧ a.x^2 + a.z^2 = 2*p+4 := by
  have := window hp h
  have := h.twoY
  have hw : a.w = -1 ∨ a.w = 1 := by omega
  have e : a.y^2 + a.w^2 = 2 := by grind
  have n := h.length
  unfold norm at n
  rw [e] at n
  exact ⟨hw,by omega⟩

def Normal (p : Int) (a b c : Col) : Prop :=
  (b.x = -1 ∨ b.x = 1) ∧ (b.y = -1 ∨ b.y = 1) ∧ (b.w = -1 ∨ b.w = 1) ∧
  b.z^2 = 2*p+3 ∧ (b.z-b.w)%3 = 0 ∧
  a = ⟨-2*b.x,-2*b.y,0,0⟩ ∧ c = ⟨b.x,b.y,-b.z,-b.w⟩

theorem normalize (hp : 11 ≤ p) (t : Triple p a b c) (y : a.y = -2 ∨ a.y = 2) :
    Normal p a b c := by
  have ⟨aw,az,ax⟩ := head hp t.first y
  have := t.sy
  have := t.shared
  have := window hp t.second
  have := window hp t.third
  have by1 : b.y = -1 ∨ b.y = 1 := by omega
  have cy : c.y = b.y := by omega
  have ⟨bw,nb⟩ := side hp t.second by1
  have ⟨_,nc⟩ := side hp t.third (by omega)
  have cz : c.z = -b.z := by have := t.sz; omega
  have eq : b.x^2 = c.x^2 := by rw [cz] at nc; grind
  have prod : (b.x-c.x)*(b.x+c.x) = 0 := by grind
  have := Int.mul_eq_zero.mp prod
  have := t.sx
  have bx : b.x = -1 ∨ b.x = 1 := by omega
  have z : b.z^2 = 2*p+3 := by
    have e : b.x^2 = 1 := by grind
    omega
  refine ⟨bx,by1,bw,z,t.second.three,?_,?_⟩
  · have hx : a.x = -2*b.x := by omega
    have hy : a.y = -2*b.y := by omega
    cases a
    simp_all only
  · have hx : c.x = b.x := by omega
    have hw : c.w = -b.w := by have := t.sw; omega
    cases c
    simp_all only

theorem classify (hp : 11 ≤ p) (t : Triple p a b c) :
    Normal p a b c ∨ Normal p b c a ∨ Normal p c a b := by
  rcases extreme hp t with h | h | h
  · exact .inl (normalize hp t h)
  · exact .inr (.inl (normalize hp (rotate t) h))
  · exact .inr (.inr (normalize hp (rotate (rotate t)) h))

/-- Exact equations for the first two columns. The real and imaginary
    parts here are taken before dividing the B-pairing by two. -/
structure Pair (p : Int) (a b : Col) : Prop where
  left : Entry p a
  right : Entry p b
  real : a.x*b.x + a.z*b.z + p*(a.y*b.y+a.w*b.w) = -2*(p+1)
  imag : a.x*b.y-a.y*b.x+a.z*b.w-a.w*b.z = 0
  planeX : (a.x-b.x)%3 = 0
  planeY : (a.y-b.y)%3 = 0

def third (a b : Col) : Col := ⟨-a.x-b.x,-a.y-b.y,-a.z-b.z,-a.w-b.w⟩

theorem append (h : Pair p a b) : Triple p a b (third a b) := by
  obtain ⟨ha,hb,r,_,_,y⟩ := h
  have na := ha.length
  have nb := hb.length
  unfold norm at na nb
  refine ⟨ha,hb,?_,by simp [third]; omega,by simp [third]; omega,
    by simp [third]; omega,by simp [third]; omega,y⟩
  obtain ⟨_,ax,ay,az⟩ := ha
  obtain ⟨_,bx,by',bz⟩ := hb
  constructor
  · simp only [norm,third]
    grind
  all_goals simp only [third]; omega

theorem turn (h : Pair p a b) (x : a.x+b.x+c.x = 0) (y : a.y+b.y+c.y = 0)
    (z : a.z+b.z+c.z = 0) (w : a.w+b.w+c.w = 0) : Pair p b c := by
  have eq : third a b = c := by
    cases c
    simp [third] at x y z w ⊢
    all_goals omega
  have hc := (append h).third
  rw [eq] at hc
  have n := h.right.length
  unfold norm at n
  obtain ⟨_,hb,r,i,x3,y3⟩ := h
  refine ⟨hb,hc,?_,?_,by omega,by omega⟩
  · rw [← eq]; simp only [third]; grind
  · rw [← eq]; simp only [third]; grind

theorem converse (h : Normal p a b c) : Pair p a b := by
  obtain ⟨x,y,w,z,r,rfl,_⟩ := h
  have bx : b.x^2 = 1 := by grind
  have by1 : b.y^2 = 1 := by grind
  have bw : b.w^2 = 1 := by grind
  have odd : b.z%2 = 1 := by
    by_cases even : b.z%2 = 0
    · have ez : b.z = 2*(b.z/2) := by omega
      have sq : b.z^2 = 4*(b.z/2)^2 := by grind
      omega
    · omega
  constructor
  · constructor
    · simp only [norm]; grind
    all_goals simp only; omega
  · constructor
    · unfold norm; rw [bx,z,by1,bw]; omega
    all_goals omega
  · simp only; grind
  · simp only; grind
  all_goals simp only; omega

/-- Minus coordinate on the plus eigenline, up to the fixed basis sign. -/
def onPlus (a b : Col) : Int := (a.z-b.z+a.w-b.w)%3

theorem action (h : Normal p a b c) :
    onPlus a b ≠ 0 ∧ onPlus b c ≠ 0 ∧ onPlus c a ≠ 0 := by
  obtain ⟨_,_,w,_,z,rfl,rfl⟩ := h
  simp only [onPlus]
  omega

theorem endpoint (hp : 11 ≤ p) (h : Pair p a b) :
    (∃ z : Int, z^2 = 2*p+3) ∧ onPlus a b ≠ 0 := by
  rcases classify hp (append h) with e | e | e
  · exact ⟨⟨b.z,e.2.2.2.1⟩,(action e).1⟩
  · exact ⟨⟨(third a b).z,e.2.2.2.1⟩,(action e).2.2⟩
  · exact ⟨⟨a.z,e.2.2.2.1⟩,(action e).2.1⟩


/-! Lower bound for any positive multiplier, independent of the ordinary order. -/
structure Below (p k : Int) (a : Col) : Prop where
  length : norm p a = 4*k
  twoX : (a.x-a.z)%2 = 0
  twoY : (a.y-a.w)%2 = 0
  three : (a.z-a.w)%3 = 0

def alternating (a b : Col) := a.x*b.y-a.y*b.x+a.z*b.w-a.w*b.z

variable {k : Int}

private theorem span (hp : p > 0) (h : k ≤ p) (ha : Below p k a) :
    a.y^2+a.w^2 ≤ 4 ∧ -2 ≤ a.y ∧ a.y ≤ 2 ∧ -2 ≤ a.w ∧ a.w ≤ 2 := by
  have n := ha.length
  unfold norm at n
  have := Int.sq_nonneg a.x
  have := Int.sq_nonneg a.z
  have e := Int.le_of_mul_le_mul_left (b:=a.y^2+a.w^2) (c:=4) (by omega) hp
  have := Int.sq_nonneg a.y
  have := Int.sq_nonneg a.w
  have := box (x:=a.y) (by omega)
  have := box (x:=a.w) (by omega)
  omega

private theorem fullLength (h : k ≤ p) (ha : Below p k a) (e : a.y^2+a.w^2 = 4) :
    a.x = 0 ∧ a.z = 0 ∧ k = p := by
  have n := ha.length
  unfold norm at n
  rw [e] at n
  have := Int.sq_nonneg a.x
  have := Int.sq_nonneg a.z
  have hx : a.x^2 = 0 := by omega
  have hz : a.z^2 = 0 := by omega
  have x : a.x*a.x = 0 := by grind
  have z : a.z*a.z = 0 := by grind
  exact ⟨(Int.mul_eq_zero.mp x).elim id id, (Int.mul_eq_zero.mp z).elim id id, by omega⟩

private theorem innerY (hp : p > 0) (odd : p%2=1) (h : k ≤ p)
    (ha : Below p k a) (hb : Below p k b) (hc : Below p k c)
    (sum : a.y+b.y+c.y=0) (eq : (a.y-b.y)%3=0) (alt : alternating a b=0) :
    -1 ≤ a.y ∧ a.y ≤ 1 := by
  have sa := span hp h ha
  have sb := span hp h hb
  have sc := span hp h hc
  by_cases ex : a.y = -2 ∨ a.y = 2
  · have yy : a.y^2 = 4 := by grind
    have := Int.sq_nonneg a.w
    have wz : a.w^2 = 0 := by omega
    have ww : a.w*a.w = 0 := by grind
    have aw := (Int.mul_eq_zero.mp ww).elim id id
    have ⟨ax,az,kp⟩ := fullLength h ha (by omega)
    have axb : a.y*b.x = 0 := by
      simp [alternating,ax,az,aw] at alt
      exact alt
    have bx := (Int.mul_eq_zero.mp axb).resolve_left (by omega)
    have by1 : b.y = -1 ∨ b.y = 1 := by omega
    have := hb.twoY
    have bw : b.w = -1 ∨ b.w = 1 := by omega
    have bl : b.y^2+b.w^2=2 := by grind
    have nb := hb.length
    unfold norm at nb
    rw [bl,bx] at nb
    have := hb.twoX
    have bz : b.z = 2*(b.z/2) := by omega
    have sq : b.z^2=4*(b.z/2)^2 := by grind
    omega
  · omega

private theorem noW (hp : p > 0) (h : k ≤ p) (ha : Below p k a)
    (y : a.y = 0) : a.w = 0 := by
  have := span hp h ha
  have := ha.twoY
  by_cases e : a.w = 0
  · exact e
  · have ex : a.w = -2 ∨ a.w = 2 := by omega
    have l : a.y^2+a.w^2=4 := by grind
    have := fullLength h ha l
    have := ha.three
    omega

theorem lowerBound (hp : 0 < p) (odd : p%2=1) (pos : 0 < k)
    (ha : Below p k a) (hb : Below p k b)
    (dot : a.x*b.x+a.z*b.z+p*(a.y*b.y+a.w*b.w) = -2*k)
    (alt : alternating a b = 0) (eq : (a.y-b.y)%3=0) : p+1 ≤ k := by
  by_cases h : k ≤ p
  · let d := third a b
    have n := ha.length
    have m := hb.length
    unfold norm at n m
    have hd : Below p k d := by
      obtain ⟨_,ax,ay,az⟩ := ha
      obtain ⟨_,bx,by',bz⟩ := hb
      constructor
      · simp only [d,third,norm]; grind
      all_goals simp only [d,third]; omega
    have s : a.y+b.y+d.y = 0 := by simp only [d,third]; omega
    have i := innerY hp odd h ha hb hd s eq alt
    have bd : alternating b d = 0 := by
      simp only [d,third,alternating] at alt ⊢
      grind
    have da : alternating d a = 0 := by
      simp only [d,third,alternating] at alt ⊢
      grind
    have j := innerY hp odd h hb hd ha (by omega) (by omega) bd
    have l := innerY hp odd h hd ha hb (by omega) (by omega) da
    have ay : a.y = 0 := by omega
    have by0 : b.y = 0 := by omega
    have aw := noW hp h ha ay
    have bw := noW hp h hb by0
    simp [ay,by0,aw,bw] at n m dot
    exfalso
    apply detImpossible (a.x*b.z-a.z*b.x) k pos
    calc
      _ = (a.x^2+a.z^2)*(b.x^2+b.z^2) - (a.x*b.x+a.z*b.z)^2 := by grind
      _ = _ := by rw [n,m,dot]; grind
  · omega


/-! Enumerate the ordered pairs, including all rotations. Choose the
    square root r with residue 1, so the w sign determines z. -/
private abbrev Pattern := Int × Int × Int × Fin 3
private def bitSign (n : Nat) : Int := if n%2 = 0 then -1 else 1
private def pattern (n : Fin 24) : Pattern :=
  (bitSign n.val,bitSign (n.val/2),bitSign (n.val/4),⟨n.val/8,by omega⟩)

private def number (v : Pattern) : Fin 24 :=
  ⟨(if v.1 = 1 then 1 else 0) + (if v.2.1 = 1 then 2 else 0) +
    (if v.2.2.1 = 1 then 4 else 0) + 8*v.2.2.2.val, by split <;> split <;> split <;> omega⟩

private theorem numberPattern : ∀ n, number (pattern n) = n := by decide +kernel

private theorem patternNumber {x y w : Int} (hx : x = -1 ∨ x = 1)
    (hy : y = -1 ∨ y = 1) (hw : w = -1 ∨ w = 1) (t : Fin 3) :
    pattern (number (x,y,w,t)) = (x,y,w,t) := by
  rcases hx with rfl | rfl <;> rcases hy with rfl | rfl <;>
    rcases hw with rfl | rfl <;> revert t <;> decide

private def arrange (r : Int) : Pattern → Col × Col
  | (x,y,w,t) =>
    let z := if w = 1 then r else -r
    let a : Col := ⟨-2*x,-2*y,0,0⟩
    let b : Col := ⟨x,y,z,w⟩
    let c : Col := ⟨x,y,-z,-w⟩
    if t = 0 then (a,b) else if t = 1 then (b,c) else (c,a)

def pairAt (r : Int) (n : Fin 24) : Col × Col := arrange r (pattern n)

private def readPattern (v : Col × Col) : Pattern :=
  let (a,b) := v
  if a.w = 0 then (b.x,b.y,b.w,0)
  else if b.w = 0 then (a.x,a.y,-a.w,2)
  else (a.x,a.y,a.w,1)

private theorem recoverPattern (r x y w : Int) (hw : w = -1 ∨ w = 1) (t : Fin 3) :
    readPattern (arrange r (x,y,w,t)) = (x,y,w,t) := by
  have ht : t = 0 ∨ t = 1 ∨ t = 2 := by omega
  rcases ht with rfl | rfl | rfl <;> rcases hw with rfl | rfl <;> rfl

private theorem signs (n : Fin 24) :
    let (x,y,w,_) := pattern n
    (x = -1 ∨ x = 1) ∧ (y = -1 ∨ y = 1) ∧ (w = -1 ∨ w = 1) := by
  revert n; decide +kernel

theorem pairAtInjective (r : Int) : Function.Injective (pairAt r) := by
  have inverse : ∀ n, number (readPattern (pairAt r n)) = n := by
    intro n
    have h := signs n
    have e := numberPattern n
    unfold pairAt
    generalize pattern n = u at h e ⊢
    obtain ⟨x,y,w,t⟩ := u
    rwa [recoverPattern _ _ _ _ h.2.2]
  intro i j e
  exact (inverse i).symm.trans ((congrArg (fun v => number (readPattern v)) e).trans (inverse j))

private theorem rotations (h : Normal p a b c) : Pair p a b ∧ Pair p b c ∧ Pair p c a := by
  have ab := converse h
  obtain ⟨_,_,_,_,_,rfl,rfl⟩ := h
  have bc := turn (c:=⟨b.x,b.y,-b.z,-b.w⟩) ab (by simp only; omega)
    (by simp only; omega) (by simp only; omega) (by simp only; omega)
  exact ⟨ab,bc,turn bc (by simp only; omega) (by simp only; omega)
    (by simp only; omega) (by simp only; omega)⟩

private theorem validPattern {x y w r : Int} (hr : r^2 = 2*p+3) (res : r%3 = 1)
    (hx : x = -1 ∨ x = 1) (hy : y = -1 ∨ y = 1) (hw : w = -1 ∨ w = 1) (t : Fin 3) :
    let v := arrange r (x,y,w,t)
    Pair p v.1 v.2 := by
  let z := if w = 1 then r else -r
  have hz : z^2 = 2*p+3 := by unfold z; split <;> grind
  have m : (z-w)%3 = 0 := by unfold z; split <;> omega
  have h : Normal p ⟨-2*x,-2*y,0,0⟩ ⟨x,y,z,w⟩ ⟨x,y,-z,-w⟩ :=
    ⟨hx,hy,hw,hz,m,rfl,rfl⟩
  have all := rotations h
  have ht : t = 0 ∨ t = 1 ∨ t = 2 := by omega
  rcases ht with rfl | rfl | rfl
  · exact all.1
  · exact all.2.1
  · exact all.2.2

private theorem coversNormal {r : Int} (hr : r^2 = 2*p+3) (res : r%3 = 1)
    (h : Normal p a b c) :
    (∃ n, pairAt r n = (a,b)) ∧ (∃ n, pairAt r n = (b,c)) ∧
    (∃ n, pairAt r n = (c,a)) := by
  obtain ⟨x,y,w,z,m,rfl,rfl⟩ := h
  have root : (b.z-r)*(b.z+r) = 0 := by grind
  have choice := Int.mul_eq_zero.mp root
  have eq : (if b.w = 1 then r else -r) = b.z := by split <;> omega
  have atPos (t : Fin 3) :
      pairAt r (number (b.x,b.y,b.w,t)) = arrange r (b.x,b.y,b.w,t) := by
    rw [pairAt,patternNumber x y w]
  refine ⟨⟨_,(atPos 0).trans ?_⟩,⟨_,(atPos 1).trans ?_⟩,⟨_,(atPos 2).trans ?_⟩⟩
  all_goals simp only [arrange,eq]; rfl

theorem twentyFour (hp : 11 ≤ p) (mod3 : p%3 = 2) (sq : ∃ z : Int, z^2 = 2*p+3) :
    ∃ f : Fin 24 → Col × Col, Function.Injective f ∧
      ∀ a b, Pair p a b ↔ ∃ n, f n = (a,b) := by
  obtain ⟨z,e⟩ := sq
  have nz : z%3 ≠ 0 := by
    intro zero
    have g : z^2%3 = 0 := by
      have eq : z^2 = z*z := by grind
      rw [eq,Int.mul_emod,zero]; simp
    omega
  obtain ⟨r,hr,res⟩ : ∃ r : Int, r^2 = 2*p+3 ∧ r%3 = 1 := by
    by_cases pos : z%3 = 1
    · exact ⟨z,e,pos⟩
    · exact ⟨-z,by grind,by omega⟩
  refine ⟨pairAt r,pairAtInjective r,?_⟩
  intro a b
  constructor
  · intro h
    rcases classify hp (append h) with l | l | l
    · exact (coversNormal hr res l).1
    · exact (coversNormal hr res l).2.2
    · exact (coversNormal hr res l).2.1
  · rintro ⟨n,hn⟩
    have v : Pair p (pairAt r n).1 (pairAt r n).2 := by
      have hs := signs n
      unfold pairAt
      generalize pattern n = u at hs ⊢
      obtain ⟨x,y,w,t⟩ := u
      exact validPattern hr res hs.1 hs.2.1 hs.2.2 t
    rw [hn] at v
    exact v

#print axioms pairAtInjective
#print axioms twentyFour
#print axioms lowerBound

#print axioms rotate
#print axioms small
#print axioms window
#print axioms detImpossible
#print axioms realImpossible
#print axioms realBox
#print axioms twoHeavy
#print axioms extreme
#print axioms head
#print axioms normalize
#print axioms classify
#print axioms append
#print axioms turn
#print axioms converse
#print axioms action
#print axioms endpoint


end ThetaEndpoint
