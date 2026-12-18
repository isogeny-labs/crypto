import Std

namespace PairRefinement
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

theorem compare_square {x y : R} (nn : 0 ≤ y) (cap : x*x ≤ y*y) : x ≤ y := by
  by_cases bad : y < x
  · have := mul_pos (show 0 < x-y by grind) (show 0 < x+y by grind)
    grind
  · grind

/- Singleton improvement. The three selected singleton rows
must pay for both contact costs and loop costs. -/
theorem single_crossing {s f U : R} (s0 : 0 ≤ s) (f1 : f ≤ 1)
    (light : (s-f)*(s-f) ≤ 2*s*U)
    (small : 1000000*U ≤ 2601) : 25*s ≤ 27 := by
  by_cases bad : 27 < 25*s
  · have := mono (show 0 ≤ s-1 by grind) (show 0 ≤ s-1 by grind)
      (show s-1 ≤ s-f by grind) (show s-1 ≤ s-f by grind)
    have := mul_le_mul_of_nonneg_left small s0
    have := mul_pos (show 0 < 25*s-27 by grind) (show 0 < s-1 by grind)
    grind
  · grind

theorem three_square (a b c : R) :
    (a+b+c)*(a+b+c) ≤ 3*(a*a+b*b+c*c) := by
  have := sq (a-b)
  have := sq (b-c)
  have := sq (c-a)
  grind

theorem single_start {E J A R₀ : R}
    (contact : E*E ≤ 6*A) (other : 25*(J*J) ≤ 129*R₀)
    (cap : A ≤ 3) (rows : R₀ ≤ 6) : E+J ≤ 10 := by
  have := compare_square (x := 10*E) (y := 43) (by grind) (by grind)
  have := compare_square (x := 10*J) (y := 56) (by grind) (by grind)
  grind

theorem single_contact {E t A F x : R} (contact : E*E ≤ 6*A)
    (loss : A ≤ F+t*E) (budget : x+F ≤ 2) (floor : 1000*x ≥ 994)
    (small : 1000*t ≤ 51) (nn : 0 ≤ E) : 10*E ≤ 27 := by
  have := mul_le_mul_of_nonneg_right small nn
  have := sq (10*E-27)
  grind

theorem single_other {E J H t F M R₀ : R}
    (contact : 3 ≤ H+F+t*(E+J)) (loop : H*H ≤ 3*M)
    (rows : R₀+F+M ≤ 6) (other : 25*(J*J) ≤ 129*R₀)
    (tn : 0 ≤ t) (en : 0 ≤ E+J) (small : 1000*t ≤ 51) (rough : E+J ≤ 10) :
    10*J ≤ 47 := by
  have := mono (show 0 ≤ 1000*t by grind) en small rough
  have := sq (2*H-3)
  exact compare_square (by grind) (by grind)

theorem single_loop {x c : R} (floor : 994 ≤ 1000*x)
    (circle : 8*x ≤ c*(8-x*x)) (cn : 0 ≤ c) : 1134 ≤ 1000*c := by
  have := mono (show (0:R) ≤ 994 by grind) (show (0:R) ≤ 994 by grind) floor floor
  have := mul_le_mul_of_nonneg_left (show 988036 ≤ 1000000*x*x by grind) cn
  grind

theorem single_exclusion {E J H t F M R₀ x c A : R}
    (split : 3 ≤ H+F+t*(E+J)) (loop : H*H ≤ 3*M)
    (rows : R₀+F+M ≤ 6) (other : 25*(J*J) ≤ 129*R₀)
    (tn : 0 ≤ t) (en : 0 ≤ E) (jn : 0 ≤ J) (small : 1000*t ≤ 51)
    (contact : E*E ≤ 6*A) (cap : A ≤ 3) (rn : R₀ ≤ 6)
    (loss : A ≤ F+t*E) (budget : x+F ≤ 2) (floor : 994 ≤ 1000*x)
    (circle : 8*x ≤ c*(8-x*x)) (cn : 0 ≤ c) (total : M+c ≤ 2) : False := by
  have rough := single_start contact other cap rn
  have je := single_other split loop rows other tn (by grind) small rough
  have ee := single_contact contact loss budget floor small en
  have := single_loop floor circle cn
  have := mul_le_mul_of_nonneg_right small (show 0 ≤ E+J by grind)
  have := compare_square (x := 1000*H) (y := 1612) (by grind) (by grind)
  grind

theorem normalized_loop {U q r x : R} (small : 1000000*U ≤ 2601)
    (loop : 1-2*U ≤ q) (eq : r*(1-U)=q) (cost : r*r ≤ x) :
    994 ≤ 1000*x := by
  have h : 997 ≤ 1000*r := by
    by_cases bad : 1000*r < 997
    · have := mul_lt_mul_of_pos_right bad (show 0 < 1-U by grind)
      grind
    · grind
  have := mono (show (0:R) ≤ 997 by grind) (show (0:R) ≤ 997 by grind) h h
  grind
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

theorem horizontal_charge {n h H S T C L Z M W : R}
    (hn : 0 ≤ h) (bound : h ≤ H) (casesN : n=2 ∨ n=3) (cost : H*H ≤ n*(S*L+2*T*Z))
    (ln : 0 ≤ L) (zn : 0 ≤ Z) (cap : L ≤ C)
    (major : S-T ≤ M) (mn : 0 ≤ M) (tp : 0 < T)
    (test : n*T*W ≤ h*h-n*M*C ∨ W=0) : W ≤ L+2*Z := by
  have := mono hn hn bound bound
  have := mul_le_mul_of_nonneg_right major ln
  have := mul_le_mul_of_nonneg_left cap mn
  by_cases bad : L+2*Z < W
  · have := mul_lt_mul_of_pos_left bad tp
    have := mul_le_mul_of_nonneg_left (show S*L+2*T*Z ≤ M*C+T*(L+2*Z) by grind) (show 0 ≤ n by grind)
    have := mul_lt_mul_of_pos_left (show T*(L+2*Z) < T*W by grind) (show 0 < n by grind)
    grind
  · grind

theorem horizontal_cap {n H S T C L Z z top : R}
    (casesN : n=2 ∨ n=3) (cost : H*H ≤ n*(S*L+2*T*Z)) (sn : 0 ≤ S) (tn : 0 ≤ T)
    (cap : L ≤ C) (label : Z+z ≤ 2) (nn : 0 ≤ top)
    (test : n*(S*C+2*T*(2-z)) ≤ top*top) : H ≤ top := by
  have := mul_le_mul_of_nonneg_left cap sn
  have := mul_le_mul_of_nonneg_left (show Z ≤ 2-z by grind) tn
  have := mul_le_mul_of_nonneg_left (show S*L+2*T*Z ≤ S*C+2*T*(2-z) by grind) (show 0 ≤ n by grind)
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

theorem remaining {N R₀ L Z W V F G : R}
    (budget : R₀+L+2*Z+F+G ≤ N)
    (h : W ≤ L+2*Z) (p : V ≤ F+G) : R₀ ≤ N-W-V := by grind

theorem necessary {n D H F t E J : R}
    (split : n ≤ H+F+t*(E+J)) (budget : D+F ≤ n) :
    D ≤ H+t*(E+J) := by grind

theorem envelope {n D H F t u E J err hi h P : R}
    (split : n ≤ H+F+t*(E+J)) (budget : D+F ≤ n)
    (fnn : 0 ≤ F) (hnn : 0 ≤ H) (tu : t ≤ u) (tn : 0 ≤ t)
    (nn : 0 ≤ E+J) (old : E+J ≤ err) (upper : H ≤ hi)
    (hdef : h ≤ D-u*err ∨ h=0) (pdef : P ≤ n-hi-u*err ∨ P=0) :
    D ≤ hi+u*err ∧ h ≤ H ∧ P ≤ F := by
  have := mono tn nn tu old
  grind

theorem strict_rejection {n D H F t u E J err hi : R}
    (split : n ≤ H+F+t*(E+J)) (budget : D+F ≤ n)
    (tu : t ≤ u) (tn : 0 ≤ t) (nn : 0 ≤ E+J)
    (old : E+J ≤ err) (upper : H ≤ hi)
    (reject : hi+u*err < D) : False := by
  have := mono tn nn tu old
  grind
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

/-- A loop of cost x consumes at least x+x³/8 in the circle. -/
theorem circle_cubic {x c d : R} (cn : 0 ≤ c)
    (energy : x*x ≤ d) (circle : c*(8-d)=8*x) :
    8*x+x*x*x ≤ 8*c := by
  have := mul_le_mul_of_nonneg_left energy cn
  have := mul_nonneg cn (sq x)
  have := mul_le_mul_of_nonneg_right (show x ≤ c by grind) (sq x)
  grind

/-- Tangent of the cubic at M/5 without division. -/
theorem cubic_tangent {x M : R} (xn : 0 ≤ x) (mn : 0 ≤ M) :
    15*M*M*x-2*M*M*M ≤ 125*x*x*x := by
  have := mul_nonneg (sq (5*x-M)) (show 0 ≤ 5*x+2*M by grind)
  grind

theorem cubic_sum {a b c d e M : R} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hc : 0 ≤ c) (hd : 0 ≤ d) (he : 0 ≤ e) (mass : a+b+c+d+e=M) :
    M*M*M ≤ 25*(a*a*a+b*b*b+c*c*c+d*d*d+e*e*e) := by
  have mn : 0 ≤ M := by grind
  have := cubic_tangent ha mn
  have := cubic_tangent hb mn
  have := cubic_tangent hc mn
  have := cubic_tangent hd mn
  have := cubic_tangent he mn
  have := congrArg (fun z => M*M*z) mass
  grind

theorem light_rebate {M C : R} (mn : 0 ≤ M) (limit : C ≤ 2)
    (budget : 200*M+M*M*M ≤ 200*C) :
    250*M ≤ 250*C-C*C*C := by
  have := mul_nonneg mn (sq M)
  have cn : 0 ≤ C := by grind
  by_cases near : 47*C ≤ 50*M
  · have p : 0 ≤ 47*C := by grind
    have := mono (sq (47*C)) p (mono p p near near) near
    have := mul_nonneg cn (sq C)
    grind
  · have := mono cn cn limit limit
    have := mul_le_mul_of_nonneg_right (show C*C ≤ 4 by grind) cn
    grind

theorem third_horizontal {h k l x y z : R}
    (first : h*h ≤ x) (second : k*k ≤ y) (third : l*l ≤ z) :
    (h+k+l)*(h+k+l) ≤ 3*(x+y+z) := by
  have := three_square h k l
  grind

/-- Two largest vertices suffice. The other five each weigh at most b. -/
theorem runner_up {U b : R} (out : 2601 < 1000000*(b+U)) (small : U ≤ 5*b) :
    43 < 100000*b := by grind

theorem relative_loss {l b U L e d : R}
    (lp : 0 < l) (low : l ≤ b) (nu : 0 ≤ U) (ul : U ≤ L)
    (charge : b*(e*e) ≤ 2*U*U) (test : 2*L*L ≤ l*(d*d)) (dn : 0 ≤ d) :
    e ≤ d := by
  have := mul_le_mul_of_nonneg_right low (sq e)
  have := mono nu nu ul ul
  by_cases bad : d < e
  · have := mul_lt_mul_of_pos_left (show d*d < e*e by
      have := mul_pos (show 0 < e-d by grind) (show 0 < e+d by grind)
      grind) lp
    grind
  · grind

theorem mutual_error {b r e U : R} (bp : 0 < b)
    (loss : (b*e)*(b*e)*2 ≤ b*r*(U*U)) :
    2*b*(e*e) ≤ r*(U*U) := by
  by_cases bad : r*(U*U) < 2*b*(e*e)
  · have := mul_lt_mul_of_pos_left bad bp
    grind
  · grind

theorem mutual_floor {a A z v r e δ q : R}
    (zn : 0 ≤ z) (cap : a ≤ A) (pos : 0 < A)
    (loss : a*z=r-e) (low : v ≤ r) (pad : e ≤ δ)
    (candidate : q=0 ∨ q*A ≤ v-δ) : q ≤ z := by
  have := mul_le_mul_of_nonneg_right cap zn
  by_cases bad : z < q
  · have := mul_lt_mul_of_pos_left bad pos
    grind
  · grind

/-- On a contact label the loss is at most the total of the other
edges. This linear bound allows merging both error channels. -/
theorem linear_loss {f s e : R}
    (loss : s*e=f*(s-f)) (pos : 0 < s) : e ≤ s-f := by
  have := sq (s-f)
  by_cases bad : s-f < e
  · have := mul_lt_mul_of_pos_left bad pos
    grind
  · grind

theorem label_ceiling {s f P : R} (pos : 0 < s)
    (budget : (s-f)*(s-f) ≤ 2*s*P) : 8*s ≤ 10*f+25*P := by
  have := sq (5*(s-f)-2*s)
  by_cases bad : 10*f+25*P < 8*s
  · have := mul_lt_mul_of_pos_left bad pos
    grind
  · grind

theorem no_contacts {s U : R} (budget : 2*s*s ≤ s*(U*U)) :
    2*s ≤ U*U := by
  by_cases bad : U*U < 2*s
  · have := mul_lt_mul_of_pos_left bad (show 0 < s by have := sq U; grind)
    grind
  · grind

theorem sparse_factor {b r t K : R} (bn : 0 ≤ b) (tn : 0 ≤ t)
    (rn : 0 ≤ r) (order : t ≤ 1) (unit : b*(1+t) ≤ 1)
    (cut : 18*r ≤ 1) (eq : K=r*b*((1+t)*(1+t))) : 9*K ≤ 1 := by
  have := mono (mul_nonneg bn (show 0 ≤ 1+t by grind)) (show 0 ≤ 1+t by grind)
    unit (show 1+t ≤ 2 by grind)
  have := mul_le_mul_of_nonneg_left
    (show b*((1+t)*(1+t)) ≤ 2 by grind) rn
  grind

theorem dense_factor {b r t K : R} (top : b ≤ 1)
    (tn : 0 ≤ t) (order : t ≤ 1) (cut : 1 ≤ 18*r) (unit : r ≤ 1)
    (eq : r*K=b*((1+r+r*t)*(1+r+r*t))) : 9*K ≤ 200 := by
  have rn : 0 ≤ r := by grind
  have := mul_le_mul_of_nonneg_left order rn
  have := mul_nonneg rn tn
  have := mono (show 0 ≤ 1+r+r*t by grind) (show 0 ≤ 1+r+r*t by grind)
    (show 1+r+r*t ≤ 1+2*r by grind) (show 1+r+r*t ≤ 1+2*r by grind)
  have := mul_le_mul_of_nonneg_right top (sq (1+r+r*t))
  have := mul_nonneg (show 0 ≤ 18*r-1 by grind) (show 0 ≤ 1-r by grind)
  by_cases bad : 200 < 9*K
  · have := mul_lt_mul_of_pos_left bad (show 0 < r by grind)
    grind
  · grind

/-- Cauchy on unordered light edges. p counts selected endpoint
costs, q is twice the squared coefficient charge. -/
theorem pooled (is : List I) (p q e : I → R)
    (np : ∀ i, 0 ≤ p i) (nq : ∀ i, 0 ≤ q i)
    (edge : ∀ i, 2*(e i*e i) ≤ p i*q i) :
    2*(total is e*total is e) ≤ total is p*total is q := by
  have h := contact_errors is p q (fun i => 2*e i) np nq
    (fun i => by have := edge i; grind)
  have eq : total is (fun i => 2*e i) = 2*total is e := by
    clear h
    induction is <;> simp only [total, *] <;> grind
  rw [eq] at h
  grind


namespace Cube
def sites := List.range 8
def steps := (List.range 7).map (· + 1)
def coset (d i : Nat) := min i (i ^^^ d)
def classes (d : Nat) := (sites.map (coset d)).eraseDups
def edge (i j : Nat) :=
  let digit := fun k => 1 + i / k % 2 - j / k % 2
  digit 1 + 3*digit 2 + 9*digit 4
def mask (w : Nat) :=
  let bit := fun k => if w / k % 3 == 1 then 0 else 1
  bit 1 + 2*bit 3 + 4*bit 9

theorem label_mask : sites.all (fun i => sites.all (fun j =>
    (mask (edge i j) == (i ^^^ j)) && (mask (edge j i) == (i ^^^ j)))) = true :=
  by decide +kernel

theorem four_pairs : steps.all (fun d => (classes d).length == 4 &&
    (classes d).all (fun c => (sites.filter (fun i => coset d i == c)).length == 2))
    = true := by decide +kernel

theorem heavy_pair : steps.all (fun d => sites.all (fun i =>
    (coset d i == 0) == (i == 0 || i == d))) = true := by decide +kernel

set_option maxHeartbeats 5000000 in
theorem quotient_step : steps.all (fun d => sites.all (fun i => sites.all (fun j =>
    coset d (i ^^^ j) == coset d (coset d i ^^^ coset d j)))) = true :=
  by decide +kernel

def valid (d i j : Nat) :=
  let u := coset d i
  let v := coset d j
  let w := coset d (i ^^^ j)
  ((u == v) == (w == 0)) &&
    (u == 0 || v == 0 || u == v || (w != u && w != v && w != 0))

set_option maxHeartbeats 5000000 in
theorem third_only : steps.all (fun d => sites.all (fun i =>
    sites.all (fun j => valid d i j))) = true := by decide +kernel

set_option maxHeartbeats 5000000 in
theorem matching : sites.all (fun i => sites.all (fun j => sites.all (fun k =>
    i == j || (edge i j != edge j k && (edge i j != edge i k || j == k))))) = true :=
  by decide +kernel
end Cube

omit [LE R] [LT R] [LawfulOrderLT R] [IsLinearOrder R] [OrderedRing R] in
theorem edge_square {q m s z w : R} (cost : q*q=z*m*s) :
    (w*q)*(w*q)=z*(w*w*m*s) := by
  have := congrArg (fun a => w*w*a) cost
  grind

theorem tangent_charge {X Y Z A s U W K T : R}
    (xn : 0 ≤ X) (yn : 0 ≤ Y)
    (ceiling : 8*s ≤ 10*Z*A+25*X*Y)
    (scale : W*W*X*Y*Z=U*K) (product : W*X*Y=U*T) :
    8*(W*W*X*Y*s) ≤ 10*U*K*A+25*U*U*(T*T) := by
  have := mul_le_mul_of_nonneg_left ceiling (mul_nonneg (mul_nonneg (sq W) xn) yn)
  have := congrArg (fun t => t*A) scale
  have := congrArg (fun t => t*t) product
  grind

theorem within_charge {X U s p w : R} (pos : 0 ≤ p)
    (pair : 4*p ≤ X*X) (step : 2*s ≤ U*U) (weight : w*X=2) :
    2*w*w*p*s ≤ U*U := by
  have := mul_le_mul_of_nonneg_left step (mul_nonneg (sq w) pos)
  have := mul_le_mul_of_nonneg_left pair (sq w)
  have := congrArg (fun z => z*z) weight
  have := mul_le_mul_of_nonneg_right (show w*w*p ≤ 1 by grind) (sq U)
  grind

/-- Sum of crossed pair squares in units of U². -/
theorem sparse_squares {x y z : R} (a : 0 ≤ x) (b : 0 ≤ y) (c : 0 ≤ z)
    (top : x ≤ 1) (left : 18*y ≤ 1) (right : 18*z ≤ 1) :
    162*(x*x+2*y*y+2*z*z) ≤ 164 := by
  have := mono a a top top
  have := mono (show 0 ≤ 18*y by grind) (show 0 ≤ 18*y by grind) left left
  have := mono (show 0 ≤ 18*z by grind) (show 0 ≤ 18*z by grind) right right
  grind

theorem dense_squares {x y z : R} (a : 0 ≤ x) (b : 0 ≤ y) (c : 0 ≤ z)
    (top : x ≤ 20) (left : y ≤ 3) (right : z ≤ 3) :
    x*x+y*y+z*z ≤ 418 := by
  have := mono a a top top
  have := mono b b left left
  have := mono c c right right
  grind

theorem sparse_constant {K T U H V : R} (coeff : 9*K ≤ 1)
    (terms : 162*T ≤ 164) (tn : 0 ≤ T) (small : 400*U ≤ 1)
    (hn : H ≤ 2) (cost : 16*V ≤ 10*K*(5-2*H)+25*U*T+8*U) :
    50*V ≤ 7*(2-H)+4 := by
  have := mul_le_mul_of_nonneg_right coeff (show 0 ≤ 5-2*H by grind)
  have := mul_le_mul_of_nonneg_right small tn
  grind

theorem dense_constant {K T U H V : R} (coeff : 9*K ≤ 200)
    (terms : T ≤ 418) (tn : 0 ≤ T) (small : 400*U ≤ 1)
    (hn : H ≤ 3) (cost : 16*V ≤ 10*K*(3-H)+25*U*T+12*U) :
    10*V ≤ 140*(3-H)+17 := by
  have := mul_le_mul_of_nonneg_right coeff (show 0 ≤ 3-H by grind)
  have := mul_le_mul_of_nonneg_right small tn
  grind


theorem cancel_scale {x y U : R} (pos : 0 < U) (eq : U*x=U*y) : x=y := by
  by_cases h : x < y
  · have := mul_lt_mul_of_pos_left h pos
    grind
  · by_cases g : y < x
    · have := mul_lt_mul_of_pos_left g pos
      grind
    · grind

theorem sparse_identity {B C D W U K b r t : R} (pos : 0 < U)
    (part : U*b=B) (weight : W*C=1+t) (ratio : r*C=D)
    (defn : U*K=W*W*B*C*D) : K=r*b*((1+t)*(1+t)) := by
  apply cancel_scale pos
  rw [defn, ← weight, ← ratio, ← part]
  grind

theorem dense_identity {B C D W U K b r t : R} (pos : 0 < U)
    (part : U*b=B) (weight : W*D=1+r+r*t) (ratio : r*C=D)
    (defn : U*K=W*W*B*C*D) : r*K=b*((1+r+r*t)*(1+r+r*t)) := by
  apply cancel_scale pos
  have := congrArg (fun x => r*x) defn
  have := congrArg (fun x => W*W*B*D*x) ratio
  rw [← weight]
  have := congrArg (fun x => x*(W*D*(W*D))) part
  grind

theorem sparse_combine {X Y Z V L K U x y z a b c H : R}
    (kn : 0 ≤ K) (hd : c ≤ 1) (mass : a+b+H ≤ 2)
    (xy : 8*X ≤ 10*K*c+25*U*x*x)
    (xz : 8*Y ≤ 10*K*b+25*U*y*y)
    (yz : 8*Z ≤ 10*K*a+25*U*z*z)
    (within : 2*L ≤ U) (cost : 2*V=X+2*Y+2*Z+2*L) :
    16*V ≤ 10*K*(5-2*H)+25*U*(x*x+2*y*y+2*z*z)+8*U := by
  have := mul_le_mul_of_nonneg_left (show c+2*b+2*a ≤ 5-2*H by grind) kn
  grind

theorem dense_combine {X Y Z V L K U x y z a b c H : R}
    (kn : 0 ≤ K) (mass : a+b+c+H ≤ 3)
    (xy : 8*X ≤ 10*K*c+25*U*x*x)
    (xz : 8*Y ≤ 10*K*b+25*U*y*y)
    (yz : 8*Z ≤ 10*K*a+25*U*z*z)
    (within : 4*L ≤ 3*U) (cost : 2*V=X+Y+Z+2*L) :
    16*V ≤ 10*K*(3-H)+25*U*(x*x+y*y+z*z)+12*U := by
  have := mul_le_mul_of_nonneg_left (show a+b+c ≤ 3-H by grind) kn
  grind

theorem sparse_start {V R₀ E H : R} (hn : 0 ≤ H)
    (bound : 50*V ≤ 7*(2-H)+4) (rn : 0 ≤ R₀) (cap : R₀ ≤ 8)
    (charge : E*E ≤ V*R₀) : E ≤ 2 := by
  have := mul_le_mul_of_nonneg_right bound rn
  have := mul_nonneg hn rn
  exact compare_square (by grind) (by grind)

theorem dense_start {V R₀ E H : R} (hn : 0 ≤ H)
    (bound : 10*V ≤ 140*(3-H)+17) (rn : 0 ≤ R₀) (cap : R₀ ≤ 10)
    (charge : E*E ≤ V*R₀) : E ≤ 21 := by
  have := mul_le_mul_of_nonneg_right bound rn
  have := mul_nonneg hn rn
  exact compare_square (by grind) (by grind)

theorem pooled_update {V R₀ E H n h I₀ J rem next : R}
    (low : h ≤ H) (coef : 0 ≤ I₀) (vn : 0 ≤ V)
    (bound : V ≤ I₀*(n-H)+J) (rn : 0 ≤ R₀) (cap : R₀ ≤ rem)
    (charge : E*E ≤ V*R₀) (nn : 0 ≤ next)
    (root : (I₀*(n-h)+J)*rem ≤ next*next) : E ≤ next := by
  have := mul_le_mul_of_nonneg_left low coef
  have := mono vn rn (show V ≤ I₀*(n-h)+J by grind) cap
  exact compare_square nn (by grind)

theorem pooled_rejection {V R₀ E H n h I₀ J rem next D F t u hi : R}
    (low : h ≤ H) (coef : 0 ≤ I₀) (vn : 0 ≤ V)
    (bound : V ≤ I₀*(n-H)+J) (rn : 0 ≤ R₀) (cap : R₀ ≤ rem)
    (charge : E*E ≤ V*R₀) (nn : 0 ≤ next)
    (root : (I₀*(n-h)+J)*rem ≤ next*next)
    (split : n ≤ H+F+t*E) (budget : D+F ≤ n) (upper : H ≤ hi)
    (tn : 0 ≤ t) (tu : t ≤ u) (en : 0 ≤ E)
    (reject : hi+u*next < D) : False := by
  have := mono tn en tu (pooled_update low coef vn bound rn cap charge nn root)
  grind

/-- New anchor floor for a prospective two-per-thousand face test.
X and Y denote anchor mass and satellite ratio in millionths. -/
theorem next_product {X Y V x : R} (small : V ≤ 2000)
    (order : x ≤ X) (pair : 2500 < X+x+V) (rest : 2500 < Y+V)
    (ratio : 1000000*x ≤ X*Y) : 250 < X ∧ 500 < Y ∧ 249000 < X*Y := by
  by_cases bad : X*Y ≤ 249000
  · have := mul_pos (show 0 < X-499 by grind) (show 0 < Y-500 by grind)
    grind
  · grind


theorem sparse_weights {B C D W U : R} (bn : 0 ≤ B) (cn : 0 < C)
    (dn : 0 ≤ D) (order : C ≤ B) (unit : B+C+D=U)
    (cut : 18*D ≤ C) (weight : W*B*C=B+C) :
    W*B*C ≤ U ∧ 18*(W*B*D) ≤ U ∧ 18*(W*C*D) ≤ U := by
  have w : 0 ≤ W := by
    by_cases bad : W < 0
    · have := mul_neg_of_neg_of_pos bad (mul_pos (show 0 < B by grind) cn)
      grind
    · grind
  have := mul_le_mul_of_nonneg_left cut (mul_nonneg w bn)
  have := mul_le_mul_of_nonneg_right order (mul_nonneg w dn)
  grind

theorem dense_weights {B C D W U : R} (dn : 0 < D)
    (order : D ≤ C) (top : C ≤ B) (unit : B+C+D=U)
    (cut : C ≤ 18*D) (weight : W*B*C*D=B*C+B*D+C*D) :
    W*B*C ≤ 20*U ∧ W*B*D ≤ 3*U ∧ W*C*D ≤ 3*U := by
  have bn : 0 ≤ B := by grind
  have cn : 0 ≤ C := by grind
  have nd : 0 ≤ D := by grind
  have := mul_le_mul_of_nonneg_left cut bn
  have := mul_le_mul_of_nonneg_left order bn
  have := mul_le_mul_of_nonneg_left top nd
  have := mul_le_mul_of_nonneg_left top cn
  have := mul_le_mul_of_nonneg_left order cn
  have := congrArg (fun s => s*D) unit
  have := congrArg (fun s => s*C) unit
  have := congrArg (fun s => s*B) unit
  have := sq D
  have := sq B
  have := sq C
  have := mul_nonneg cn nd
  have := mul_nonneg bn nd
  have := mul_nonneg bn cn
  refine ⟨?_,?_,?_⟩
  · by_cases bad : 20*U < W*B*C
    · have := mul_lt_mul_of_pos_right bad dn
      grind
    · grind
  · by_cases bad : 3*U < W*B*D
    · have := mul_lt_mul_of_pos_right bad (show 0 < C by grind)
      grind
    · grind
  · by_cases bad : 3*U < W*C*D
    · have := mul_lt_mul_of_pos_right bad (show 0 < B by grind)
      grind
    · grind

theorem matched_pairs {B C D x y z U : R} (unit : B+C+D=U)
    (xy : 4*x ≤ B*B) (yz : 4*y ≤ C*C) (xz : 4*z ≤ D*D)
    (bn : 0 ≤ B) (cn : 0 ≤ C) (dn : 0 ≤ D) :
    4*(x+y+z) ≤ U*U := by
  have := mul_nonneg bn cn
  have := mul_nonneg bn dn
  have := mul_nonneg cn dn
  have := congrArg (fun a => a*a) unit
  grind

theorem minor_root {b l e r w U L δ : R} (bp : 0 < b)
    (lp : 0 < l) (bl : l ≤ b) (rn : 0 ≤ r) (hi : r ≤ w)
    (un : 0 ≤ U) (lim : U ≤ L) (dn : 0 ≤ δ)
    (err : 2*b*(e*e) ≤ r*(U*U)) (root : w*(L*L) ≤ 2*l*(δ*δ)) :
    e ≤ δ := by
  have := mono rn (sq U) hi (mono un un lim lim)
  have := mul_le_mul_of_nonneg_right bl (sq δ)
  have := mul_le_mul_of_nonneg_right bl (sq e)
  by_cases bad : δ < e
  · have := mul_pos (show 0 < e-δ by grind) (show 0 < e+δ by grind)
    have := mul_lt_mul_of_pos_left (show δ*δ < e*e by grind) bp
    have := mul_lt_mul_of_pos_left (show δ*δ < e*e by grind) lp
    grind
  · grind

theorem scaled_charge {U t E V R₀ : R} (pos : 0 < U) (scale : t*t=U)
    (pooledBound : (t*E)*(t*E) ≤ U*V*R₀) : E*E ≤ V*R₀ := by
  have := congrArg (fun a => a*(E*E)) scale
  by_cases bad : V*R₀ < E*E
  · have := mul_lt_mul_of_pos_left bad pos
    grind
  · grind

end PairRefinement
