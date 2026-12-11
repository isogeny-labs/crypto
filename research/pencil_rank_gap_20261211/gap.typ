#set page(paper:"a4",margin:(x:18mm,y:18mm),footer:context [
  #set text(size:9pt,fill:rgb("#386165"))
  Isogeny Labs · Plane pencils · Mathematical note #h(1fr) #counter(page).display() / 2
])
#set text(font:"Libertinus Serif",size:11pt,fill:rgb("#172f48"))
#set par(leading:0.6em)
#let teal = rgb("#126862")
#let head(t) = block(above:10pt,below:4pt,text(size:14pt,weight:"bold",fill:teal,t))
#let src = "https://github.com/isogeny-labs/crypto/blob/87435f234c897ce491371f862d340c36ce209180/research/pencil_rank_gap_20261211/"
#let ref(path,t) = link(src+path,text(fill:teal,underline(t)))
#text(size:10pt,weight:"bold",fill:teal)[COMPUTATIONAL ALGEBRA    /    11 DECEMBER 2026    /    PR 7831]
#v(6pt)
#text(size:23pt,weight:"bold")[A quadratic cost gap for the same plane pencil]
#v(5pt)
#block(fill:rgb("#eaf4f3"),inset:10pt,radius:3pt)[
*Theorem.* Over prime fields of characteristic $p>d$ the worst ratio $Q_d$ between the three specified presentations for computing a plane complete intersection's base Hilbert function satisfies
$ 2/27 - o(1) <= Q_d / d^2 <= 71/21 + o(1). $
The result holds uniformly in $p$ for the normalized dense elimination algorithm below, including the cost of discovering and checking the change of coordinates.
]
#head[1. The problem and the cost model]
Let $F,G$ be coprime ternary forms of degree $d>=3$ defining a reduced projective complete intersection with geometrically smooth generic pencil member. Use the same ordered input arrays for each policy. Either retain the pair, replace $G$ by $F+G$, or center $G$ as on page 2. Report the quotient dimensions in every degree from zero through $2d-2$.

For $n=d+k$, put $W=binom(n+2,2)$, $B=binom(k+2,2)$ and $R=2B$. In descending lexicographic order $X>Y>Z$, take the $B$ degree-$k$ monomial multiples of $F$, then those of $G$. Each coefficient row has length $W$. If $A F+C G=0$ then $F$ divides $C$, so $k<d$ forces $A=C=0$. The rank is $R$ and the Hilbert value is $W-R$. Below degree $d$ the entire space survives.

Scan left to right. At a nonzero entry with an existing pivot subtract the entry times the normalized pivot on the inclusive suffix. Otherwise normalize the new pivot by one inversion and scale that whole suffix. Check each pivot prefix, pivot unit and final dimension. Charge additions, subtractions, multiplications and inversions at unit weight. Comparisons are tallied separately. Indexing, allocation, serialization and the external audit of the input promises are outside this field model.
#head[2. A uniform upper bound on the ratio]
The $R$ pivot positions are distinct. Even the $R$ rightmost suffixes require $R(R+1)/2$ multiplications to normalize. At most $R(R-1)/2$ eliminations cost at most $2W$ each. Including normalization, the per-degree upper bound is $R^2 W+R$. Conversions add $O(d^3)$ overall. The peak rank table uses $Theta(d^4)$ field slots.

Sum from $k=0$ to $d-2$. For $t=k/d$ the leading terms of $R$ and $W$ are $d^2 t^2$ and $d^2 (1+t)^2/2$. The polynomial sums give
$ (1/2 integral_0^1 t^4 dif t) d^5 + O(d^4) <= C <= (1/2 integral_0^1 t^4 (1+t)^2 dif t) d^7 + O(d^6). $
The leading coefficients are $1/10$ and $71/210$. Taking the ratio gives the stated upper bound. The Hilbert formula itself is inexpensive when the promises are known. The bound describes this particular elimination routine.
#pagebreak()
#text(size:19pt,weight:"bold")[The family that forces repeated eliminations]
#v(5pt)
Use $F=X^d-Z^d$ and $G=(X+Y+Z)^d-Z^d$. In coordinates $X,U=X+Y+Z,Z$ the base has equations $X^d=U^d=Z^d$. All $d^2$ geometric points are simple in the chart $Z=1$. The member $s X^d+t U^d-(s+t)Z^d$ is smooth when $s t (s+t) != 0$ by the gradient criterion. This verifies the promises throughout the family.
#head[3. Counting nonzero entries that force reductions]
In degree $d+k$ the first $B$ columns consist of the multiples of $X^d$. Each first-generator pivot has one tail entry outside this block. Each second-generator row clears the entire block before it can acquire a new pivot.
#block(fill:rgb("#f3f6fa"),inset:9pt,radius:3pt)[
  #grid(columns:(1fr,1.7fr),gutter:4pt,
    align(center)[*First B columns*],align(center)[*Remaining W − B columns*],
    block(width:100%,fill:teal,inset:6pt,align(center,text(fill:white)[Identity pivots])),
    block(width:100%,fill:rgb("#dce6f0"),inset:6pt,align(center)[One tail per first-generator row]),
    block(width:100%,fill:rgb("#eac887"),inset:6pt,align(center)[Nonzero hits]),
    block(width:100%,fill:rgb("#dce6f0"),inset:6pt,align(center)[Targets of elimination updates])
  )
  #v(3pt)
  #text(size:9.5pt)[Symbolic Macaulay matrix before reduction. An update clears exactly one first-block entry and changes only its tail outside that block.]
]
For multiplier $X^a Y^b Z^c$, a term $X^(d-i-j) Y^i Z^j$ of $G$ hits this block exactly when $i+j<=a$. Its multinomial coefficient survives because $p>d$. The deleted $Z^d$ term never qualifies. Thus the exact hit count and lower bound are
$ H_k=sum_(a=0)^k (k-a+1) binom(a+2,2)=binom(k+4,4), quad C_"given" >= sum_(k=0)^(d-2) 2 (W-B+1) H_k . $
Convolving the coefficients of $(1-z)^(-2)$ and $(1-z)^(-3)$ gives the identity. The lower bound has leading coefficient $integral_0^1 (1+2t)t^4/24 dif t=1/45$ on $d^7$.
#head[4. Recovering the efficient presentation from coefficients]
Divide the coefficients of $X Y^(d-1)$ and $Y^(d-1)Z$ in $G$ by $d$ times its $Y^d$ coefficient. On a zero denominator retain the input and charge the attempt. Here both ratios are one. Substitute $Y-X-Z$ for $Y$ and check by reversing both shifts. A shift on one form uses $T=binom(d+2,3)$ triangular multiply-adds. Eight shifts and the selector cost $16T+6$. Rebasing by addition costs $2 binom(d+2,2)$ including the inverse check.

The centered leading multiples are disjoint because $n<2d$. In zero-based lex order put $J(x,z)=binom(n-x+1,2)+z$. The cost per multiplier is $2+2W-J(a+d,c)-J(a,c)$. Summing, with $u=(k-a)/d$, gives a leading coefficient on $d^5$ of
$ integral_0^1 integral_0^t u ((1+t)^2 - (u^2+(1+u)^2)/2) dif u dif t = 3/10 . $
The factor $u$ comes from the $k-a+1$ choices of $c$. Dividing the two leading bounds gives $2/27$. This is a worst-case construction. No fixed-characteristic lower bound or generic-case frequency is assumed.

#text(size:9pt)[#ref("PROTOCOL.md","Specification") · #ref("verify.rs","Dense kernel") · #ref("check.rs","Sparse checker") · #ref("README.md","Geometry and detailed derivation") · All bounds are analytic.]
