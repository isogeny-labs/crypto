import Std

namespace PairBudget
open Std Lean.Grind OrderedRing
variable {R : Type} [CommRing R] [LE R] [LT R] [LawfulOrderLT R]
  [IsLinearOrder R] [OrderedRing R]

theorem sq (x : R) : 0 ≤ x*x := by
  by_cases h : 0 ≤ x
  · exact mul_nonneg h h
  · have hn : x ≤ 0 := by grind
    exact mul_nonneg_of_nonpos_of_nonpos hn hn

theorem mono {a b c d : R} (a0 : 0 ≤ a) (b0 : 0 ≤ b)
    (ac : a ≤ c) (bd : b ≤ d) : a*b ≤ c*d := by
  have := mul_le_mul_of_nonneg_right ac b0
  have := mul_le_mul_of_nonneg_left bd (show 0 ≤ c by grind)
  grind

/-- Scale a crossing label by B. The heavy contacts contribute
at most one. The missing light contacts satisfy a matching bound. -/
theorem crossing {s f U : R} (s0 : 0 ≤ s) (f1 : f ≤ 1)
    (light : (s-f)*(s-f) ≤ 2*s*U)
    (small : 25000*U ≤ 9) : 100*s ≤ 103 := by
  by_cases bad : 103 < 100*s
  · have := mono (show 0 ≤ s-1 by grind) (show 0 ≤ s-1 by grind)
      (show s-1 ≤ s-f by grind) (show s-1 ≤ s-f by grind)
    have := mul_le_mul_of_nonneg_left small s0
    have := mul_pos (show 0 < 100*s-103 by grind) (show 0 < s-1 by grind)
    grind
  · grind

theorem weighted_square {a b c d : R} :
    (a*c+b*d)*(a*c+b*d) ≤ (a*a+b*b)*(c*c+d*d) := by
  have := sq (a*d-b*c)
  grind

theorem horizontal {h k x y : R} (first : h*h ≤ x) (second : k*k ≤ y) :
    (h+k)*(h+k) ≤ 2*(x+y) := by
  have := sq (h-k)
  grind

theorem heavy_charge {a b U x y z P Q : R}
    (nn : 0 ≤ a) (mm : 0 ≤ b) (small : 0 ≤ U)
    (norm : a+b+U = 1) (row : P+x+z ≤ 2) (other : Q+y+z ≤ 2) :
    a*P+b*Q + (a*x+b*y+(1-U)*z) ≤ 2 := by
  have := mul_le_mul_of_nonneg_left row nn
  have := mul_le_mul_of_nonneg_left other mm
  have := congrArg (fun s => s*z) norm
  grind

/-- Division-free single-label replacement of f by f²/s.
The slack is s times the normalized charge before dividing by s. -/
theorem label_error {f s P e : R} (hf : 0 ≤ f) (hs : 0 < s)
    (hp : 0 ≤ P) (sub : f ≤ s) (loss : s*e = f*(s-f))
    (contact : (s-f)*(s-f) ≤ 2*s*P) : e*e ≤ 2*f*P := by
  have first := mul_le_mul_of_nonneg_left contact (sq f)
  have next := mul_le_mul_of_nonneg_right sub
    (mul_nonneg (mul_nonneg hf (show 0 ≤ s by grind)) hp)
  have eq := congrArg (fun x => x*x) loss
  by_cases bad : 2*f*P < e*e
  · have := mul_lt_mul_of_pos_left bad (mul_pos hs hs)
    grind
  · grind

/-- Sum per-label errors using the pairwise form of Cauchy's inequality. -/
theorem merge_errors {e g f a P Q : R}
    (nf : 0 ≤ f) (na : 0 ≤ a) (np : 0 ≤ P) (nq : 0 ≤ Q)
    (first : e*e ≤ 2*f*P) (next : g*g ≤ 2*a*Q) :
    (e+g)*(e+g) ≤ 2*(f+a)*(P+Q) := by
  have prod := mono (sq e) (sq g) first next
  have nn := mul_nonneg nf nq
  have mm := mul_nonneg na np
  have cross : e*g ≤ f*Q+a*P := by
    by_cases bad : f*Q+a*P < e*g
    · have := mul_pos (show 0 < e*g-(f*Q+a*P) by grind)
        (show 0 < e*g+(f*Q+a*P) by grind)
      have := sq (f*Q-a*P)
      grind
    · grind
  grind

variable {I : Type}
def total (is : List I) (f : I → R) : R :=
  match is with
  | [] => 0
  | i :: js => f i + total js f

theorem positive (is : List I) (f : I → R) (nn : ∀ i, 0 ≤ f i) :
    0 ≤ total is f := by
  induction is with
  | nil => simp only [total]; grind
  | cons i js ih =>
    have := nn i
    simp only [total]
    grind

theorem contact_errors (is : List I) (f P e : I → R)
    (nf : ∀ i, 0 ≤ f i) (np : ∀ i, 0 ≤ P i)
    (loss : ∀ i, e i*e i ≤ 2*f i*P i) :
    total is e*total is e ≤ 2*total is f*total is P := by
  induction is with
  | nil => simp only [total]; grind
  | cons i js ih =>
    simp only [total]
    exact merge_errors (nf i) (positive js f nf) (np i) (positive js P np) (loss i) ih

theorem weighted_degree (is : List I) (m neighbors : I → R)
    (B : R) (nn : ∀ i, 0 ≤ m i) (cap : ∀ i, neighbors i ≤ 2*B) :
    total is (fun i => m i*neighbors i) ≤ 2*B*total is m := by
  induction is with
  | nil => simp only [total]; grind
  | cons i js ih =>
    have := mul_le_mul_of_nonneg_left (cap i) (nn i)
    simp only [total]
    grind


/-- Charge at most 2B at each contributing vertex. First-class
vertices are isolated in the first contact graph. -/
theorem degree_pair {p q r i o : R}
    (first : 2*p ≤ 2*o) (secondIn : q ≤ 2*i) (secondOut : 2*r ≤ 2*o)
    (unit : i+o=1) : p ≤ 1-i ∧ q+r ≤ 1+i := by grind

theorem contact_pair {e f i a b H : R}
    (lo : 0 ≤ i) (hi : i ≤ 1) (na : 0 ≤ a) (nb : 0 ≤ b)
    (first : e*e ≤ 2*a*(1-i)) (second : f*f ≤ 2*b*(1+i))
    (split : a+b ≤ 2-H) : (e+f)*(e+f) ≤ 4*(2-H) := by
  have := merge_errors na nb (by grind) (by grind) first second
  grind

theorem no_contact {s U : R} (energy : s*s ≤ 2*s*U*U) :
    s ≤ 2*U*U := by
  by_cases bad : 2*U*U < s
  · have := mul_pos (show 0 < s by have := sq U; grind) (show 0 < s-2*U*U by grind)
    grind
  · grind

/-- The two light partner costs have complementary dependence on i. -/
theorem partner_pair {p q i U : R}
    (first : 100*p ≤ 103*(1-i)+200*U)
    (second : 100*q ≤ 100+103*i) (small : 25000*U ≤ 9) :
    1000*(p+q) ≤ 2031 := by grind

theorem other_pair {j k p q r s : R} (np : 0 ≤ p) (nq : 0 ≤ q)
    (nr : 0 ≤ r) (ns : 0 ≤ s) (cap : 1000*(p+q) ≤ 2031)
    (first : j*j ≤ r*p) (second : k*k ≤ s*q) :
    1000*((j+k)*(j+k)) ≤ 2031*(r+s) := by
  have h := merge_errors (e := 2*j) (g := 2*k) nr ns
    (show 0 ≤ 2*p by grind) (show 0 ≤ 2*q by grind) (by grind) (by grind)
  have := mul_le_mul_of_nonneg_right cap (show 0 ≤ r+s by grind)
  grind

theorem compare_square {x y : R} (nn : 0 ≤ y) (cap : x*x ≤ y*y) : x ≤ y := by
  by_cases bad : y < x
  · have := mul_pos (show 0 < x-y by grind) (show 0 < x+y by grind)
    grind
  · grind

theorem initial_error {E J H Rm : R}
    (contact : E*E ≤ 4*(2-H)) (other : 1000*(J*J) ≤ 2031*Rm)
    (hn : 0 ≤ H) (budget : Rm ≤ 8) : E+J ≤ 7 := by
  have := compare_square (x := 10*E) (y := 29) (by grind) (by grind)
  have := compare_square (x := 10*J) (y := 41) (by grind) (by grind)
  grind

theorem scale {t U : R} (small : 25000*U ≤ 9) (root : t*t=U) :
    1000*t ≤ 19 :=
  compare_square (by grind) (by grind)

theorem minor_mass {a b U : R} (single : 13 < 10000*(1-a))
    (norm : a+b+U=1) (small : 25000*U ≤ 9) : 9 < 10000*b := by grind

theorem minor_loss {b U e : R} (mass : 9 < 10000*b)
    (u : 0 ≤ U) (small : 25000*U ≤ 9) (cost : e*e ≤ 2*b*U*U) :
    50*e ≤ b := by
  have := mono (show 0 ≤ 25000*U by grind) (show 0 ≤ 25000*U by grind) small small
  have := mul_le_mul_of_nonneg_left (show 5000*U*U ≤ b by grind) (show 0 ≤ b by grind)
  exact compare_square (by grind) (by grind)

theorem mutual_bound {r v b l U s : R} (lv : 0 ≤ v) (rv : v ≤ r)
    (lb : 0 ≤ l) (bl : l ≤ b) (u : 0 ≤ U) (step : 2*s ≤ 2*b*r+U) :
    2*l*v*v*s ≤ b*r*r*(2*l*v+U) := by
  have := mul_le_mul_of_nonneg_left step (mul_nonneg lb (sq v))
  have := mul_le_mul_of_nonneg_left rv (mul_nonneg (mul_nonneg lb (show 0 ≤ b by grind))
    (mul_nonneg lv (show 0 ≤ r by grind)))
  have := mul_le_mul_of_nonneg_right (mono lb (sq v) bl (mono lv lv rv rv)) u
  grind

/-- At most five remaining entries in each heavy row. -/
theorem five_costs (a b c d e : R) :
    (a+b+c+d+e)*(a+b+c+d+e) ≤ 5*(a*a+b*b+c*c+d*d+e*e) := by
  have := sq (a-b)
  have := sq (a-c)
  have := sq (a-d)
  have := sq (a-e)
  have := sq (b-c)
  have := sq (b-d)
  have := sq (b-e)
  have := sq (c-d)
  have := sq (c-e)
  have := sq (d-e)
  grind

theorem circle_den {x z f X Z F V : R}
    (nx : 0 ≤ x) (nz : 0 ≤ z) (nf : 0 ≤ f)
    (lx : x ≤ X) (lz : z ≤ Z) (lf : f ≤ F) (energy : F*F ≤ 5*V) :
    40-5*(X*X+Z*Z+V) ≤ 40-5*(x*x+z*z)-f*f := by
  have := mono nx nx lx lx
  have := mono nz nz lz lz
  have := mono nf nf lf lf
  grind

theorem circle_lower {x X c C d D : R} (cost : x ≤ X)
    (den : D ≤ d) (positive : 0 < D) (nc : 0 ≤ c)
    (low : c*d=40*x) (actual : C*D=40*X) : c ≤ C := by
  have := mul_le_mul_of_nonneg_left den nc
  by_cases bad : C < c
  · have := mul_lt_mul_of_pos_right bad positive
    grind
  · grind

theorem heavy_deficit {a b A B F G P x y z f : R}
    (nb : 0 ≤ b) (la : a ≤ A) (lb : b ≤ B)
    (nf : 0 ≤ F) (ng : 0 ≤ G) (budget : G+y+z ≤ 2)
    (demand : P ≤ a*F+b*G) (pos : 0 < A)
    (test : A*f ≤ P-B*(2-y-z) ∨ f=0) (row : F+x+z ≤ 2) :
    f ≤ F ∧ f+x+z ≤ 2 := by
  have := mul_le_mul_of_nonneg_right la nf
  have := mono nb ng lb (show G ≤ 2-y-z by grind)
  by_cases bad : F < f
  · have := mul_lt_mul_of_pos_left bad pos
    grind
  · grind

theorem horizontal_charge {h H S T C L Z M W : R}
    (hn : 0 ≤ h) (bound : h ≤ H) (cost : H*H ≤ 2*(S*L+2*T*Z))
    (ln : 0 ≤ L) (zn : 0 ≤ Z) (cap : L ≤ C)
    (major : S-T ≤ M) (mn : 0 ≤ M) (tp : 0 < T)
    (test : 2*T*W ≤ h*h-2*M*C ∨ W=0) : W ≤ L+2*Z := by
  have := mono hn hn bound bound
  have := mul_le_mul_of_nonneg_right major ln
  have := mul_le_mul_of_nonneg_left cap mn
  by_cases bad : L+2*Z < W
  · have := mul_lt_mul_of_pos_left bad tp
    grind
  · grind

theorem horizontal_cap {H S T C L Z z top : R}
    (cost : H*H ≤ 2*(S*L+2*T*Z)) (sn : 0 ≤ S) (tn : 0 ≤ T)
    (cap : L ≤ C) (label : Z+z ≤ 2) (nn : 0 ≤ top)
    (test : 2*(S*C+2*T*(2-z)) ≤ top*top) : H ≤ top := by
  have := mul_le_mul_of_nonneg_left cap sn
  have := mul_le_mul_of_nonneg_left (show Z ≤ 2-z by grind) tn
  exact compare_square nn (by grind)

theorem unweighted {a b A F G P V : R}
    (fa : 0 ≤ F) (fg : 0 ≤ G) (la : a ≤ A) (lb : b ≤ A)
    (demand : P ≤ a*F+b*G) (pos : 0 < A) (test : A*V=P) :
    V ≤ F+G := by
  have := mul_le_mul_of_nonneg_right la fa
  have := mul_le_mul_of_nonneg_right lb fg
  by_cases bad : F+G < V
  · have := mul_lt_mul_of_pos_left bad pos
    grind
  · grind

theorem remaining {R₀ L Z W V F G : R}
    (budget : R₀+L+2*Z+F+G ≤ 8)
    (h : W ≤ L+2*Z) (p : V ≤ F+G) : R₀ ≤ 8-W-V := by grind

theorem necessary {D H F t E J : R}
    (split : 2 ≤ H+F+t*(E+J)) (budget : D+F ≤ 2) :
    D ≤ H+t*(E+J) := by grind

theorem envelope {D H F t u E J err hi h P : R}
    (split : 2 ≤ H+F+t*(E+J)) (budget : D+F ≤ 2)
    (fnn : 0 ≤ F) (hnn : 0 ≤ H) (tu : t ≤ u) (tn : 0 ≤ t)
    (nn : 0 ≤ E+J) (old : E+J ≤ err) (upper : H ≤ hi)
    (hdef : h ≤ D-u*err ∨ h=0) (pdef : P ≤ 2-hi-u*err ∨ P=0) :
    D ≤ hi+u*err ∧ h ≤ H ∧ P ≤ F := by
  have := mono tn nn tu old
  grind

theorem refinement {E J H h R₀ V W a b : R}
    (first : E*E ≤ 4*(2-H)) (second : 1000*(J*J) ≤ 2031*R₀)
    (low : h ≤ H) (rem : R₀ ≤ 8-W-V)
    (na : 0 ≤ a) (nb : 0 ≤ b)
    (root : 2-h ≤ a*a) (other : 2031*(8-W-V) ≤ 1000*(b*b)) :
    E+J ≤ 2*a+b := by
  have := compare_square (x := E) (y := 2*a) (by grind) (by grind)
  have := compare_square (x := J) (y := b) nb (by grind)
  grind

theorem strict_rejection {D H F t u E J err hi : R}
    (split : 2 ≤ H+F+t*(E+J)) (budget : D+F ≤ 2)
    (tu : t ≤ u) (tn : 0 ≤ t) (nn : 0 ≤ E+J)
    (old : E+J ≤ err) (upper : H ≤ hi)
    (reject : hi+u*err < D) : False := by
  have := mono tn nn tu old
  grind


/- The full cube after sending the two distinguished sites to
0 and d by bit complements and axis permutations. The deleted vertex
can be omitted after checking the whole light list. -/
namespace Geometry
abbrev V := Int × Int
def points (d : Nat) := (List.range 8).filter (fun n => n != 0 && n != d)
def proj (d n : Nat) : V :=
  let x : Int := n%2
  let y : Int := n/2%2
  let z : Int := n/4%2
  if d=1 then (y,z) else if d=3 then (x-y,z) else (x-y,x-z)
def same (a b : V) : Bool := a == b || a == (-b.1,-b.2)
def parallel (a b : V) : Bool := a.1*b.2 == a.2*b.1
def step (a b : V) : V := (a.1-b.1,a.2-b.2)
def vectors (d : Nat) := (points d).map (proj d)
def lines (vs : List V) := vs.all (fun v =>
  v != (0,0) && ((vs.filter (same v)).length ≤ 2) &&
  vs.all (fun w => parallel v w == same v w) &&
  vs.any (fun w => !(parallel v w)))
def noDouble (vs : List V) := vs.all (fun v =>
  vs.all (fun w => !(same (2*v.1,2*v.2) w)))
def isolated (vs : List V) := vs.all (fun v => vs.all (fun w =>
  !(same v w) || !(vs.any (same (step v w)))))
def neighbors (vs : List V) := vs.all (fun v => vs.all (fun c =>
  vs.all (fun w => !(same (step v w) c) ||
    (same w (step v c) || same w (v.1+c.1,v.2+c.2)))))
set_option maxRecDepth 4096
set_option maxHeartbeats 4000000
theorem axis_lines : lines (vectors 1) = true := by decide +kernel
theorem face_lines : lines (vectors 3) = true := by decide +kernel
theorem space_lines : lines (vectors 7) = true := by decide +kernel
theorem no_doubling : [1,3,7].all (fun d => noDouble (vectors d)) = true :=
  by decide +kernel
theorem axis_isolated : isolated (vectors 1) = true := by decide +kernel
theorem face_isolated : isolated (vectors 3) = true := by decide +kernel
theorem space_isolated : isolated (vectors 7) = true := by decide +kernel
theorem axis_degree : neighbors (vectors 1) = true := by decide +kernel
theorem face_degree : neighbors (vectors 3) = true := by decide +kernel
theorem space_degree : neighbors (vectors 7) = true := by decide +kernel
end Geometry

/-- Pass to a common pair of square-root coordinates for the loop
and horizontal-edge parts of one class. -/
theorem class_horizontal {h a b c d M : R}
    (nn : 0 ≤ h) (amount : h ≤ a*c+b*d) (unit : a*a+b*b=1)
    (cost : c*c+d*d ≤ M) : h*h ≤ M := by
  have := mono nn nn amount amount
  have t := weighted_square (a := a) (b := b) (c := c) (d := d)
  rw [unit] at t
  grind

theorem selected_rows {R₀ L Z F G r s l k v w p q : R}
    (one : r+l+2*v+p ≤ 4) (two : s+k+2*w+q ≤ 4)
    (rest : R₀=r+s) (loops : L=l+k) (edges : Z=v+w)
    (contacts : F+G=p+q) : R₀+L+2*Z+F+G ≤ 8 := by grind

theorem combine_fractions {H F h k a b j l e f t : R}
    (first : 1=a+h+t*j) (second : 1=b+k+t*l)
    (horiz : H=h+k) (contact : a+b ≤ F+t*(e+f)) :
    2 ≤ H+F+t*((e+f)+(j+l)) := by grind

/-- One iteration of the error update. The pricing and normalized
equations refer to the same fixed law throughout all rounds. -/
theorem update {D H F G a b A t u E J err hi h P
    S T C L Z M W V R₀ x y : R}
    (split : 2 ≤ H+(a*F+b*G)+t*(E+J))
    (budget : D+(a*F+b*G) ≤ 2)
    (na : 0 ≤ a) (nb : 0 ≤ b) (nf : 0 ≤ F) (ng : 0 ≤ G)
    (la : a ≤ A) (lb : b ≤ A) (pa : 0 < A)
    (tu : t ≤ u) (tn : 0 ≤ t) (nn : 0 ≤ E+J)
    (old : E+J ≤ err) (upper : H ≤ hi) (hn : 0 ≤ H)
    (hdef : h ≤ D-u*err ∨ h=0) (pdef : P ≤ 2-hi-u*err ∨ P=0)
    (low : 0 ≤ h) (horiz : H*H ≤ 2*(S*L+2*T*Z))
    (ln : 0 ≤ L) (zn : 0 ≤ Z) (cap : L ≤ C)
    (major : S-T ≤ M) (mn : 0 ≤ M) (tp : 0 < T)
    (test : 2*T*W ≤ h*h-2*M*C ∨ W=0) (ratio : A*V=P)
    (rows : R₀+L+2*Z+F+G ≤ 8)
    (first : E*E ≤ 4*(2-H)) (second : 1000*(J*J) ≤ 2031*R₀)
    (nx : 0 ≤ x) (ny : 0 ≤ y)
    (root : 2-h ≤ x*x) (other : 2031*(8-W-V) ≤ 1000*(y*y)) :
    E+J ≤ 2*x+y := by
  have nonneg : 0 ≤ a*F+b*G := by
    have := mul_nonneg na nf
    have := mul_nonneg nb ng
    grind
  obtain ⟨_,hh,pp⟩ := envelope split budget nonneg hn tu tn nn old upper hdef pdef
  have w := horizontal_charge low hh horiz ln zn cap major mn tp test
  have v := unweighted nf ng la lb pp pa ratio
  exact refinement first second hh (remaining rows w v) nx ny root other

end PairBudget
