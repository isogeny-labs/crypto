import Std

/-! Exact transfer from the surviving chart to the two-percent region. -/
namespace LocalTransfer
open Std Lean.Grind OrderedRing
variable {R : Type} [CommRing R] [LE R] [LT R] [LawfulOrderLT R]
  [IsLinearOrder R] [OrderedRing R]

/-- C is the total one-way cross mass. D is the mass of the face block. -/
theorem scale_bound {U C D s : R}
    (off : 0 < U) (small : 10000000*U ≤ 1) (cap : C ≤ U)
    (block : D = 1-U-C) (scale : s*D = U) :
    0 < D ∧ 0 < s ∧ 9000000*s < 1 := by
  have pos : 0 < D := by grind
  have hs : 0 < s := by
    by_cases bad : s ≤ 0
    · have := mul_le_mul_of_nonneg_right bad (show 0 ≤ D by grind)
      grind
    · grind
  have bound : 9000000*s < 1 := by
    by_cases bad : 1 ≤ 9000000*s
    · have := mul_le_mul_of_nonneg_right bad (show 0 ≤ D by grind)
      grind
    · grind
  exact ⟨pos, hs, bound⟩

/-- Remove row cross mass e and normalize by the face block total. -/
theorem heavy_shift {U C D s e h k : R}
    (mass : 0 ≤ h) (unit : h ≤ 1) (cross : 0 ≤ C) (cap : C ≤ U)
    (loss : 0 ≤ e) (row : e ≤ C)
    (pos : 0 < D) (block : D = 1-U-C) (scale : s*D = U)
    (norm : k*D = (1-U)*h-e) :
    h-s ≤ k ∧ k ≤ h+s := by
  have a := mul_nonneg cross mass
  have b := mul_le_mul_of_nonneg_left unit cross
  have eq : (k-h)*D = C*h-e := by
    have t : h*D = h*(1-U-C) := by rw [block]
    grind
  constructor
  · by_cases bad : k < h-s
    · have := mul_lt_mul_of_pos_right bad pos
      grind
    · grind
  · by_cases bad : h+s < k
    · have := mul_lt_mul_of_pos_right bad pos
      grind
    · grind

theorem transfer {s h k lo hi : R} (scale : 9000000*s < 1)
    (left : 1000000000000*(lo-h) ≤ 1) (right : 1000000000000*(h-hi) ≤ 1)
    (shift : h-s ≤ k ∧ k ≤ h+s) :
    5000000*(lo-k) < 1 ∧ 5000000*(k-hi) < 1 := by
  grind

/-- Reference cell floors in units of 10⁻²⁵, in #8280 order. -/
def floors : List Nat := [
  933639631098235465723829,
  835126178775361590858879,
  771901601971499459637950,
  951656204780665043668038,
  839010323506927632464020,
  18923865510096717778053,
  824403757773658813020922,
  334559591593408808971768,
  431552722822013178998526,
  780742414698925385120986,
  826231272410884807052843,
  862878249237645914775774,
  893434277812908739993863,
  482330787452631609592912,
  1092864844706623031759338,
  910154249199596622349517,
  1416792083295626442685279,
  174089478427439341734934,
  70038899655634573228073,
  876097656677857793972964]

-- Incidences listed by row in the original reference table.
-- Heavy rows omit outgoing cross entries. Loops appear once.
def rows : List (List Nat) :=
  [[0,1,2], [1,4,5,6], [2,5,9,10], [6,10,12],
   [3,7,14,15,16], [8,15,17,18], [11,13,16,18,19]]

def proxy : List Nat := [25440693,25174641,23977992,25406674,47060270,37081377,15858354]

def relabel (i : Nat) : Nat :=
  let j := if i < 4 then i ^^^ 3 else i
  j / 4 * 4 + j % 2 * 2 + j / 2 % 2

theorem permutation : (List.range 7).map relabel = [3,1,2,0,4,6,5] := by decide

-- Common denominator 10²⁷. Each interval is widened by 2·10⁻⁷.
def fits (i : Nat) : Bool :=
  let ids := rows[relabel i]?.getD []
  let r := proxy[i]?.getD 0
  let lo := (ids.map fun j => floors[j]?.getD 0).sum
  let hi := lo + ids.length
  ids.all (fun j => j < floors.length) &&
    decide (98*hi + 2*10^20 < 98001*r*10^14) &&
    decide (101999*r*10^14 + 2*10^20 < 102*lo)

theorem all_intervals : (List.range 7).all fits = true := by decide +kernel

/-- Split one triangle edge. The same choice works for all components
of the barycentric identity, even when the point lies on the split. -/
theorem bisect {a b c : R} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (unit : a+b+c = 1) :
    (0 ≤ a-b ∧ 0 ≤ 2*b ∧ (a-b)+2*b+c = 1 ∧
     ∀ x y z m : R, 2*m = x+y → a*x+b*y+c*z = (a-b)*x+(2*b)*m+c*z) ∨
    (0 ≤ b-a ∧ 0 ≤ 2*a ∧ (b-a)+2*a+c = 1 ∧
     ∀ x y z m : R, 2*m = x+y → a*x+b*y+c*z = (b-a)*y+(2*a)*m+c*z) := by
  by_cases h : b ≤ a
  · left
    refine ⟨by grind, by grind, by grind, ?_⟩
    intro x y z m hm
    have := congrArg (fun v => b*v) hm
    grind
  · right
    refine ⟨by grind, by grind, by grind, ?_⟩
    intro x y z m hm
    have := congrArg (fun v => a*v) hm
    grind

/-- Bound a squared share n/(n+d) by using an upper bound on n
and a lower bound on the sum d of the other squares. -/
theorem share {n d N D l L : R}
    (hn : 0 ≤ n) (hd : 0 ≤ D) (top : n ≤ N) (bottom : D ≤ d)
    (pos : 0 < n+d) (pos' : 0 < N+D)
    (actual : l*(n+d) = n) (bound : L*(N+D) = N) :
    l ≤ L := by
  have nd := mul_le_mul_of_nonneg_right top hd
  have Nd := mul_le_mul_of_nonneg_left bottom (show 0 ≤ N by grind)
  have e := congrArg (fun v => v*(N+D)) actual
  have f := congrArg (fun v => v*(n+d)) bound
  by_cases bad : L < l
  · have := mul_lt_mul_of_pos_right bad (mul_pos pos pos')
    grind
  · grind

theorem ratio_root {n d N D v V : R}
    (hn : n ≤ N) (hd : 0 < D) (cap : D ≤ d)
    (nv : 0 ≤ V) (actual : v*v*d = n) (bound : V*V*D = N) :
    v ≤ V := by
  by_cases bad : V < v
  · have h := mul_pos (show 0 < v-V by grind) (show 0 < v+V by grind)
    have sq : V*V < v*v := by grind
    have a := mul_lt_mul_of_pos_right sq hd
    have b := mul_le_mul_of_nonneg_left cap (mul_nonneg (show 0 ≤ v by grind) (show 0 ≤ v by grind))
    grind
  · grind

omit [LE R] [LT R] [LawfulOrderLT R] [IsLinearOrder R] [OrderedRing R] in
/-- Collect both contributions of an upward pair and a horizontal pair.
h,k,u,v are the four endpoint mass roots. x,y are horizontal cost
roots, and z,t are upward cost roots. W,V are the two row weights. -/
theorem link_identity {h k W V S p q r s : R} (u v x y z t : R)
    (first : W*h*h = S*p) (second : V*k*k = S*q)
    (forward : h*r = k) (reverse : k*s = h) :
    (W+V)*((h*k*x)*(u*v*y)+(h*u*z)*(k*v*t)) =
      S*(u*v)*(p*r+q*s)*(x*y+z*t) := by
  have e : W*h*k = S*p*r := by
    rw [← first, Semiring.mul_assoc (W*h) h r, forward]
  have f : V*k*h = S*q*s := by
    rw [← second, Semiring.mul_assoc (V*k) k s, reverse]
  have expand : (W+V)*((h*k*x)*(u*v*y)+(h*u*z)*(k*v*t)) =
      (W*h*k+V*k*h)*(u*v)*(x*y+z*t) := by grind
  rw [expand, e, f]
  grind

theorem product_bound {a b A B : R} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (fa : a ≤ A) (fb : b ≤ B) : a*b ≤ A*B := by
  have := mul_le_mul_of_nonneg_right fa hb
  have := mul_le_mul_of_nonneg_left fb (show 0 ≤ A by grind)
  grind

/-- The same upper coefficient controls both mixed slots. -/
theorem link_bound {S U l L p q r R₁ s R₂ x y : R}
    (hs : 0 ≤ S) (hl : 0 ≤ l) (hp : 0 ≤ p) (hq : 0 ≤ q)
    (hr : 0 ≤ r) (ht : 0 ≤ s) (hx : 0 ≤ x) (hy : 0 ≤ y)
    (ms : S ≤ U) (ml : l ≤ L) (mr : r ≤ R₁) (mt : s ≤ R₂) :
    S*l*(p*r+q*s)*(x+y) ≤ U*L*(p*R₁+q*R₂)*(x+y) := by
  apply mul_le_mul_of_nonneg_right _ (show 0 ≤ x+y by grind)
  have a := mul_nonneg hp hr
  have b := mul_nonneg hq ht
  apply product_bound (mul_nonneg hs hl) (show 0 ≤ p*r+q*s by grind)
    (product_bound hs hl ms ml)
  have := mul_le_mul_of_nonneg_left mr hp
  have := mul_le_mul_of_nonneg_left mt hq
  grind

/-- The scale correction uses a lower bound on the weighted mass. -/
theorem mass_bound {s S P p q r x y z X Y Z : R}
    (hs : 0 ≤ s) (hP : 0 ≤ P) (hp : 0 ≤ p) (hq : 0 ≤ q) (hr : 0 ≤ r)
    (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : 0 ≤ z)
    (ms : s ≤ S) (mx : x ≤ X) (my : y ≤ Y) (mz : z ≤ Z) :
    s*(P+p*x+q*y+r*z) ≤ S*(P+p*X+q*Y+r*Z) := by
  have := mul_nonneg hp hx
  have := mul_nonneg hq hy
  have := mul_nonneg hr hz
  apply product_bound hs (by grind) ms
  have := mul_le_mul_of_nonneg_left mx hp
  have := mul_le_mul_of_nonneg_left my hq
  have := mul_le_mul_of_nonneg_left mz hr
  grind

end LocalTransfer

namespace ShardCover

/-- Fix one path for every point including those on a shared boundary.
A region here consists of points whose chosen path enters that node. -/
inductive Checked {X : Type} (owner : X → Nat) (safe : X → Prop) (w : Nat) :
    (X → Prop) → Prop where
  | terminal {r} (cert : ∀ x, r x → safe x) : Checked owner safe w r
  | skip {r} (other : ∀ x, r x → owner x ≠ w) : Checked owner safe w r
  | split {r l h} (cover : ∀ x, r x → l x ∨ h x)
      (left : Checked owner safe w l) (right : Checked owner safe w h) :
      Checked owner safe w r

variable {X : Type} {owner : X → Nat} {safe region : X → Prop} {w : Nat}

theorem owned (tree : Checked owner safe w region) (x : X)
    (assigned : owner x = w) (inside : region x) : safe x := by
  induction tree with
  | terminal cert => exact cert x inside
  | skip other => exact False.elim (other x inside assigned)
  | split cover _ _ left right =>
    exact (cover x inside).elim left right

def shard (path : Nat) : Nat := (2654435761 * path % 2^32) / 2^30

theorem range_four (p : Nat) : shard p < 4 := by
  unfold shard
  omega

theorem complete (path : X → Nat)
    (runs : ∀ k, k < 4 → Checked (fun x => shard (path x)) safe k region)
    (x : X) (inside : region x) : safe x :=
  owned (runs _ (range_four (path x))) x rfl inside

end ShardCover
