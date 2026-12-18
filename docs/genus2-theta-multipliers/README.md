# A polarization multiplier at p = 1,638,609,503 under explicit geometric hypotheses

16 December 2026 · [Underlying surface](../genus2-theta-fixed/README.md) · [Theta cosets](../genus2-theta-cosets/README.md) · [Witness](Witness.lean) · [Ordinary conductor](Conductor.lean) · [Prym equations](Endpoint.lean) · [Ordinary coordinates](Jordan.lean) · [Frobenius](Frobenius.lean) · [Twist](Twist.lean) · [Orbits](Orbit.lean) · [Divisors](Divisors.lean) · [Point divisors](PointAction.lean) · [Local orders](LocalRings.lean) · [Frobenius on functions](SheetAction.lean) · [Pullback character](Character.lean) · [Separation](Separation.lean) · [Elliptic bases](Elliptic.lean) · [Quaternion action](Quaternion.lean) · [Elliptic centralizer](Central.lean) · [Torsion counts](Torsion.lean) · [Return through factors](Transit.lean) · [Target counts](TargetCounts.lean) · [Constructing the restriction](Restriction.lean) · [Competing maps](Intersection.lean) · [Ordinary surface](Surface.lean) · [Trace pair](SevenFactor.lean) · [Image group](SevenImage.lean) · [Basis](Basis.lean) · [Ordinary action](Ordinary.lean) · [Adjoints](Adjoint.lean) · [Division by six](Sixth.lean) · [Ambient map](Ambient.lean) · [Rationality](Rationality.lean) · [Pullback](Pullback.lean) · [Return map](Clearing.lean) · [Sections](Sections.lean) · [Descent](Descent.lean) · [Order restriction](Order.lean) · [Axiom output](lean-check.txt) · [Native check](check.rs)

**The matrix bound $c\ge p+1$ is sharp.** Take $p=q=1638609503$ and the maximal ordinary elliptic order of discriminant $-401292123$ over $\mathbb F_{q^2}$ with trace $3-2q$. Under the [geometric hypotheses](#remaining-geometric-inputs) for the two full diagonal genus-four Jacobians, the least positive integer $c$ in
```math
f^\vee\lambda_{\rm target}f=c\lambda_{\rm source}
```
is $1638609504$ in either direction. The degree is $c^4$. This calculation concerns one isogeny class. The [explicit ordinary elliptic equation](ModelExample.lean) supplies a candidate factor. The two genus-four Jacobians and their principal polarizations still require geometric realization. [pcc:unverified]

Lean proves the exact minimum in the integral matrix problem. The [combined theorem](Minimum.lean) constructs a morphism and proves minimality under the [geometric cover and restriction laws](#what-the-combined-lean-theorem-proves). The verification of those geometric inputs on the actual varieties remains open. See the [proof map](#proof-map-and-scope).

## How the example was found

Write $4q-3=RM^2$ with $R=dg^2$, $d$ squarefree and $g$ the actual elliptic conductor. The Prym condition below requires $z^2=2p+3$. In prime degree use an ordinary numerator $2a+2b\sqrt{-R}$ of norm $3(p+1)$. Eliminating $R$ and $p$ leaves
```math
(3M^2-16b^2)z^2-8M^2a^2=3M^2-72b^2 .
```
A continued fraction search suggested $M=7$, $b=2$, $z=57247$, $a=26342$. Only substitution is needed. The [witness](Witness.lean) verifies
```math
\begin{aligned}
p&=(57247^2-3)/2,\qquad 4p-3=7^2 R,\qquad R=133764041=17\cdot1873\cdot4201,\\
52684^2+16R&=3(p+1).
\end{aligned}
```
All four asserted primes pass a kernel-checked divisor test. The trace $t=3-2p$ is prime to $p$ and $t^2-4p^2=-3R\cdot7^2$. Since $-3R$ is squarefree and $1\bmod4$, this is conductor seven inside the maximal order. [Waterhouse, Theorems 4.1 and 4.2](https://www.numdam.org/article/ASENS_1969_4_2_4_521_0.pdf#page=17) give an ordinary $E/\mathbb F_{p^2}$ with this trace and maximal order. It has $j\ne0$ since the quadratic field differs from the Eisenstein field. Thus the [smooth theta construction](../genus2-theta-fixed/README.md) applies. The necessary conductor bound excludes the other order, $g=7$, at this field size.

### A direct certificate for the ordinary factor

Work with $i^2=-1$ and write $(u,v)$ for $u+vi$. Set $Q=p^2$ throughout this subsection. The [equation and point data](ModelExample.lean) give the curve $E:y^2=x^3+Ax+B$ and the auxiliary equation $D_0y^2=x^3+Ax+B$ with
```math
A=(821621176,648831708),\quad B=(1209143597,866653227),\quad D_0=(2,1),\quad j=(1637649463,917759640).
```
The subscript distinguishes the twist coefficient from the positive discriminant parameter $D$ below. [ModelEquation](ModelEquation.lean) checks smoothness in all three projective charts at once. If a singular projective triple has $z=0$, the equation and its $z$ derivative force $x=y=0$. Otherwise the $y$ derivative forces $y=0$, and eliminating $A z^2,B z^3$ contradicts the nonzero discriminant. The certificate checks the $j$ formula by cross multiplication and proves $A^Q=A$, $B^Q=B$, $j^Q=j$ and $j^p\ne j$. It also checks that $-1$ has no square root fixed by the $p$-power map.

**Where the numbers came from.** The local catalogue had no entry for this characteristic. The search used PARI/GP 2.17.3 to form the class polynomial for $-401292123$, reduce it modulo $p$ and choose a root of the quadratic factor $X^2+1920080X+1327075910$. The [certificate](ModelExample.lean) is independent of the polynomial, of the root selection and of the class number. Replay needs only the project Lean files. The [native check](model.rs) uses a separate projective calculation.

**The sign of the points.** Choose $w^2=D_0$. Binary powering gives $D_0^{(Q-1)/2}=-1$, so $w^Q=-w$. A checked point $(x,y)$ of the auxiliary equation has $x^Q=x$, $y^Q=y$. Its image $(x,wy)$ on $E$ goes to its negative under $\pi$, the $Q$-power Frobenius. [ModelField](ModelField.lean) verifies each tangent and secant, including the denominator inverse. A `true` step doubles and a `false` step adds the starting point. [ModelLines](ModelLines.lean) derives these operations from the vanishing of the Abel sums of line sections. After removing the first linear factor of the restricted cubic, the secant relation or the tangent equation gives the second root of the original cubic with its multiplicity. Each chain ends at its negative. The row on the original equation uses $D_0=1$ and supplies a nonzero three-point.

**Forcing the trace.** [ModelAxes](ModelAxes.lean) uses the elliptic degree law for $\pi$ and its shifts. Expanding the law for $\pi+1$ gives $\pi+\pi^\dagger=[T]$. A certified order-seven point and seventh preimages prove that a scalar killing the group must vanish, by repeated division by seven. The nonnegative degrees of $\pi+[p]$ and $\pi-[p]$ give $-2p\le T\le2p$. The polynomial and the bounds are conclusions in this proof path.

On each of the three signed points of prime order $7,23539,51673$, the relation $\pi^\dagger\pi=[Q]$ gives $[Q+1+T]x=0$. [ModelTrace](ModelTrace.lean) verifies primality by bounded division, proves divisibility of annihilators and combines the three congruences. The modulus $8\,514\,315\,229$ exceeds the interval width $6\,554\,438\,012$. Hence $T=3-2p$. This argument does not require the cardinality of either curve as input.

**Recovering the product.** Write the second summand in coordinates transported by the relative Frobenius. The exchange is $F(x,y)=(\pi y,x)$, the first projection is $P(x,y)=(x,0)$ and $V(x,y)=(py,p\pi^{-1}x)$. The two seven-points in the certificate are independent. Three certified nonzero differences of abscissas separate the second from the first and its doubles and triples, including either sign. The 49 combinations exhaust the first axis by the geometric torsion bound proved below. Thus $F^2$ negates the entire projected seven-torsion, exactly the test of [SevenFactor](SevenFactor.lean). [ModelGraph](ModelGraph.lean) identifies the image of $([7],B)$ with the graph of the resulting generator $\lambda$. Indeed $([7]x,Bx)=(7x,\lambda(7x))$, and every first coordinate occurs. The inverse to the first projection intertwines all four operators. **Example.product** shows this inverse is regular under the product model with the frame for multiplication by seven on the source. It derives the component and generator adjoints using the same projection. This direct route avoids the separate weighted divisor assumption for the image. [ModelProof](ModelProof.lean) derives both trace identities and compatible Jordan labels on the same product group.

**The chord group.** [ModelChord](ModelChord.lean) represents the origin and the affine solutions of the displayed equation. The coefficients of the restricted cubic determine a unique sum. At a repeated abscissa they force the tangent equation, and smoothness excludes a zero derivative of the cubic at a point with $y=0$. A vertical tangent gives the origin as the sum.

[ModelGroup](ModelGroup.lean) proves associativity directly. Consider lines of slopes $m,n$ through the middle point $(u,v)$, with outer abscissas $x,w$ and third abscissas $z,r$. If $m\ne n$, take $(n-m)H=w-x$. Subtracting the restrictions after removing their common root $u$ gives
```math
H(w-z)=(m+n)(w-u)+2v.
```
The next chord has slope $H-m$. Its three roots are $z,w,D$ with $D=u+H^2-H(m+n)$. Reversing the outer points gives slope $H-n$ and the same ordinate at $D$. These are polynomial identities, so no step divides by a root difference. For equal slopes the lines coincide. Either the outer points agree or both iterated sums vanish. The proof handles inverse pairs and infinity separately.

[ModelRealized](ModelRealized.lean) constructs **Cubic.sections** on this group, including the vertical and oblique identities with multiplicity. **Example.Realized.trace**, **both** and **product** specialize the earlier results to the same points and coordinate power map. Here the Abel map on curve points sends the chosen origin to zero. The divisor-class comparison below uses the same points and group law.

**Frobenius on points.** [ModelPower](ModelPower.lean) uses the exact characteristic. Weighting the $i$th term of the binomial expansion by $i$ makes it a multiple of $p$ in row $p$. This kills every interior term. Applying the power law twice gives additivity of $t\mapsto t^Q$. [ModelAction](ModelAction.lean) proves the equation holds after powering exactly when it held before, so the off-curve fallback is unreachable. Powering the three coefficients of each restricted line preserves addition with multiplicities. Over a perfect field the existence of $p$th roots gives surjectivity. [ModelCoordinate](ModelCoordinate.lean) also exhibits a nonzero seven-point sent to its negative. Thus the action differs from the identity over a field containing the required roots.

**Two shifts suffice.** On this point group set $V=[Q]\pi^{-1}$. [ModelShift](ModelShift.lean) proves both norm identities and uniqueness from $V\pi=[Q]$. The [degree proof](DegreeResult.lean) below supplies the following identities at $n=p$ and $n=1-p$ with nonnegative integers $d_n$.

```math
(V+[n])(\pi+[n])=[d_n].
```

Subtracting $[Q+n^2]$ gives $[n](\pi+V)=[r_n]$ with $r_n=d_n-Q-n^2$. Adding both equations gives $\pi+V=[T]$ for $T=r_p+r_{1-p}$. Seventh preimages and the seven-point imply scalar faithfulness, hence $r_p=pT$. Positivity gives $T\ge -2p$ and $(p-1)T\le2p(p-1)+1$. Since $T$ is integral and $p>2$, this gives $T\le2p$. Completing the square now gives $Q+n^2+nT\ge0$ for every integral shift. This argument establishes the full **Degrees** interface under the two identities and seventh preimages.

**Geometric division.** [ModelQuotient](ModelQuotient.lean) represents the origin by $(X:0)$ with $X\ne0$ and each affine point by $(xZ:Z)$ with $Z\ne0$. Doubling uses the tangent equation. For two points whose difference is affine with abscissa $t$, the sum has denominator $(XW-UZ)^2$ in terms of their coordinates $(X:Z),(U:W)$. The proof includes vertical tangents, opposite points, intermediate origins and rescaling. A zero denominator always has nonzero numerator.

[ModelHorner](ModelHorner.lean) counts distinct roots by dividing off one linear factor at a time. [ModelLeading](ModelLeading.lean) tracks the leading term before evaluating at any field element. For the abscissa of $nP$, write the pair as $(N_n(t):D_n(t))$ with $t=x(P)$. Doubling gives the rows for $2$ and $4$. Use the difference $P$ for $2P+P$ and $4P+3P$.

| $n$ | Leading term of $N_n$ | Leading term of $D_n$ | Leading term before squaring the cross difference |
| --- | --- | --- | --- |
| $2$ | $t^4$ | $4t^3$ | |
| $3$ | $t^9$ | $9t^8$ | $-3t^4$ |
| $4$ | $t^{16}$ | $16t^{15}$ | |
| $7$ | $t^{49}$ | $49t^{48}$ | $-7t^{24}$ |

For an affine target of abscissa $u$, [ModelDivision](ModelDivision.lean) solves $N_n(t)-uD_n(t)=0$ over algebraically closed constants. The polynomial is monic of positive degree. Lift a root to the cubic by choosing an ordinate. The two coordinates cannot both vanish, so the multiple is affine with abscissa $u$. Changing the sign if needed gives the required point. The origin has itself as a preimage.

**Torsion and Frobenius.** [ModelBounds](ModelBounds.lean) uses at most two ordinates per root of the unsquared denominator factor. Including the origin gives $2\cdot4+1=9$ and $2\cdot24+1=49$. In [ModelGeometric](ModelGeometric.lean) the nine-point bound on each axis gives at most 81 three-torsion points on the product and carries over to the image. The two certified seven-points generate 49 distinct labels. **Geometric.labels** proves they exhaust the kernel, **onSeven** proves $\pi=-1$ on that kernel and **exchangeFour** proves $F^4=1$ on the whole product seven-torsion. These conclusions use neither degree identity nor the trace theorem.

**Degree of an abscissa pair.** Over algebraically closed constants, [DegreeRegular](DegreeRegular.lean) writes a map generically as the origin or as $(A(x),yB(x))$ with rational $A,B$. The secant and tangent formulas preserve this form. [DegreeFraction](DegreeFraction.lean) strips common roots and zero leading pairs. A chart has two polynomials of degree at most $d$, a nonzero pair of leading coefficients at degree $d$ and no common finite zero. It only needs to agree with the point map outside finitely many abscissas. [DegreeTuple](DegreeTuple.lean) proves that proportional reduced tuples have equal degree. It divides two distinguished entries at each root while keeping the original tuples available to test nonvanishing. [DegreeZero](DegreeZero.lean) uses translation to prove that an additive map of degree zero vanishes everywhere. [DegreeCompose](DegreeCompose.lean) proves the product law by homogeneous substitution for positive inner degree. [DegreeActual](DegreeActual.lean) handles the constant case.

**The parallelogram.** [DegreeSymmetric](DegreeSymmetric.lean) computes the unordered pair of abscissas of the sum and difference. For inputs $(X:Z),(U:W)$ let $S=XW+UZ$. For outputs $(L:M),(N:D)$ it proves proportionality of
```math
((XU-aZW)^2-4bZWS,\quad 2(XU+aZW)S+4b(ZW)^2,\quad (XW-UZ)^2)
\qquad\text{and}\qquad(LN,LD+MN,MD).
```
The triple works for equal abscissas and for either or both origins. [DegreeForms](DegreeForms.lean) proves both triples are reduced, including at infinity. Comparing degrees gives $d(F+G)+d(F-G)=2d(F)+2d(G)$.

**From degrees to scalars.** [DegreeQuadratic](DegreeQuadratic.lean) derives bilinearity of $B(F,G)=d(F+G)-d(F)-d(G)$. [DegreeSpan](DegreeSpan.lean) evaluates formal integer combinations of $I,\pi,\pi^2$ on points. Put $T=B(\pi,I)$. Composition gives $d(\pi^2)=Q^2$, $d(\pi^2-I)=d(\pi-I)d(\pi+I)$ and $d(\pi^2+\pi)=Qd(\pi+I)$. The quadratic identity then gives $d(\pi^2+[Q]-[T]\pi)=0$. Surjectivity and $V\pi=[Q]$ imply $\pi+V=[T]$. Now $d(\pi+[n])=Q+n^2+nT$ supplies the required nonnegative scalar for every integer $n$. [DegreeActual](DegreeActual.lean) supplies the charts and all degree laws for this action. The value of $T$ enters only in the subsequent trace calculation.

**Scope of the result.** [DegreeResult](DegreeResult.lean) proves **Example.Geometric.shift** and supplies **Shifts**. With the specified field data, characteristic and algebraic closure, **curveTrace** gives $T=3-2p$ and **curveBoth** gives the two conjugate labels on the common point group. [factorProduct](PicardProduct.lean) instantiates the product and frame inputs of **curveProduct** using [actualCover](ScalarProduct.lean). [The direct line-bundle argument](#line-bundles-on-the-ordinary-product) proves both pullback identities for the generator and component. Transport to the actual covers remains open.

**Independent degree checks.** [The Rust tests](model.rs) check the triple on 4,836 ordered pairs with 210 zero cross differences. They include both conjugates and a synthetic curve with a point of order two. Negating a nonzero $b$ or dropping the middle coefficient changes the result on test inputs. For all 152 smooth short equations over the fields of sizes 7 and 11, a separate enumeration counts the fixed and anti-fixed points and all points over the quadratic extension. It verifies the product formula for $\pi^2-I$, rejects a trace increased by one and distinguishes squaring either factor when the trace is nonzero.

**Simple poles and point classes.** [PicardPlane](PicardPlane.lean) works with polynomial ratios on affine charts. Equality of rational functions means agreement outside finitely many abscissas on both ordinates. [PicardAffine](PicardAffine.lean) starts from a local ratio with denominator nonzero at each affine point. It clears a global denominator one root at a time and obtains $A(x)+yB(x)$ with polynomial coefficients. If the root is ramified, evaluation alone only forces $A$ to vanish there. The second coefficient in the cross product modulo $y^2-(x^3+ax+b)$ forces $B$ to vanish too.

On the chart $Y\ne0$ write $w=X/Y$, $z=Z/Y$. **SimpleAtOrigin** requires $wf$ to have a polynomial quotient with denominator nonzero at $(0,0)$. [PicardInfinity](PicardInfinity.lean) substitutes $x=s^2$, $y=vs^3$, $st=1$ so $v^2=1+at^4+bt^6$. [PicardPeak](PicardPeak.lean) separates the even leading weight of $A$ from the odd weight of $yB$. A nonconstant expression would have weight at least two. Clearing powers and evaluating at $(t,v)=(0,1)$ contradicts regularity of $wf$. Thus [originCriterion](PicardPole.lean) characterizes exactly the constants among affine-regular functions. **noPointZero** excludes a finite local zero for a generically nonzero such function. The principal-divisor proof below uses this exclusion.

[The independent local tests](model.rs) expand $z=w^3+awz^2+bz^3$ through degree 19 on each conjugate, testing 512 subsets of the monomials in $A(x)+yB(x)$ with $\deg A\le4,\deg B\le3$. Allowing a double pole admits $x$. At the ramified point $(0,0)$ of $y^2=x^3+x$, the parameter $y$ distinguishes $y/x$ from the regular quotient $y^2/x$.

### Principal divisors and Frobenius pullback on the two cubics

**Local equations.** [PicardGerm](PicardGerm.lean) uses one nonzero rational function, represented by a polynomial ratio on a cofinite open. Its order at a point is $i$ if it is the $i$th power of a local parameter times a quotient of two polynomials nonvanishing there. [PicardParameter](PicardParameter.lean) proves uniqueness of the order. [PicardLocal](PicardLocal.lean) proves that the parameter generates the functions vanishing in the chart's local ring. At $(u,v)$ use $x-u$ if $v\ne0$ and $y$ if $v=0$. At infinity use $w=X/Y$. Here $z=Z/Y$ satisfies $z(1-awz-bz^2)=w^3$.

**Criterion.** [Vertical lines](PicardVertical.lean) have a double pole at infinity. A ramified vertical has a double zero. [Oblique lines](PicardSlant.lean) have a triple pole at infinity. At nonzero ordinates the opposite line factor is a unit, so root multiplicity in the restricted cubic gives the order, including tangents and flexes. A nonvertical line through a ramified point has order one there.

[PicardPrincipal](PicardPrincipal.lean) combines the line functions to exhibit a principal divisor $(P)+(R)-(P+R)-(O)$, including the inverse and origin cases. [DivZero.criterion](PicardDivisor.lean) treats an arbitrary difference of two equally long lists with repetitions. If its signed chord sum is $S$, the divisor differs from $(S)-(O)$ by a principal divisor. When $S$ is finite, a function for the remaining divisor would contradict **noPointZero**. Conversely, when $S=O$, the constructed line ratios suffice. [PicardClasses](PicardClasses.lean) takes the quotient by principal differences and proves that $P\mapsto[(P)-(O)]$ and the chord sum are inverse additive maps. This computes degree-zero classes over the closed field.

**Two powers.** [PicardSubstitution](PicardSubstitution.lean) proves that raising affine coordinates to an additive power $n$ pulls the target parameter back to the $n$th power of the source parameter. [PicardPullback](PicardPullback.lean) repeats each unique geometric preimage $n$ times and shows this preserves principal differences. At $n=Q=p^2$, [PicardResult](PicardResult.lean) identifies the resulting map on all classes with $[Q]\pi^{-1}$. It also proves the identity in the convention $P\mapsto[(-P)-(O)]$.

At $n=p$, [PicardRelative](PicardRelative.lean) constructs the coordinate maps in both directions between the displayed equation and its coefficient conjugate. [PicardFactor](PicardFactor.lean) checks the multiplicities and composition. Identifying the second axis by the forward relative Frobenius, [PicardExchange](PicardExchange.lean) identifies the two signed factor classes with the point axes. Pulling back the exchanged classes acts by $(x,y)\mapsto([p]y,[p]\pi^{-1}x)$. Both composites with exchange are multiplication by $p$. The corresponding map for the first projection is the first projection.

### Product charts and the scope of the pairing law

[ProductAtlas](ProductAtlas.lean) defines opens locally by polynomial nonvanishing and sections by local polynomial ratios. [ProductCharts](ProductCharts.lean) uses both $Z\ne0$ and $Y\ne0$ on each equation. In the latter chart the coordinates are $(X/Y,Z/Y)$, with $(0,0)$ at infinity. For axes $(x,y)$ the points on the two equations are $(x,Fy)$, where $F$ is relative Frobenius. Exchange sends these points to $(\bar F(Fy),Fx)$. Each input chart pulls back by switching factors and taking coordinate $p$th powers. Projection fixes the first chart and has constant second point $O$. **swapReg** and **projReg** prove regularity on this specific space.

**Why restrict the pairing law?** The earlier [Square](https://github.com/isogeny-labs/crypto/blob/18e4d03eec954682c27325199e04d2301a211a6e/docs/genus2-theta-multipliers/ImageSpace.lean) allowed any source **Space**. [PairTest.collapse](PairTest.lean) takes the source whose opens are pulled back by one projection or the other, with all functions allowed. Both projections are regular. Universal pairing and regular addition would make the preimage of every open under addition a cylinder. Testing $(0,x)$ and $(x,0)$ then forces each nonempty open to contain every point. **noUniversal** contradicts this on the product charts using the first affine chart and a nonzero seven-point. This rules out the old hypothesis and leaves the endpoint question open.

The [revised Square](ImageSpace.lean) uses only the ambient variety and its square as sources. The component maps on the induced image are restrictions of maps on the square. **PairTest.strict** separates the two interfaces on discrete spaces. That example tests the interface only.

**Pairing on the four factors.** [ProductLocal](ProductLocal.lean) proves closure of local fractions under arithmetic, including inversion where the value is nonzero. [ProductMaps](ProductMaps.lean) uses changes of chart to test regularity in any source chart containing the point. On an overlap the two coordinates change by
$
(u,v)\longmapsto (u/v,1/v).
$
[ProductOverlap](ProductOverlap.lean) proves both directions, including the test $v\ne0$, on each factor. [ProductPair](ProductPair.lean) takes independent charts on the factors. It permits polynomials mixing variables from both. The two maps to the factors can be tested in the same source chart, proving regularity of the pair. This works for both sources of the revised pairing law.

### Regularity of addition on the product

[AddLine](AddLine.lean) uses either of two representatives for the slope numerator and denominator at finite inputs $(x,y),(u,v)$,
$
(N,D)=(y-v,x-u)\quad\text{or}\quad (x^2+xu+u^2+a,y+v).
$
Smoothness guarantees that at least one pair is nonzero. The line-section identities prove $N=Dm$ for any nonvertical chord or tangent of slope $m$. When $D\ne0$ the sum has coordinates $(z,m(u-z)-v)$ with $z=m^2-x-u$. When $D=0$ use $r=D/N$, $B=1-(x+u)r^2$ and $E=ur^2-B-vr^3$. The coordinates in the origin chart are $(rB/E,r^3/E)$. At the vertical line $E=-1$ and this gives the origin, including for a vertical tangent.

**One input at infinity.** Write $(w,s)=(X/Y,Z/Y)$ there and keep $(u,v)$ finite. [AddInfinity](AddInfinity.lean) sets
$
A=1-vs,\qquad r=(w-us)/A,\qquad t=s/A,\qquad
C=r(3u^2+a)-2v,\qquad E=1-3ur^2-Ct.
$
Both denominators are one at infinity. On this neighborhood the output is $(u+rd,-(v+d))$ for $d=C/E$. For a finite first input the line equation is $X=u+r(Y-v)$ in affine coordinates. The chord identities give $E(mz+c-v)=C$ at the third intersection. Evaluating at infinity gives $d=-2v$ and the output $(u,v)$.

**From formulas to maps.** [AddPatch](AddPatch.lean) and [AddFinite](AddFinite.lean) restrict to neighborhoods where each chosen denominator stays nonzero. [AddComplete](AddComplete.lean) handles two inputs at infinity by translating them by opposite fixed affine points. Associativity cancels the translations. [addReg and actualSquare](AddProduct.lean) apply this argument to both factors. The second uses additivity of relative Frobenius in the forward direction. [ProductGroup](ProductGroup.lean) now gives every integer multiplication map. The proof of scalar descent and the remaining geometric adjunction requirements are described below.

**Independent sums.** [chart_sums](model.rs) checks each of 2,401 ordered pairs on the seven-torsion grid of each monic twist against homogeneous Jacobian addition. It also checks the three-point subgroup on the original equations and vertical tangencies on separate smooth cubics with a rational point of order two. On each conjugate the formulas pass 4,466 direct, 4,572 reciprocal and 4,518 mixed evaluations, counting overlaps. The test detects 48 wrong tangent signs and 4,466 altered denominators on each side.

**Independent chart checks.** [classes.rs](classes.rs) checks both projections and addition on the quotient by the line relations for each conjugate. The complement of zero pulls back to a cylinder for either projection and misses exactly one point in every row and column for addition. [model.rs](model.rs) reads both charts from rescaled homogeneous representatives on the two quartic models, including infinity. It compares the exchanged and projected coordinates and rejects dropping the power or retaining the second coordinate on mixed inputs. For both conjugates the tests also enumerate the two synthetic charts independently and match projective triples by cross multiplication. The synthetic and quartic tests reject changing the transition denominator from $v$ to $v+1$ in both directions on the overlap.

**Independent controls.** [classes.rs](classes.rs) uses seven synthetic conjugate pairs over the field of size 49. Integer row elimination with the 6,382 split-line relations distinguishes all point differences from the origin on each equation. The tests remove a multiplicity in 686 cases and reverse a sign in 6,350 cases. Each mutation decreases the index. A separate local series lift through degree seven checks the restricted line multiplicities, including eight finite flexes, and the order of pulled-back parameters on both charts. On the actual two equations, [model.rs](model.rs) evaluates both relative powers on mixed quartic points. It checks both norm composites and the quadratic-field pullback and detects using the forward power in place of its inverse or changing the multiplicity.

**Independent division checks.** [The Rust tests](model.rs) compare homogeneous formulas with projective sums on 299 affine inputs and test doubling at the origin. On each conjugate twist the 48 nonzero seven-points give 24 pairs of opposite ordinates. Multiplying the corresponding linear factors, with leading coefficient $-7$, reproduces the cross difference at 51 inputs. Dropping one root fails at that abscissa. Forward differences check the leading terms independently.

**Quartic check.** [The Rust check](model.rs) adjoins a square root of the twist coefficient for each conjugate. It takes sums of fixed and anti-invariant points, evaluates $\pi$ by exponentiation, verifies both norm composites and compares both shifts against the predicted scalars. Substituting the identity for Frobenius or incrementing a scalar fails on every mixed sample. This finite check supplies no universal degree identity.

**Independent checks.** The Rust test **conjugate_models** works on the monic twist after rescaling the coordinates by $D_0,D_0^2$. It checks the curve equation after projective doubling and addition, tests the orders on both conjugate equations and separates all 49 labels. It rejects the opposite sign of the trace on each point. The [sections_and_associativity test](model.rs) checks each of the 2,401 pairs on each conjugate seven-torsion group by evaluating the restricted polynomial at four inputs. It rejects a sum shifted by a fixed nonzero point for every pair, checks all 117,649 triples per group and tests both flex tangents on each original equation. The following optional PARI/GP check gave 2685041106599126013 on each original curve and 2685041100044688007 on each twist. These point counts play no role in the Lean proof.

```gp
p=1638609503;
i=ffgen(Mod(1,p)*(x^2+1),'i);
A=821621176+648831708*i;
B=1209143597+866653227*i;
D=2+i;
for(n=0,1,a=A^(p^n);b=B^(p^n);d=D^(p^n);E=ellinit([a,b]);print([E.j,ellcard(E),ellcard(ellinit([a*d^2,b*d^3]))]))
```

### Section frames from scalar descent at one point

Write $q=[7]$ on the product, and choose a target $p$ whose two coordinates are distinct from their respective negatives. The [atSeven theorem](FrameProduct.lean) supplies such a target by repeating a nonzero point of order seven. The construction also works at other such targets. [FrameMove](FrameMove.lean) and [FrameCenter](FrameCenter.lean) show how to translate the basis and the coefficient sections. Given a source translation by $t$, the corresponding target translation is by $q(t)$. One needs frames in arbitrarily small neighborhoods of the chosen point. A single neighborhood gives no control over sections defined only on smaller opens.

**A regular separating function.** [FrameGrid](FrameGrid.lean) labels every geometric fiber by 2,401 translates. In each coordinate the affine abscissas in the chosen fiber are distinct. Points with the same abscissa are equal or opposite, and opposite points would have opposite images. [FrameSeparate](FrameSeparate.lean) takes the abscissa on the first factor plus a constant times the abscissa on the transported second factor. Only finitely many constants cause collisions, so closed constants give a choice avoiding them. [FrameOrbit](FrameOrbit.lean) proves that the entire inverse image of the separation locus is open, by testing the translates of each lift.

**Interpolation.** The basis has a constant entry and the first 2,400 positive powers of this function. [FramePowers](FramePowers.lean) proves uniqueness by the polynomial root bound. [FrameInterpolate](FrameInterpolate.lean) and [FrameNodes](FrameNodes.lean) remove one node at a time, interpolate divided differences, and restore the value at the removed node. Every inversion is at a nonzero difference. [FrameCoeffs](FrameCoeffs.lean) proves that the coefficients for a regular section are regular on the source and unchanged when the lift varies within a fiber.

### Multiplication by seven on the product

[scalarSeven and actualCover](ScalarProduct.lean) prove **ScalarAt** and then **FiniteCover** for this product over closed constants. [factorProduct](PicardProduct.lean) uses the result directly. The remaining inputs there are geometric adjunction (**Duality**) and agreement with the two elliptic pullbacks (**FactorComparison**). This result concerns the ordinary product. The multiplication-by-18 frames for the full polarized objects remain separate.

**An open around the center.** [ScalarOpen](ScalarOpen.lean) restricts each target $T=(X,Y)$ to the affine chart with $Y\ne 0$ and $[6]T$ finite. This includes the chosen point of order seven. If $[7]P=T$, then $P=(x,y)$ and $[6]P$ are finite. [ScalarCurve](ScalarCurve.lean) applies the line through $T$ and $-P$ with third intersection $-[6]P$. The tangent case is included. The resulting identity is

$$
2Yy = (x([6]P)+X+x)(X-x)^2-Y^2-y^2.
$$

[ScalarAxis](ScalarAxis.lean) substitutes the curve equation for $y^2$ and the doubling-of-tripling ratio for $x([6]P)$. The denominator is $2Y$ times the sixth-multiple denominator, both nonzero on the chosen inverse image. There is no division by $X-x$.

**Transfer along each axis.** Write $x([7]P)=N(x)/D(x)$. The polynomial $N(t)-XD(t)$ is monic of degree 49. [ScalarForms](ScalarForms.lean) and [ScalarReduce](ScalarReduce.lean) reduce products to degree at most 48 with polynomial coefficients on the target chart. [ScalarQuotient](ScalarQuotient.lean) clears the two denominators of a pair $A,B$ by cross multiplication. If $A=cB$ on a fiber, the difference of the reduced numerators vanishes at 49 distinct abscissas, hence vanishes identically. Evaluate both polynomials at the fixed abscissa of a marked lift. This retains a nonzero denominator at the marked target and preserves every fiberwise proportionality on the open. Apply this argument twice, using relative Frobenius for the second axis.

**Descent on one neighborhood.** For a set $U$ with open inverse image, [ScalarLocal](ScalarLocal.lean) chooses a polynomial $w$ nonzero at the marked lift and zero outside that inverse image on the source chart. Transfer $(w,w)$. The resulting pair agrees everywhere on the chosen open and its first entry vanishes outside $U$. The nonvanishing locus of its second entry therefore supplies an open $V$ inside $U$ containing the target. For any scalar function on $V$ with regular pullback, multiply a local numerator and denominator by the same polynomial supported inside the local expression's domain. Transfer now gives a regular fraction near each point of $V$. This proves both clauses of **ScalarAt** before [scalarIff](FrameProduct.lean) supplies the frames.

**Independent controls.** [The quartic test](model.rs) compares the sixth-multiple ratio with affine addition for all 49 lifts on each conjugate. It rejects a changed sign and a missing factor on each lift. A common cutoff zeros one sheet. Altering another sheet leaves interpolation at the marked lift unchanged but fails at a point outside the grid. The order-three center of the following frame test is killed by six and correctly fails the denominator test.

**Independent check.** [The quartic test](model.rs) uses an order-three center fixed by $[7]$ and the two full lists of seven-points. For each conjugate it evaluates a section on all 2,401 distinct nodes. It constructs the interpolating polynomial by dividing the monic product by each linear factor and weighting by the inverse derivative. Changing both lifts permutes the nodes and preserves the values. Dropping the second coordinate leaves 49 nodes. Pairing the changed values with the original ordering fails. This tests fiber calculations only.

### Line bundles on the ordinary product

[ordinaryGraph](LineResult.lean) gives the actual ordinary graph, the regular inverse of its first projection and the two regular endomorphisms. This statement uses the displayed equations over closed constants and the [proved cover](ScalarProduct.lean). [bothMatches](LineReverse.lean) also proves the forward and reverse pullback identities for the generator and component. Neither theorem takes an abstract adjunction system. [The new line](#a-line-inducing-the-change-of-polarization) realizes the operator $2+F+V$ on this product. Ampleness and identification with both genus-four Jacobians remain open.

**Local generators.** [LineFrames](LineFrames.lean) chooses coordinates in individual one-dimensional fibers. A generator at $x$ has a nonzero coordinate $F_x(y)$ near $x$. Away from this neighborhood its values are arbitrary nonzeros. Near each $x$, the ratio $F_x/F_y$ must be a regular unit at $y$. On overlaps [transition](LineCancel.lean) gives the regular ratio for any two valid generators. A change of fiber coordinates $b$ relates $F$ and $G$ when $bG_x/F_x$ is a regular unit at every center. [LineClass](LineClass.lean) passes tensor products and inverse images to isomorphism classes. A constant map always pulls back to the trivial class, including when its value belongs to the support of a chosen divisor.

**Divisors and isomorphisms.** [LineChart](LineChart.lean), [LineDense](LineDense.lean) and [LineUnits](LineUnits.lean) relate fractions on both charts to cofinite equations with a specified value at the center. [LineDivisor](LineDivisor.lean) uses $t_P^{-D(P)}$ at $P$ for a parameter $t_P$. [LineGauge](LineGauge.lean) fills in the exceptional values of a rational function using its local unit part. [isoIff](LineIso.lean) proves that two such bundles are isomorphic exactly when the divisor difference is principal. In the converse direction the same change of coordinates gives one rational function and the required orders at all points.

**The two axes.** [LineAxes](LineAxes.lean) checks the inclusions and projections using the transported coordinates of the second equation. [LineProduct](LineProduct.lean) forms the external tensor product $\mathcal E(D,E)$ of the two degree-zero classes. Restricting along the axes recovers $D$ and $E$, so this assignment is injective. [LineRelative](LineRelative.lean) checks the substituted local generators and the multiplicity $p$ at every point. Pullback of $\mathcal E$ by exchange and projection gives exactly **swapPull** and **projPull**. No claim is made that every line bundle on the product is external.

**The polarization map.** [LineParameter](LineParameter.lean) proves local divisibility by a parameter. Applying it to an isomorphism and its inverse shows that the quotient of the transported parameter by the original one is a unit. [LinePoint](LinePoint.lean) and [LineMove](LineMove.lean) compute the translate of the origin line. Write $L$ for the tensor product of the two pulled-back origin lines and $L_z$ for its translate by $z$. [LinePolar](LinePolar.lean) proves $L_z=\mathcal P(z)\otimes L$, where $\mathcal P(z)$ is the external product of the two translated degree-zero classes. It proves additivity, injectivity and equality of the image with the external degree-zero family.

[Matches](LineAdjoint.lean) requires regularity of $u$ and the identity
$$
u^* L_z\otimes L = L_{v z}\otimes u^* L
$$
for all $z$. By tensor cancellation this says $u^*\mathcal P(z)=\mathcal P(vz)$. The exchange and projection satisfy it directly. The partner $v$ is unique and additive, and exists precisely when pullback preserves that external family for a regular $u$. [comparisonOf](PicardProduct.lean) derives **FactorComparison** for any abstract adjunction respecting this identity.

**Addition identity.** For the addition map $m$ on the ordinary product and projections $p_1,p_2$ from its square, [addition](LineReverse.lean) proves
$$
m^*\mathcal P(z) = p_1^*\mathcal P(z)\otimes p_2^*\mathcal P(z).
$$
Using this equality, the dual of the generator numerator follows by addition from exchange squared and an integer multiple of the identity. To cancel seven, write $z=7w$ and compare inverse images at $w$. This uses surjectivity, with no division of a bundle class. [LineGraph](LineGraph.lean) identifies the component by composing with the projection. [LineReverse](LineReverse.lean) obtains the reverse identities by subtracting from the self-adjoint sums $3I$ and $3P$.

**Reduction to a cofinite set on each cubic.** Fix a degree-zero line $F$. [LineShift](LineShift.lean) proves translation invariance from the point divisors and normalizes the multiplier $b(P,Q)$ by $b(P,O)=1$. [LineRigid](LineRigid.lean) shows that two such multipliers have constant ratio on each slice. [LineCocycle](LineCocycle.lean) therefore gives
$
b(P+S,Q)b(P,S)=b(P,S+Q)b(S,Q).
$
The [local multiplier](LineJoint.lean) includes the product of the two input frame coordinates divided by the output frame coordinate. These factors cancel in the cocycle. With the first map constant the local multiplier is a unit by translation invariance.

[LineSpread](LineSpread.lean) uses this identity twice. For one fixed center $P$, suppose joint regularity holds at $(P,S)$ for all but finitely many $S$. Given $Q$, choose $S$ so both $S$ and $S+Q$ are good. The cocycle gives a local unit at $(P+S,Q)$. Moving a constant summand into the first slot gives the unit at $(P,Q)$ and then at every first center. Both maps may vary in each neighborhood, including at infinity.

[allSlices](LineRegular.lean) proves [OpenSlices](LineOpen.lean) for every degree-zero class on either cubic. Here is the argument.

1. [LineCenters](LineCenters.lean) writes the class as $D=[A]-[B]$ with $A,B$ finite. For a point $P$, let $X=A-P$ and $Y=B-P$. Choose $P$ so that $X,Y$ are finite, $A,Y$ have distinct abscissas and $B,X$ have distinct abscissas. Each condition excludes only finitely many points. This also works for $A=B$.
2. [sliceOrder](LineOrders.lean) uses the regular inverse of translation to compare parameters at $R$ and $P+R$. The order of $b(P,-)$ at $R$ is $D(R)-D(P+R)$. The lines through $A,Y$ and $B,X$ have the same third intersection and the same pole of order three. [LineSecant](LineSecant.lean) and [secantDiff](LineQuotient.lean) count repeated roots and show that the quotient of the two lines has precisely these orders.
3. [LineRatio](LineRatio.lean) shows that equal orders give equality up to a scalar. Normalize both lines to $y-mx-c$. Dividing by $y$ gives $1-mw-cz$ on the chart at infinity. Its value at the origin is one, so [LineNormalize](LineNormalize.lean) fixes the scalar using $b(P,O)=1$.
4. At a finite $Q$ away from the support and its inverse translate, [lineFormula](LineQuotient.lean) gives the cross-multiplied identity. Exclude the denominator zeros. [LineVary](LineVary.lean) keeps these conditions valid on a neighborhood as **both** points vary. [jointAt](LineRegular.lean) obtains a regular unit there. The cofinite extension above then applies on the entire product.

[addSlices](LineReduction.lean) combines the two identities. [addition and bothMatches](LineReverse.lean) take the specified field data and closure at the model characteristic. No additional hypothesis on translation, adjunction or pullback under addition is required.

**Independent checks.** [classes.rs](classes.rs) works in split-line relation lattices on seven synthetic conjugate pairs. It moves both divisor representatives away from the origins before restricting, swaps the restrictions as a negative control, and tests 6,382 changes by a line. Omitting the relative multiplicity changes 636 of 686 nonzero classes. The remaining 50 are exactly the classes killed by six. On the actual equations [model.rs](model.rs) checks both generator numerators at every lift in sampled sevenfold fibers on each conjugate and detects replacing three by two. The line-relation quotients also supply addition tables independently of chord arithmetic. Across the 14 equations the normalized line quotients satisfy the cocycle on 1,208,856 triples where all four quotients are defined and nonzero. Dropping the ordinate normalization fails on 1,155,968 triples. Inverting the last factor fails on 1,106,911. The divisor comparison checks 34,846 ordered support pairs, including coincident points. For each eligible first center it finds at least one valid second center. Among 1,697,752 comparisons, reversing the divisor sign fails 1,630,752 times and discarding multiplicities fails 122,208 times. These checks are independent of the Lean proof.

### A line inducing the change of polarization

Let $L_0$ be the product of the two origin lines. Write $F$ for exchange, $V$ for its partner, $S=F+V$ and $H=2+S$. For a line $L$, [Induces](LineAction.lean) means that the translate by each point $z$ has class $\mathcal P(Hz)\otimes L$ when the operator is $H$. The [difference construction](LineDifference.lean) inverts the local generators. Thus we can form the actual class
$$
L=(1+F)^*L_0\otimes L_0^{\otimes(1-p)}.
$$
[changeLine](LineChange.lean) proves that $L$ induces $H$. Indeed the first factor has operator $(1+V)(1+F)=1+p+S$. The second subtracts $p-1$ copies of the identity. Only the forward map $1+F$ needs to be regular here. The inverse $2-S$ of $H$ on points follows from $S^2=3$.

[LineTransport](LineTransport.lean) compares pullbacks of translates of this line. If $u$ has product partner $v$, then its partner for $L$ is uniquely $H^{-1}vH$. [changed](LineChanged.lean) treats all operators on the same product with the same $L$. The translate map is injective and its differences with $L$ range over the external degree-zero family. The partners for $F$ and for the generator stay unchanged. The component identities use the conjugated partners in both directions.

**An independent comparison of powers.** [LineNorm](LineNorm.lean) uses $G=F(1+S)=F+F^2+p$ to obtain a regular map. Its product partner is $V(1+S)$, so the composite is $p(1+S)^2=2pH$. [LineHalves](LineHalves.lean) proves surjectivity of doubling on the cubic and bounds its kernel by four points. [LineFiber](LineFiber.lean) proves $G$ is onto using $(1+S)(S-1)=2$. A kernel point satisfies $Sz=-z$, hence $2z=0$. Its first coordinate determines its second. The bound of four counts geometric points only.

[powerLaw](LinePower.lean) constructs a translation-invariant class $N$ with
$$
G^*L_0=N\otimes L^{\otimes 2p}.
$$
There is no assertion that $N$ is trivial. Identifying the invariant class, proving ampleness and realizing the smooth theta curve and both covers are still open. The proof does not infer degree or flatness from the point count.

[Independent quartic checks](model.rs) use the two actual equations, both signs of points of orders 23,539 and 51,673 mixed with a fixed point of order three, and three input pairs for each choice. The expanded changed projection has diagonal entries $4,-3$ and off-diagonal entries $2s^\dagger,-2s$ for $s$ the lower entry of $S$. Tests compare both component directions and both composite orders for $G$. They reject an unchanged component, a wrong tensor exponent, the wrong sign of $S$ and omission of the factor two.

### Which ordinary orders occur in the quadratic calculation?

[Conductor.lean](Conductor.lean) uses $D=401292123=3R$ in the arithmetic below. Here $D$ is a positive integer, separate from the supersingular elliptic curve denoted by $D$ in the geometry. Write
```math
\lambda=(3+\sqrt{-D})/2,\qquad \lambda^2=3\lambda-100323033,
\qquad \pi_E=7\lambda-p-9.
```
For $x=a+b\lambda$ put $t=\operatorname{Tr}(x)$ and $v=-\operatorname{Tr}((\pi_E-\bar\pi_E)x)$. Thus $t=2a+3b$, $v=7Db$, and for norm $n$ the equation is $v^2=49D(4n-t^2)$.

**Why denominators disappear.** The residue proof **reduced** shows $7D\mid v^2\Rightarrow 7D\mid v$. It checks the five factors $7,3,17,1873,4201$ separately and combines them with explicit Bézout identities. **squarefree** also rules out every positive square divisor of $D$ greater than one. Consequently $b$ is integral when $v,t,n$ are integers satisfying the equation. Then $t^2+Db^2=4n$ forces $t\equiv b\bmod 2$, giving $a\in\mathbb Z$. **integralIff** proves the converse too. **noCubeRoot** excludes the trace and norm pair $(-1,1)$.

For a rational element $(a+b\lambda)/d$ with $a,b,d$ integral and $d>0$, **maximal** needs just integral trace and norm. The trace and norm equations imply $(7Db/d)^2=49D(4n-t^2)$. **integralRoot** proves that a rational square root of an integer has denominator one in lowest terms. If $u^2=d^2m$ and $u=kd+r$ with $0<r<d$, then $u/d=(md-ku)/r$, so induction reduces the denominator. This proves integrality of $v$ and gives $d\mid a,b$.

**The two choices.** In the trace coordinates, **Between** requires an additive lattice of integral elements containing $1$ and $\pi_E$. It contains $7\lambda$. If any coefficient $b$ is nonzero modulo seven, **inverseSeven** supplies $ub+7w=1$ and **Between.full** puts $\lambda$ in the lattice. Otherwise every coefficient is divisible by seven. **classify** and **distinct** give precisely the lattices $\mathbb Z+f\lambda\mathbb Z$ for $f=1,7$. **realizes** checks both sets of lattice hypotheses, and **product** checks multiplication closure. **excludeSeven** applies the necessary numerator bound from [Order.lean](Order.lean) at $R\cdot7^2=4p-3$.

This calculation takes place in the quadratic algebra. Waterhouse gives an independent existence argument. The explicit equation above uses the signed point test under the stated geometric laws. [Surface.lean](Surface.lean) constructs the action on the ordinary surface from the two traces of an endomorphism on one summand.

## The maps on the two covers

Write $F$ for field Frobenius on $A=\operatorname{Res}_{\mathbb F_{p^2}/\mathbb F_p} E$, $S=F+p/F$. Use $e=-1$ for split to exchanged, $e=1$ for the reverse. Let $J=(2F-S)/7$ on $A$, reserving $\mathcal J_e$ for the full Jacobian. Then $J^2=-R$, $J^\dagger=-J$, and $S^\dagger=S$. In the two elliptic factors $SJ=(2F^2+2p-3)/7$ acts diagonally by a square root of $-3R$. It is integral by the order choice. Hence $J=(2F-S)-2S(SJ)$ is integral and defined over the base field. Use
```math
T_e=52684+4eJ,\qquad T_e^\dagger T_e=3(p+1).
```
For $D:Y^2=X^3+1$ let $\pi$ be $p$-Frobenius and $\tau=\alpha-\alpha^2$ for a nontrivial cube-root rotation $\alpha$. In Prym coordinates write $L=1+\pi$, $Z=\tau(57247+\pi)$. With matrices acting on columns, put
```math
6C_-=\begin{pmatrix}-6L&3L+Z\\-6L&3L-Z\end{pmatrix},
\qquad C_+=B^{-1}C_-^\dagger B.
```
The dagger on these matrices is the product adjoint. In the basis $1,\tau,\pi,\tau\pi$ the [Lean calculation](Witness.lean) and [independent multiplication](check.rs) check the full integral lattice, row exchange for $C_-$ and column exchange for $C_+$, both $C_e^\dagger B C_e=(p+1)B$ and both composites $C_{-e}C_e=(p+1)I$. All products are evaluated before reducing modulo torsion.

Let $\Theta_e:A\times P_e\to\mathcal J_e$ have the graph kernel and polarization $3\lambda_A\oplus B$ described below. Use the source isogeny $d_e=\Theta_e(S,1)$ and the map $h_e=\Theta_{-e}(sT_e,C_e)$ with sign $s=\pm1$. A map satisfying $f d_e=h_e$ exists once $h_e$ kills $\ker d_e$. The pullbacks are
```math
d_e^*\lambda_e=9\lambda_A\oplus B,\qquad
h_e^*\lambda_{-e}=9(p+1)\lambda_A\oplus(p+1)B.
```
Pullback on homomorphisms is injective under an isogeny by rational inversion. Thus $f$ has multiplier $p+1$. The integral adjoint between principal polarizations preserves the multiplier in reverse.

## Checking the whole kernel

On $A[9]$ the distinct roots of $J^2=-R$ are $4,-4$. Use the component $J=-4e$ first, $J=4e$ second. They have generalized Frobenius signs $e,-e$ since $F=(S+7J)/2$. On each component use the basis $1,S$ with $S^2=3$. Indeed on $A[3]$ the two generalized spaces have dimension two and $S$ has rank one on each. A generator and its $S$-image give a basis modulo three and hence lift to a basis modulo nine. In particular $S(u,v)=(3v,u)$. In three-torsion coordinates $W_e$ consists of the full first component and the $S$-kernel on the second. Its quotient by $H_e$ discards the $S$-coordinate of the first component.

For a point in $\ker d_e$ its ordinary entry $w$ satisfies $Sw\in W_e$, so $9w=0$. The entire preimage has the form
```math
w=((3r,x),(3y,3z)),\qquad r,y,z\in\mathbb F_3,\quad x\in\mathbb Z/9 .
```
This gives 243 lifts. The class of $Sw$ has coordinates $(y,x\bmod3)$, first the opposite-sign line and then the source-sign line. On the two components $T_e$ is 0 and 5 modulo nine. Thus $sT_e w=((0,0),(-3sy,-3sz))$ lies in $W_{-e}$, with class $(0,-sy)$ in target order.

On $D[9]$ take eigenvalues $7,2$ of $\pi$ and basis $t_+=\tau t_-,t_-$. Applying each row numerator to a lift, dividing by three and multiplying by $2^{-1}$ gives
```math
C_e\Delta(X,Y)=\Delta(0,-eX),\qquad \Delta(P)=(P,-P),\quad (X,Y)\in D[3].
```
Every Frobenius-compatible source identification is $(y,x)\mapsto(vy,ux)$ in these coordinates and every target identification is $(y',x')\mapsto(a'y',b'x')$ with four independent signs. The choice $s=e v b'$ gives $-sb'y=-evy$. Therefore every lifted kernel point goes to the target graph, regardless of the identifications. This proves existence in each direction without choosing a common sign. The [finite subgroup quotient property](https://www.jmilne.org/math/CourseNotes/AVc.pdf#page=45) gives descent over the base field. The kernel is étale since the characteristic is prime to three.

## From the diagonal covers to the coordinates

Here are the geometric inputs used above. Let $A=\operatorname{Res}_{K/k}E$, $k=\mathbb F_q$, $K=\mathbb F_{q^2}$ and $F$ its base Frobenius. Put $S=F+q/F$. Then $S^2=3$ and $S$ is self-adjoint for the principal polarization of the [smooth theta curve](../genus2-theta-fixed/README.md) $C$. Let $V=A[3]$, $H_e=\ker(F-e)$ on $V$, $W_e=(F+e)V$ and $N=SV$. Use geometric torsion throughout. On each elliptic factor $F^2$ is unipotent on three-torsion and cannot be the identity because $(q+1)^2-3\equiv6\bmod9$. Thus $F$ has two size-two Jordan blocks of opposite signs on $V$ by the [transported basis calculation](../genus2-theta-cosets/README.md#the-action-survives-the-cover). Since $FS=F^2-1$ there, $N=\ker S$ and $W_e$ is the generalized $e$-plane plus $H_{-e}$.

Factor $[3]=f_e u_e$ with $u_e:A\to A/W_e$. The pullback $X_e=f_e^{-1}(C)$ is a cyclic étale triple cover. Disconnection over the algebraic closure would give a section by primality and transitivity on components. A section would split $f_e$ via the [Jacobian universal property](https://www.jmilne.org/math/xnotes/JVs.pdf#page=19), impossible by degrees. Riemann–Hurwitz gives genus four. Inversion has one fixed point over each of the six fixed points on $C$, hence its quotient has genus one.

### Identifying the twist

The [lifted order-three symmetry](../genus2-theta-cosets/README.md#the-action-survives-the-cover) preserves both $W_e$. In transported Jordan coordinates $F(a,b,l,d)=(l+d,d,a,b)$ the hyperplane has $d=eb$. The symmetry minus identity sends $(a,b,l,d)$ to $(d,0,-b,0)$ and thus maps $W_e$ onto $H_{-e}$. The fixed points upstairs map to exactly this line because the two conjugate differences of the symmetry from identity multiply to three. Both nonzero elements lie on $C$ by the [mixed fixed point calculation](../genus2-theta-cosets/README.md#why-the-trace-vanishes), while zero misses $C$. The three points above one nonzero element $m$ therefore represent all three fixed inversion-orbits. No other fixed orbit occurs since a permutation of order three cannot interchange a pair.

Frobenius acts on these representatives by $-eF$, a translation since it acts trivially on differences in $V/W_e$. This is a nontrivial three-cycle. Indeed a $K$-rational lift would require $(F^2-1)z\in W_e$ for $3z=m$. The map from $A(K)/3A(K)$ to $V/N$ taking $[m]$ to $(F^2-1)z\bmod N$ is injective by subtracting a three-torsion lift and is $F$-equivariant. Here $m$ survives modulo triples since neither elliptic factor has rational nine-torsion of order nine over $K$. Its image has sign $-e$ whereas $W_e/N$ has sign $e$.

The genus-one quotient has a rational point by the finite-field bound. An automorphism of order three with fixed points has linear part of order three. By the [short model automorphism classification](https://math.mit.edu/classes/18.782/2023sp/LectureNotes26.pdf#page=4) the model is $Y^2=X^3+B_0$. The three fixed points form a torsor for the subgroup with nonzero elements $(0,\pm\sqrt{B_0})$. A nonsquare $B_0$ would give a reflection of this torsor, contradicting the three-cycle. As cubing permutes $k$, the square $B_0$ is a sixth power. Thus both elliptic quotients have Jacobian $D:Y^2=X^3+1$ over $k$.

For the witness, [Twist.lean](Twist.lean) gives a direct calculation of the permutation. Use $d=-e$ and represent a nonzero point on $H_{-e}$ by the nine-torsion coordinates $((0,0),(0,3m))$ with $m=1,2$. Its lifts under tripling are
```math
x=((3i,3j),(3a,m+3k)).
```
Two lifts differ by $W_e$ exactly when their labels $a$ agree. On the second component $J=-4s$, where $s$ is the lift of $d$ to a sign modulo nine. The first entry of $sF$ on this component is
```math
5s(3(m+3k)-28s\cdot3a)\equiv3(a+2dm)\pmod9.
```
Thus the permutation on labels is translation by $2dm$, a three-cycle. Zero gives the identity as a control.

**ThetaTwist.shortTwist** starts from a short model $y^2=x^3+Ax+B_0$ with a nontrivial order-three linear part $(x,y)\mapsto(\omega x,y)$. Comparing the equations at a point with nonzero $x$ and at its image under the rotation gives $A=0$. The geometric input **Fiber** takes lifts to points, identifies equality with difference in $W_e$, and requires the points to be fixed by the same translated rotation. The image of a normalized lift under this identification must agree with Frobenius of the point. **Fiber.injective** and **Fiber.action** then transfer the label calculation to three distinct points.

Subtracting the fixed point equations cancels the translation. A nonzero difference is fixed by the linear part, so its $x$ coordinate vanishes. By **Fiber.ordinate** its ordinate squares to $B_0$. Three successive differences yield three roots of the same quadratic. Two must agree, giving a rational square root $w$. Since $p\equiv2\bmod3$, $t=w^{(2p-1)/3}$ is rational and $t^6=B_0$. [Orbit.lean](Orbit.lean) constructs **Fiber** from the two quotient operations and the lifted symmetry as follows.

Write $U$ for the symmetry on nine-torsion, $D_1=U-1$ and $D_2=U^{-1}-1$. **Rotation** uses both compositions $D_1D_2=D_2D_1=[3]$. On three-torsion the transported symmetry formula above gives the action of $D_2$ in the two Jordan blocks as
```math
((i,j),(\ell,k))\longmapsto((0,s\ell),(0,ti)),\qquad st\ne0.
```
Indeed the symmetry difference kills the eigenlines and carries each generalized plane onto the opposite eigenline. Passing to the inverse negates this difference modulo three. The chart allows arbitrary nonzero coefficients.

**Rotation.fixedClass** proves that $D_1x\in W_e$ exactly when $3x\in H_{-e}$. One implication follows by applying $D_2$. Conversely $H_{-e}$ is in the image of $D_2$ on three-torsion and hence killed by $D_1$. Thus $3D_1x=D_1D_2D_1x=0$. Applying the chart to $D_2(D_1x)=3x$ now forces the $\ell$ coordinate of $D_1x$ to vanish. By **distinctSheets**, if $3x=3y=m\ne0$, then $x+y\notin W_e$ since $2m\ne0$. Thus passing to inversion orbits identifies no further labels over this $m$.

**orbitTwist** combines this with **shortTwist**. The action laws on the actual nine-torsion, construction of the short model with this rotation and identification of the quotient on the curve still need geometric proofs. **OrbitMap** assumes equality modulo $W_e$ up to sign, the induced translated rotation and naturality of Frobenius. It does not assume that the labels are distinct or fixed by the symmetry.

### Polarization and graph

Let $i$ be pullback from $C$, $d$ a deck generator and $j_l=d^l r^*$ for $r$ the quotient by inversion. Use pushforward for automorphisms. The [Jacobian adjunction](https://www.jmilne.org/math/xnotes/JVs.pdf#page=23) gives $i^\dagger i=3$, $ii^\dagger=1+d+d^2$, and $j_0^\dagger j_0=2$. Inversion fixes $j_0$ and acts by negation on $i$, giving $i^\dagger j_l=0$. Thus $\sum j_l=0$. Reflection identifies $j_0^\dagger j_1$ and $j_0^\dagger j_2$, whose sum is $-2$. By cycling, each off-diagonal pairing is $-1$. Consequently
```math
\Theta_e=(i,j_1,j_2),\qquad
\Theta_e^\dagger\Theta_e=3\oplus B,\qquad
B=\begin{pmatrix}2&-1\\-1&2\end{pmatrix}.
```
This gives $\deg\Theta_e=27$ and puts its kernel in $V\times\Delta D[3]$. Frobenius on the deck group has sign $-e$ and therefore preserves the two Prym coordinates separately for $e=-1$ and exchanges them for $e=1$.

The Prym inclusion is injective. A kernel point must be $(z,-z)$ with $3z=0$. Then $j_1z=j_2z$, so $j_0z$ is deck-invariant. The [divisor argument](#direct-count-by-divisors) gives descent of this fixed class. Thus $j_0z\in i(A)$, where inversion acts by negation. As it is fixed, $j_0z=0$ and $2z=0$ implies $z=0$. Conversely, for every such $z$ the difference $j_1z-j_2z$ is deck-invariant by the trace relation and $3z=0$. Descent puts this difference in $i(A)$. Thus every anti-diagonal three-torsion point occurs in the intersection.

The [pullback character calculation](Character.lean) puts the ordinary projection of $\ker\Theta_e$ in $W_e$. The [kernel count and injectivity](Bridge.lean) then show that its image equals $W_e$. On the anti-diagonal the square of Frobenius acts trivially. Applying $F^2-1$ to the kernel therefore puts $(F^2-1)W_e=H_e$ in $\ker i$. The 27 kernel points map onto the nine anti-diagonal points, so this accounts for the entire ordinary kernel. This yields the graph $(w,\Delta\gamma_e(w))$ where $\gamma_e$ induces $W_e/H_e\simeq D[3]$ and $\gamma_eF=-e\pi\gamma_e$ at $q=p$. In particular the two signs in each graph identification account for all possibilities.

### The integral Prym columns

The ordinary and supersingular factors have no mutual geometric homomorphisms. Thus every full similitude restricts to a Prym similitude preserving the anti-diagonal intersection. For $p$-Frobenius $\pi$ on $D$, take $\tau=\alpha-\alpha^2$ with $\alpha$ scaling $X$ by a primitive cube root. Then $\pi^2=-p$, $\tau^2=-3$, $\pi\tau=-\tau\pi$, and both duals are negatives. All geometric endomorphisms descend to the quadratic field since $\pi^2$ is scalar. The Galois involution $\sigma$ fixes $\pi$ and negates $\tau$. The rational centralizer is $\mathbb Q(\pi)$ by the [Tate module injection](https://www.jmilne.org/math/xnotes/AVs.pdf#page=21) and the two distinct roots. The fixed order is $\mathbb Z[\pi]$ since the only possible larger order contains $(1+\pi)/2$, whereas $\pi$ exchanges two nonzero two-torsion points.

For entries $u,u^\sigma$ of a forward column put $X=u+u^\sigma=x+y\pi$, $Y=-\tau(u-u^\sigma)=z+w\pi$. Both are fixed and $6u=3X+\tau Y$. On three-torsion $\tau$ kills the plus line and maps the minus line onto it. Since $u-u^\sigma$ exchanges the eigenlines, $Y$ kills the minus line, giving $z\equiv w\bmod3$. Conversely this congruence makes $\tau Y$ kill $D[3]$, so division by three is possible by the [torsion factorization property](https://www.jmilne.org/math/xnotes/AVs.pdf#page=21). On two-torsion $\tau=1+2\alpha$ is the identity. Independence of $1,\pi$ there gives the two parity conditions for division of $X+\tau Y/3$ by two.

## Why no smaller multiplier works

For any positive multiplier $k$, the two column norms are $4k$ and the Hermitian pairing is $-2k$ in the equations below. The negative sum has the same norm. If $k\le p$ each $y^2+w^2\le4$. If a $y$ has magnitude two, cycle to that column. Then $w=x=z=0$ and $k=p$. The next two $y$ entries have magnitude one by congruence and zero sum. The imaginary pairing forces the next $x$ to vanish, so its $z$ is even and its $w$ has magnitude one. This gives $z^2=2p$, impossible modulo four. Otherwise the $y$ entries are equal by congruence and all vanish. A nonzero $w$ would have magnitude two and force $z=0$, violating $z\equiv w\bmod3$. All three columns are now real. Their first two vectors have Gram determinant $12k^2$, impossible for an integer determinant square by descent at three. This proves the lower bound without imposing an ordinary order.

## Equality conditions for arbitrary orders

For general $q=p^n\ge17$ with $p\equiv11\bmod12$, $n$ odd, write $4q-3=dm^2$ with $d$ squarefree. For $g\mid m$ the conductor of the elliptic order, put $R=dg^2$, $M=m/g$. The same fixed order applies since $q$-Frobenius on $D$ is $(-p)^{(n-1)/2}\pi$. The column and ordinary equations below force
```math
z^2=2p+3,\qquad 4dg^2\le3(p+1).
```
In particular $g=m$ is excluded. For an ordinary restriction $a_0:A/H_e\to A/H_{-e}$ write $Q_e:A\to A/H_e$ for the quotient and take $T=r_{-e}a_0Q_e$ where $r_{-e}Q_{-e}=S$. Then $Q_{-e}T=a_0 Q_e S$ and $\bar T T=3(p+1)$ by the pullback polarizations. This includes maps whose representative $T/S$ on $A$ has a denominator.

## Prym calculation

For the columns indexed by $i=1,2$ the [Lean predicate Pair](Endpoint.lean) requires
```math
\begin{aligned}
x_i&\equiv z_i\pmod2,\qquad y_i\equiv w_i\pmod2,\qquad z_i\equiv w_i\pmod3,\\
x_i^2+z_i^2+p(y_i^2+w_i^2)&=4(p+1),\\
\bar X_1 X_2+\bar Y_1 Y_2&=-2(p+1),\\
x_1&\equiv x_2\pmod3,\qquad y_1\equiv y_2\pmod3 .
\end{aligned}
```
The middle pairing is twice the $B$-pairing in sum and difference coordinates. The last line says the sum of the outputs on $(P,-P)$ vanishes on $D[3]$.

Append the negative sum of the two columns. Its norm is the same and all three $y$ residues agree. For $p\ge11$ the squared imaginary lengths $y_i^2+w_i^2$ are at most four. If no $y$ has magnitude two, all three vanish by congruence and zero sum. Either all $w$ vanish or two have magnitude two. In the first case the real determinant would have square $12(p+1)^2$, excluded by descent at three. In the second case the two real vectors have coordinates bounded by two, and their sum has squared length at most 32, too small for the third column.

Rotate so the first $y$ has magnitude two. Its $w$ is zero and $3\mid z$ forces $z=0$ in this column. Its $x$ has magnitude two. The other two $y$ values are equal and the corresponding $w$ values have magnitude one. The two real lengths agree and the $z$ coordinates are opposite. The $x$ coordinates must therefore be equal since their sum is nonzero. This gives the entire triple
```math
(-2i,-2j,0,0),\quad(i,j,z,w),\quad(i,j,-z,-w),
\qquad i,j,w\in\{-1,1\},\quad z^2=2p+3,\quad z\equiv w\pmod3 .
```
The converse checks the full Hermitian equation including its imaginary part. Cyclic permutation preserves the pair conditions. If the square exists and $p\equiv2\bmod3$, choose its root $r\equiv1\bmod3$. Then $z=wr$. There are 24 ordered pairs. The [Lean enumeration](Endpoint.lean) indexes three cyclic positions and the three signs $i,j,w$ by **Fin 24**. To recover the position, look for the column with zero $w$ in the ordered pair. If neither entry has zero $w$, the omitted column has it. The inverse reads the three signs from a side column, reversing the last sign when the pair starts with the third column. **twentyFour** proves injectivity and both directions of membership for every such $p\ge11$. This counts solutions of **Pair** before imposing the ordinary map or choosing a graph.

For the plus line, lift to the two Frobenius eigenlines on $D[9]$, using a generator $t_-$ and $t_+=\tau t_-$. Since $\tau t_+=-3t_-$, the minus coordinate of $u t_+$ modulo three is $-(z+w)/2=z+w$. Thus the action of the difference of consecutive entries is measured by **onPlus** in the Lean file. All three differences are nonzero.

## Ordinary calculation

Put $R=dg^2$, $M=m/g$ and $\theta=(S+(2F-S)/M)/2$. Use the order $\mathbb Z[S]+\mathbb Z[S]\theta$ with $\theta^2=S\theta-(R+3)/4$ and conjugation $\bar\theta=S-\theta$. Write $T=a+bS+(C+D S)\theta$. Here $R\equiv1\bmod8$ because $4q-3=RM^2$ and $M$ is odd. On the two generalized Frobenius spaces modulo three, $\theta$ acts as $\pm\rho+S/2$ with $\rho=e/M\bmod3$.

To see the order used here, $\mathbb Q(F)=\mathbb Q(\sqrt3,\sqrt{-R})$ has degree four, with four distinct eigenvalues. The Tate-module centralizer therefore gives the rational endomorphism algebra of $A$ over $k$. The diagonal element $\lambda=S\theta=(3+(2F^2+2q-3)/M)/2$ generates the input order on each elliptic factor since its discriminant is $-3R$. It is integral and commutes with Frobenius. Hence $3\theta=S\lambda$ and $M\theta=F+(M-1)S/2$ are integral. Since $3\nmid M$, so is $\theta$. For a rational expression $a+bS+(C+DS)\theta$ that is integral, the diagonal parts of this endomorphism and its product by $S$ are $a+D\lambda$ and $3b+C\lambda$. Thus $a,C,D$ are integers. Subtraction leaves $bS$ integral and $3b^2$ integral forces $b$ integral. This proves the order formula even for nonmaximal inputs.

Descent requires $a+\rho C=0\bmod3$. The nonzero action just found requires $a-\rho C\ne0\bmod3$. Indeed a point of $H_{-e}$ has an $S$-preimage in its generalized space. Applying $Q_{-e}T$ to that preimage retains precisely the scalar $a-\rho C$ on the quotient by $H_{-e}$. In particular $3\nmid C$. The Lean predicate **Numerator** uses these necessary tests. It allows arbitrary integer $\rho$ and omits the second descent congruence, so its exclusion holds even in this larger set.

Put $U=2a+3D$, $V=2b+C$. Taking the two coefficients of $\bar T T=3(p+1)$ gives
```math
U^2+3V^2+R(C^2+3D^2)=12(p+1),\qquad UV+RCD=0.
```
Since $4\mid p+1$ and $(R+3)/4$ is odd, reducing the original norm coefficients modulo four forces $b,C,D$ even. Lean checks that implication on all residue tuples and proves the reduction from integers. If $D\ne0$ then $C^2+3D^2\ge16$. If $D=0$ the two line conditions imply $a\ne0$, hence $V=0$ and $C=-2b$ is a nonzero multiple of four. The same bound follows. This proves $16R\le12(p+1)$.

## An obstruction at 13 for all odd extensions

If $13\mid p+1$ then a necessary condition is $169\mid p+1$. This applies even before imposing the graph on the ordinary norm equation. For $n=2k+1$ set $t=RM^2=4p^n-3$. Then $t\equiv-7\bmod13$. Evaluate at $108$, a square root of three modulo 169. For $X=M(U+108V)$ and $Y=C+108D$ the two norm equations give
```math
X^2+tY^2=12M^2(p+1)+169\cdot69 M^2(V^2+RD^2).
```
Modulo 13 this forces $X^2=7Y^2$, hence both vanish since 7 is a nonsquare. The left side is therefore zero modulo 169. Multiplication by $R$ and $t\equiv-7\bmod13$ give $169\mid84(p+1)$ and hence $169\mid p+1$.

For example $p=2963$ passes the first two numerical filters at $n=1,g=1$ since $2p+3=77^2$ and $4p-3=41\cdot17^2$. Yet $2964=13\cdot228$ with $13\nmid228$. This eliminates every odd extension degree and every conductor at this characteristic under the ordinary norm hypothesis. The separate ecdb lookup for the trace-zero class at 2963 returned no row. The Rust program tests primality directly, checks all 24 Prym pairs in each direction, and finds zero descending ordinary numerators for both orders at $q=2963$. It also checks all residue pairs modulo 169 for the binary form.

## What the combined Lean theorem proves

[Minimum.lean](Minimum.lean) has two endpoints. **ThetaMinimum.matrixMinimum** shows unconditionally that the least multiplier in the integral matrix problem at this prime is 1,638,609,504. **ThetaMinimum.minimum** gives existence and minimality on the full objects for either direction, conditional on the two geometric inputs **Covers** and **Restricts**. The distinction matters because an admissible matrix alone need not extend across the common subgroup.

### From the cover maps to 27 points

[Diagram.lean](Diagram.lean) uses **Lean.Grind.IntModule** for the additive groups of geometric points of $A$, $D$ and the covering Jacobian. In that file $i,j$ are the two pullbacks and $u,v$ their adjoints. The deck transformation acts by pushforward. The input identities include $ui=[3]$, $iu=1+d+d^2$, $vj=[2]$ and the action of reflection. Here $d$ denotes the deck transformation.

**crossU** and **crossV** use reflection to show that the images of $uj$ and $vi$ are killed by two. Every input has a half over the algebraic closure. Applying the doubled identity to that half proves vanishing. **sumZero** now gives $(1+d+d^2)j=0$. After applying $v$, the two nonidentity terms agree by reflection. Taking halves again gives $vdj=vd^2j=[-1]$, without cancelling a factor of two on a group with two-torsion.

**polarization** computes the composite on the entire product. **gramKernel** proves the equivalence
```math
\Theta^\dagger\Theta(a,b,c)=(3a,2b-c,2c-b)=0
\quad\Longleftrightarrow\quad 3a=3b=0,\quad c=-b.
```
In particular **killed** shows that three kills the geometric kernel of $\Theta$. **Arithmetic.torsion** obtains the 81 distinct points in $A[3]$ and nine in $D[3]$ from the two additive injective charts. For the actual varieties the point counts and the availability of halves follow from [Milne, Theorem 8.2](https://www.jmilne.org/math/xnotes/AVs.pdf#page=13).

#### Direct count by divisors

[Divisors.lean](Divisors.lean) derives fixed-class descent and a nonzero ordinary kernel point from the same norm equation. Write $\sigma$ for the action on rational functions corresponding to the deck action on divisors. For $N(f)=f\sigma(f)\sigma^2(f)=1$ form
```math
T_f(x)=x+f\sigma(x)+f\sigma(f)\sigma^2(x).
```
Then $T_f(x)=f\sigma(T_f(x))$. Choose $a$ moved by $\sigma$. The three values at $1,a,a^2$ cannot all vanish. Otherwise their linear combination with coefficients $\sigma(a)\sigma^2(a),-(\sigma(a)+\sigma^2(a)),1$ would give $(a-\sigma(a))(a-\sigma^2(a))=0$. Thus **Cubic.solve** supplies a nonzero $u=f\sigma(u)$.

The divisor model uses three copies of the downstairs divisor group. Choose one point in each geometric fiber of the étale cover and label the others cyclically. Rotation permutes the three coordinates. The diagonal is pullback and the total degree is the sum of the three degrees. **Closed** expresses algebraic closure of the constants as surjectivity of every polynomial with nonzero leading coefficient and positive degree. Constants are zero and the functions with empty divisor. Their deck action is trivial. **root** applies this condition to $cx^3=1$ for a nonzero constant $c$. **unity** applies it to $x^2+x+1=0$, using characteristic different from three.

For a fixed class choose a representative $D$ with $\sigma D-D=\operatorname{div}(f)$. The norm has empty divisor by telescoping. Multiply $f$ by a constant to make its norm one and solve the equation above. Now $D+\operatorname{div}(u)$ is invariant, hence diagonal, with each coordinate of degree zero. **Divisors.descend** obtains the base class.

For a nontrivial cube root of unity $w$, solve $u=w\sigma(u)$. Its divisor is diagonal. The corresponding downstairs divisor class is killed by pullback. If the class were zero, a downstairs function would pull back to an invariant function with the same divisor as $u$. Their ratio is constant, forcing $u$ to be invariant, contrary to $w\ne1$. Thus **kernelPoint** gives a nonzero $a$ with $i(a)=0$. Since $ui=[3]$ for the norm map $u$, the three ordinary points $0,a,2a$ are distinct.

For each of the nine anti-diagonal points, **antiPreimage** gives a lift. Translate each lift by the three ordinary points just constructed. **twentySeven** checks injectivity directly. This is the lower count used by **kernelCoordinates**.

For the upper bound, **vertical** considers an element $(0,b,-b)$ in the kernel. Equality of the two translates makes $jb$ deck-invariant. The descent theorem then makes reflection act by negation on $jb$, while the quotient map makes it act trivially. Pushing down gives $4b=0$, and $3b=0$ gives $b=0$. **ordinaryInjective** applies this calculation to differences.

**From points to divisors.** [PointAction.lean](PointAction.lean) uses the defining property of the free abelian group on the geometric base points. A map on points extends additively to divisors. Generation from zero and point divisors by subtraction proves **PointDivisors.determine**, so two additive maps that agree on points agree everywhere. Let $f$ act on base points and let $k(x)$ be the sheet of the image of $(x,0)$. **PointDivisors.first** constructs $B$ by extending $x\mapsto [f(x)]$ separately in the component $k(x)$, with zero in the other two. The offset may vary with $x$. With $R(a,b,c)=(b,c,a)$ and prescribed sign $d$ on sheet labels, the full action is
```math
T(a,b,c)=B(a)+R^{-d}B(b)+R^d B(c).
```
**PointDivisors.single** checks the formula $(x,j)\mapsto(f(x),k(x)+dj)$ on every generator. **degreeFirst** and **degreeTransport** derive preservation of degree from degree one on points. **SheetMap.turn** proves $TR=R^dT$. **total** shows that diagonal divisors stay diagonal and computes the divisor downstairs by adding the three components of $B(a)$.

The Abel maps may use origins that move under Frobenius. Let $U$ be the additive extension of the Abel map on the cover. If the values on points satisfy $U(TP)=F(U(P))+c$, with one constant $c$ independent of the point and sheet, **upperAffine** gives
```math
U(TD)=F(U(D))+\deg(D)c.
```
**lowerAffine** gives the same identity downstairs with its own constant. Thus **upstairs** and **downstairs** prove equivariance on degree-zero classes. [SheetAction.lean](SheetAction.lean) uses these identities for **BaseAction.onClass** and **pullI**.

**Principal divisors from local rings.** [LocalRings.lean](LocalRings.lean) takes the coefficient of a divisor at a point by extending the indicator of that point to the free abelian group. **finiteSupport** restricts any divisor to a finite list without changing it. Removing one point at a time proves **coeffExt** and **sheetExt**, so the coefficients determine the divisor. **atImage** shows that the signed transport $T$ carries each coefficient to its image on the correct sheet.

Write $\varphi$ for the action on functions and $P'$ for the signed image of $P$. For nonzero $u$ set
```math
v(u)=\operatorname{ord}_P(u),\qquad w(u)=\operatorname{ord}_{P'}(\varphi u).
```
Suppose a function regular at $P$ maps to one regular at $P'$. Thus $v(u)\ge0$ implies $w(u)\ge0$. Applying this to $y/x$ gives monotonicity, so equal $v$-orders imply equal $w$-orders. Choose $t$ with $v(t)=1$. Comparing a nonnegative order with $t^{v(u)}$ and using inversion for negative orders gives **LocalOrder.scale**, namely $w(u)=v(u)w(t)$. Since $\varphi$ is onto, an order-one function at $P'$ has a preimage. The nonnegative integer $w(t)$ must therefore be one. **LocalOrder.unique** and **LocalRings.exactOrder** give $w=v$.

The base point permutation and the invertible signed shift cover every target point. **LocalRings.divisor** combines the local equalities to prove $\operatorname{div}(\varphi u)=T(\operatorname{div} u)$. The forward regularity condition alone permits nontrivial changes of scale. The test below uses $X\mapsto X^2$ to exhibit that distinction.

For the deck generator $\sigma$, regularity at sheet $j+1$ implies regularity of the image at sheet $j$. The identity $\sigma^3=1$ gives surjectivity on functions. Applying **LocalRings.compareAt** now gives
```math
\operatorname{ord}_{x,j}(\sigma u)=\operatorname{ord}_{x,j+1}(u),\qquad
\operatorname{div}(\sigma u)=\operatorname{rotate}(\operatorname{div} u).
```
**LocalRings.deckLaw** proves the second equality by coefficient extensionality. The descent and counting lemmas take this law explicitly. **DeckData.invariant** and **DeckData.ontoPlane** supply the proof. The corresponding rotation law on divisor classes remains an input.

The two principal-divisor identities together give equal divisors for $\sigma\varphi(u)$ and $\varphi(\sigma^d u)$ when $u\ne0$. The following steps explain why the functions themselves agree.

1. **rootOfConstant** applies closure of the constants to the monomial of any positive degree. Hence every nonzero constant has a constant preimage under $\varphi$, which acts there by the $p$th power. The field map is injective, so a nonzero function with constant image is itself constant. Applying this to a ratio proves **reflectDiv**. If two transported principal divisors agree then the original divisors agree.
2. If $v,w$ have the same divisor, the deck generator fixes their ratio. Hence $\sigma(v)w=v\sigma(w)$. If the same identity holds for $v+1,w+1$, subtraction gives $(\sigma(v)-v)(w-v)=0$. Thus **rigid** gives equality whenever $v$ is moved.
3. **reflectFixed** proves that if $\varphi(u)$ is fixed, so is $u$. **reflectDiv** first gives equal divisors for $u$ and $\sigma u$ when $u\ne0$. Use the same comparison after adding one. A zero argument satisfies the cross-product identity directly.
4. **onMoved** now applies the comparison to the two composites. For a fixed argument, **conjugate** adds a moved argument and cancels it by additivity. This proves **split** and **exchange** with the same sign as the action on divisor classes.

**The ordinary projection from divisors.** In [Character.lean](Character.lean), let $a$ be a degree-zero divisor whose class pulls back to zero. **functionOfKernel** obtains a function $u$ with divisor $(a,a,a)$. Its deck ratio $c=\sigma(u)/u$ has zero divisor. The deck generator fixes $c$, so $\sigma^3=1$ gives $c^3=1$. The action $\varphi$ on coefficients takes $c$ to $c^p=c^2$. Write $b$ for the base divisor under $\operatorname{div}(\varphi u)$. Its class is the Frobenius image of $[a]$. The two cases of **BaseAction.sign** are

| $d$ | Ratio for $\varphi u$ | Fixed function | Principal divisor downstairs | $F[a]$ |
|---|---|---|---|---|
| $1$ | $c^2$ | $u\varphi u$ | $a+b$ | $-[a]$ |
| $-1$ | $c$ | $u^2\varphi u$ | $2a+b$ | $[a]$ |

In the second row, $3[a]=0$ follows from norm after pullback. For $(x,y,-y)\in\ker\Theta$, **squareKernel** uses $F^2=1$ on the elliptic anti-diagonal to put $(F^2-1)x$ in the pullback kernel. Its sign is therefore $-d$. In the ordinary coordinates below, **signedDelta** forces $\ell=0$. This gives $x\in W_e$ without a map from the full Jacobian to $A/W_e$ as an input.

In [Bridge.lean](Bridge.lean), **DeckData.kernelU** applies that argument to each kernel point. Label its triples by $9i+3j+k$. **coversLabels** uses the 27 constructed points and the finite list bound to fill all labels. **kernelCoordinates** concludes that the ordinary projection gives a bijection from the full geometric kernel to the triples. **kernelImage** then proves both inclusions between the ordinary projection and $(F-d)A[3]$. This proves the 27-point count under the indicated laws. Its interpretation as the degree also uses étaleness.

#### Independent count via the adjoint

The following alternative is separate from the hypotheses of **ThetaMinimum.minimum**. **Duality** asks for an injection of the adjoint kernel into the original kernel after the three-torsion condition is proved. Here is the geometric justification outside Lean. Interpreting the product formula as an equality of morphisms also bounds the scheme kernel by $A[3]\times\Delta D[3]$. Indeed the same two linear equations hold on every test scheme. The kernel is finite étale in this characteristic, and the source and target have equal dimension. The adjoint kernel is the Cartier dual under the principal polarizations by [Milne, Theorem 11.1](https://www.jmilne.org/math/xnotes/AVs.pdf#page=18). Over the algebraic closure these two kernels have equally many points. The Lean argument needs no choice of an equivariant duality isomorphism.

**kernelPairs** starts with the $81\cdot9=729$ distinct points of the composite kernel obtained from the torsion inputs. Each maps into the adjoint kernel. Choose one preimage in each occupied fiber and subtract it. The image and the difference recover the original point. With **Duality** this gives an injection into ordered pairs of points of $\ker\Theta$. **exactSize** injects the 729 indices into ordered pairs of the 27 available labels. A missing label would contradict **fills**.

### Interpreting the cover laws

In [Bridge.lean](Bridge.lean) the direction variable is $d=-e$ in $\mathbb F_3$. The types in [ThetaWitness.Covers](Descent.lean) are as follows.

| Lean type | Mathematical object |
| --- | --- |
| leftKer.geom.Product, rightKer.geom.Product | Geometric points of the source and target products $A\times P_e$, $A\times P_{-e}$ |
| Hom models | Base-field homomorphisms from $\mathcal J_e$ to $\mathcal J_{-e}$ |
| P | Geometric homomorphisms from the source Jacobian to its dual |

**Constructing the ordinary coordinates.** Write $N=F^2-1$ on $A[3]$. In [Surface.lean](Surface.lean), **Conjugates.nReal** and **nNil** prove $N=FS$ and $N^2=0$. Given the conjugate factor laws, an idempotent projection $P$, third preimages and one nonzero point $z$ of $A[3]$, **seedExists** produces $x$ on the first axis with $Nx\ne0$. Indeed, if $Sz=0$ and $3y=z$, then $Sy$ belongs to $A[3]$ and $S(Sy)=z$. Thus $S$ moves some point away from zero. Frobenius is injective on this torsion group. For any $q$ with $Nq\ne0$, at least one of $Pq,P(Fq)$ has nonzero $N$-image by the projection exchange law.

In [Jordan.lean](Jordan.lean), **Seed.lineInj** applies $N$ to a relation between $x,Nx$. **blockInj** separates their span from its Frobenius image by applying $P$. For $d=\pm1$ the change of coordinates **mix** sends $((i,j),(\ell,k))$ to the following coefficients in the ordered list $x,Nx,Fx,FNx$.
```math
(i+\ell,\ d(k-j),\ d(\ell-i),\ j+k+d(\ell-i)).
```
**Seed.injective** and **plus** give the additive chart. **Arithmetic.allThree** uses an injection of $A[3]$ into 81 labels to prove surjectivity. **Ambient.basis** in [Ambient.lean](Ambient.lean) uses only additivity, Frobenius compatibility and identification of the chosen point to exchange the blocks when $d$ changes sign. The existence lemma is separate. The cover data still use a chosen point on each side.

In [Frobenius.lean](Frobenius.lean), write $V$ as $((i,j),(\ell,k))$ in the chart above. Here $d=-e$ is a scalar. **Arithmetic.twice** derives the action of $2F$ from the orbit calculation. Doubling again gives
```math
F((i,j),(\ell,k))=((-di,-dj+2i),(d\ell,dk+2\ell)).
```
**imageW** proves that $(F-d)V$ consists of exactly the points with $\ell=0$. Thus the generator with $\ell=1$ maps to $d$ times itself modulo that image. **deckSplit** and **deckExchange** use **BaseAction.onClass**. The derived ordinary pullback identity and the elliptic pullback law give **splitF** and **exchangedF** on the two Prym inclusions.

**DeckData** interprets $K(w,z)$ as vanishing of $\Theta(w,z,-z)$ in the charts. **add**, **sub** and **frob** derive closure from the point actions. Given a triple $w$, take its kernel point and subtract it from its second Frobenius iterate. The plane coordinate vanishes. As $w$ varies the ordinary differences are precisely $(0,j,0)$ by **secondDifference** and the formula for $F$. This proves **middleAxis**.

Conversely **fixedDifference** and **antiPreimage** use the deck trace and invariant bundle descent to put every anti-diagonal point in the intersection. **ontoPlane** applies **DeckData.kernelU** to the resulting point. The induced map from $(k,i)$ to $z$ is onto, hence injective on nine points by **planeInjective**. Thus **kernelGraph** identifies $K((i,j,k),z)$ with $z=g(k,i)$ and **ordinaryKernel** recovers the exact middle axis. No deck characters or character signs are inputs. Additivity and Frobenius compatibility give the two nonzero diagonal coefficients.

#### Constructing the ordinary operator on an image

[SevenFactor.lean](SevenFactor.lean) begins with an additive group $X$ with maps $F,V,P$. The inputs are surjectivity of $F$ and multiplication by seven, $FV=VF=[p]$, exchange of the two axes by $F$, and the projected trace
```math
P F^2+P V^2=[3-2p]P.
```
Use $B=F^2+[p+9]$ here to distinguish the numerator from the nilpotent operator on three-torsion below. **torsionTest** proves that $PF^4x=Px$ for $7x=0$ is equivalent to $PF^2x=-Px$ there. **criterion** makes this equivalent to the existence of an additive $U$ with $U[7]=PB$. Its proof factors through the surjection $[7]$ by testing the kernel. **iffPair** proves the converse for the existing **Conjugates** interface as well, using the integral generator in [Surface.lean](Surface.lean).

**How to obtain the test on a different group.** [SevenImage.lean](SevenImage.lean) constructs the group
```math
Y=\{(7x,Bx):x\in X\}\subset X^2.
```
The kernel of $X\to Y$ is $X[7]\cap\ker B$. The group carries the coordinatewise maps $F,V,P$. The projected trace and the exchange law give the full trace on $X$, hence **quadratic** gives $B^2=21B-49[100323033]$. For $x=7t$, the companion map
```math
L(a,b)=(b,3b-100323033a)
```
sends $(7x,Bx)$ to $(7Bt,B^2t)$. This proves membership using a seventh preimage in $X$. **genSeven** and **genPolynomial** show $L[7]=B_Y$ and $L^2=3L-[100323033]$. Thus **rational** obtains the torsion test on $Y$ with no such test assumed on $X$. **chosen** identifies the divided map with $PL$, and **actual** identifies the generator in the existing witness calculation with $L$ on both axes.

**Both traces and the adjoint.** Write $W=3P-U$. Evaluating on $7x$ gives $W[7]=PV^2+[p+9]P$. With $T=3-2p$, **summed** and **second** give
```math
U+W=3P,\qquad UF^2+WV^2=sP,\qquad
7s=T^2-2p^2+(p+9)T,\qquad s=-6320350935.
```
Consequently $3T-2s=7D\equiv7\bmod49$. Cancellation here uses surjectivity of multiplication by seven on the argument. For the product polarization, **numeratorDual** uses that $F$ and $V$ are adjoints and that $P$ is self-adjoint. **component** uses local frames for $[7]$ and regularity of additive maps with adjoints in both directions of the correspondence. [FiniteCover.cancel](Sections.lean) gives regularity of $U$ and **dualUnique** identifies its adjoint with $W$. The constructors **surface** and **change** feed these data into the existing interfaces.

**Compatibility.** Multiplication by seven acts as the identity on three-torsion. **liftThree** multiplies a preimage by seven to lift a three-torsion point of $Y$ to one of $X$. **injectThree** and **boundThree** preserve a nonzero point and the 81-point bound. With an idempotent projector, third preimages, a nonzero three-torsion point and an additive Frobenius-compatible isomorphism to the second group, **seeds** constructs the two choices of Jordan point together and verifies the exchange of blocks.

#### Regular maps and the first projection

[ImageSpace.lean](ImageSpace.lean) equips $Y$ with the structure induced by its inclusion in $X^2$. Opens are traces of ambient opens. Regular functions are locally restrictions of ambient regular functions. **ThetaSections.into** proves that one can check regularity after the inclusion. This uses the gluing axiom in the source space. The ambient product and group laws in **Square**, together with regularity of $F,P$, now give regularity of the chart $q_7(x)=(7x,Bx)$, the companion, the lifted Frobenius and projection, and the component $U$. This route needs no frame for multiplication by seven on $Y$.

Write $a:Y\to X$ for the first coordinate. We have $a q_7=[7]$ and $q_7 a=[7]$. The latter kills the kernel of $a$. A finite list covering $X[7]$ therefore suffices to enumerate that kernel on the first axis. In detail, if $q_7(x)$ is in the kernel then $7x=0$. **finiteAxis** filters the list and removes repetitions. **axis** and **opposite** identify the two axes as the images of the respective summands. On the kernel $[p]=[-1]$, so Frobenius exchanges the two axis kernels with inverse $-V$. **sameCount** gives the same number $n$ on either axis.

[ImageDual.lean](ImageDual.lean) uses **AbelPull** on each elliptic axis. This hypothesis identifies the dual on a point $x$ with the sum of the points above $x$ minus the sum above zero, both taken with multiplicity one. For $x=a(z)$, **translated** proves that adding $z$ to the points over zero enumerates the fiber over $x$. Summing gives $a^\dagger a(z)=[n]z$ on that axis. The equal counts and additivity give the product identity. Dualizing $q_7 a=[7]$ gives $a^\dagger q_7^\dagger=[7]$. Surjectivity of $[7]$ and of $a$ gives surjectivity of $[n]$. This argument works with a nontrivial kernel.

For a commuting square $a u=f a$ and a proposed additive adjoint $w$ with $a w=f^\dagger a$, dualization gives $u^\dagger a^\dagger=a^\dagger f^\dagger$. Evaluate on $a(z)$ to obtain $u^\dagger([n]z)=w([n]z)$. **Adjoints.reflect** concludes by surjectivity. **Geometry.product** applies this to Frobenius and the projector. It uses regularity of $U$ and **dualUnique** to identify its adjoint and then proves that the companion has adjoint $3-L$.

**Scope.** The argument needs the original group laws, idempotence, finiteness of seven-torsion, the ambient product laws, regularity and adjoints of the two source maps, existence of adjoints for regular additive maps between the two spaces, and the elliptic pullback identification. Constructing the original elliptic factor and identifying the induced space with the geometric image remain open. So do verification of those hypotheses on the actual polarizations and the identifications with the two covers.

#### Why the projection fibers have multiplicity one under the local hypotheses

[ImageFiber.lean](ImageFiber.lean) gives another way to supply **AbelPull**. On either axis, lift a point $z$ to $x$ with $q_7(x)=z$ on the corresponding source axis. In parameters translated to the origins, the composite $a q_7$ is multiplication by seven. **Composite** requires this chain identity for the two local pullbacks on a normalized parameter. It also requires that the multiplicity used in the divisor formula be the order of the parameter pulled through $a$.

Write the linear part of the formal addition law as $\ell u+r v$. Restricting it to each axis gives $\ell=r=1$. **Parameter.slope** computes the linear coefficient of repeated addition, starting at zero. It is seven for the composite and is nonzero since $234087072\cdot7=1638609503+1$. Thus the composite has order one. **LocalPull.simple** proves that a zero of order greater than one cannot pull back to a simple zero. Dividing by a uniformizer would give a product of two positive-order factors upstairs. Applying this to the pullback through $q_7$ shows that the order through $a$ is already one.

**WeightedPull.abel** converts a divisor sum with local multiplicities to **AbelPull** on both axes. The geometric inputs now include the weighted divisor formula, the two local pullbacks and their composition in translated parameters, and the first-order laws of the source formal group. These still have to be verified for the actual varieties.

#### From three-torsion to nine-torsion

**The two elliptic factors.** In [Surface.lean](Surface.lean), $P$ projects onto one summand over the algebraic closure. Write $F$ for Frobenius, $V$ for Verschiebung, $T=3-2p$ and $D=401292123$ as in the [conductor calculation](#which-ordinary-orders-occur-in-the-quadratic-calculation). The input laws include $FV=VF=p$, $PF=F-FP$ and $P(F^2+V^2)=TP$. Apply the last identity at $Fx$ and add $F$ times the identity at $x$. Surjectivity gives $F^2+V^2=T$ on both summands. Hence $S=F+V$ has square three and $SF=F^2+p$.

Take an elliptic endomorphism $U$ and its conjugate $W$ on the first summand, extended by zero. The trace inputs are $U+W=tP$ and $UF^2+WV^2=sP$. Set $v=Tt-2s$. **traceCriterion** proves that the existence of a pair of trace coordinates with $49\nmid v$ distinguishes the full order from the conductor-seven order under **Between**. The endomorphisms realizing the two trace identities on the actual variety remain geometric inputs. The proof works for any such pair with $49\nmid v$.

Put $\Delta=F^2-V^2$, $G=U-W$. Then $\Delta^2=-49D$, $G\Delta=-vP$ and $49DG=vP\Delta$. The inverse table in **coeffEq** gives $av+49b=7$. For $B=aDG+bP\Delta$ we have $49B=7P\Delta$. Evaluating at a seventh of each input proves $7B=P\Delta$. Since $FP\Delta V=p(1-P)\Delta$, the formulas
```math
Y=B-FBV+234087072(1-P)\Delta,\qquad
\lambda=4Y+12-(F^2+p+9)
```
give $7Y=\Delta$ and $7\lambda=F^2+p+9$. Here $7\cdot234087072=p+1$. These identities hold on the full point group including points killed by seven.

**Changing the polarization.** The [smooth theta construction](../genus2-theta-fixed/README.md) has $H=2+S$ relative to the product polarization. The projection $P$ is self-adjoint on the product, where $U^\dagger=W$. **Conjugates.dual** assembles an adjoint for $\lambda$ there. Taking the adjoint of the sevenfold identity and using $F^2+V^2=T$ gives $\lambda^\dagger=3-\lambda$ by taking sevenths of inputs. **changeInverse** checks $H^{-1}=2-S$ in both orders. The change of adjunction law requires $vH=Hw$ to transport a product adjoint $v$ to a smooth adjoint $w$. **vH** and **barH** establish this with $w=v$ for $V$ and $3-\lambda$. No self-adjoint projection on the smooth surface is assumed.

**Lifting the ordinary chart.** [Basis.lean](Basis.lean) uses the generator constructed above. The point calculation uses
```math
J=2F+5S-4S\lambda,\qquad 7J=2F-S,\qquad (2F-S)^2=3-4p=-49R.
```
The middle equality follows by applying $S$ to the order relation and substituting $F^2+p=SF$ and $S^2=3$. To deduce commutation with $S$ and $J^2=-R$, take preimages under seven and 49 on geometric points. Cancelling seven on the output would lose information on seven-torsion.

On the two ordinary generators modulo three, **onGenerator** computes $S$ from $SF$ and the known Frobenius coordinates. The resulting $J$ eigenvalues are $\epsilon=d,-d$ respectively. Given any third $x$ of such a generator, **generatorLift** takes $z=-4x-\epsilon Jx$. Then $3z=3x$ and $Jz=4\epsilon z$. In [Ordinary.lean](Ordinary.lean) the two lifts and their $S$ images give a chart. Tripling a relation reduces it to the original basis. Its coefficients are multiples of three, so the original basis applies again and all coefficients vanish modulo nine. For surjectivity, first match the triple, then correct the difference in $A[3]$. This uses **Arithmetic.allThree** for the constructed three-torsion chart. **imageRead** evaluates the signed numerator on every point in this new basis.

**Chart.lift** derives $9a=0$ from $3Sa=0$, using additivity and $S^2=[3]$. **Chart.membership** and **Chart.coverKernel** prove both directions of the vanishing tests for $\Theta$ on chart points and for $\Theta(S,1)$ on all product points. **kernelLifts** gives the explicit coordinate preimages. In [Ambient.lean](Ambient.lean), **PrymBlock.anti** evaluates both row differences on the anti-diagonal with **liftValue**. **Ambient.transfer** combines this calculation with **imageRead**. The graph condition forces the ordinary image into three-torsion, so **Ambient.vanish** needs just the identification of the ordinary three-torsion charts in opposite order.

#### Construction on geometric points

[Sixth.lean](Sixth.lean) proves that the lattice congruences suffice to divide by six on points. For $q=(a,b,c,w)$, **killTwo** uses $\tau x=x$ on two-torsion and the evenness of $a+b,c+w$. On three-torsion both output coordinates of the numerator vanish modulo three by **multiples**. **killThree** transfers this to every three-torsion point using the lifted basis. If $6x=0$, write $x=3x-2x$. The two summands are killed by two and three respectively. Hence $q$ kills the kernel of $[6]$.

For each $y$, choose $x$ with $6x=y$ and evaluate $q$ on $x$. By **factorPoints** the result is independent of the choice and additive. **Ambient.rows** applies this to all four entries of either block. These divided maps match the kernels. The geometric argument uses the integral numerators on a scaled chart.

[Descent.lean](Descent.lean) uses $X(x,v)=ISx+L[6]v$ and $Y(x,v)=I'Tx+L'mv$ where $I,L$ are the ordinary and Prym inclusions, primes indicate the target, $m=6C_e$ and $T=sT_e$. The graph test at $(x,[6]v)$ implies $Y=0$ on $\ker X$. The difference formulas in [Rationality.lean](Rationality.lean) give constancy of $Y$ on every fiber. The reflection trace and divisibility make $X$ surjective as explained below. Thus **pointWitness** gives a unique additive map $F$ with $FX=Y$ for the selected sign.

**jComm** and **tComm** prove commutation with ordinary Frobenius. The forward block exchanges rows under Galois and the reverse block exchanges columns. **prymF** derives equivariance using both cover actions. **rational** checks $F$ on the whole source by lifting to the chart. **columns** expresses the three restrictions of $FX$ by compositions and sums of morphisms with adjoints.

#### Descent of regular functions

[Clearing.lean](Clearing.lean) uses $Q=\operatorname{diag}(1,\operatorname{adj}B)\Theta^\dagger$ and $R_X=\operatorname{diag}(2S,1,1)Q$. The two trace identities give $R_X X=[18]$ and $XR_X=[18]$ because $S^2=3$ and the Prym inputs of $X$ are multiplied by six. The ordinary leg of $R_X$ is $2Su$ and its two elliptic legs are the rows of $\operatorname{adj}(B)$ applied to the Prym projections. All three have adjoints. Composing these with the columns of $FX$ and summing gives an adjoint for $F[18]$ by **Polarization.multiple**.

The integer 18 is optimal for this chart. **scalarRequired** tests an arbitrary integer annihilating even just the first Prym coordinate of the kernel. A nonfixed point of order two forces evenness. By **everyAnti**, the anti-diagonal over the minus generator belongs to the intersection. Lift its ordinary coordinate through $S$ and its first elliptic coordinate through six. If $ny=0$ and $6y$ has order three, then $3\mid n$. Since $n$ is also even, $(n/6)(6y)=0$ gives $18\mid n$. **kernelExponent** proves the converse from $R_X X=[18]$ and $R_X(0)=0$.

[Sections.lean](Sections.lean) separates two descent arguments.

1. **FiniteCover.cancel** starts with regularity of $F[18]$. For the map $q=[18]$, the topology input says that an open inverse image detects openness downstairs. Over a sufficiently small open take a basis $1,e_1,\ldots,e_r$ of the algebra of the cover. On each geometric fiber, evaluations distinguish the coefficients. If a function $h$ pulls back to a regular function, write $h(qx)=a(qx)+\sum c_i(qx)e_i(x)$. For fixed $y=qx$ the same values have coefficients $(h(y),0,\ldots,0)$. Uniqueness gives $h(y)=a(y)$, so the regularity of $a$ and locality give regularity of $h$.
2. **Model.fixed** expands a geometric section on an invariant open in a finite independent family of base sections. Equivariance and surjectivity of Frobenius give equal evaluations with the original and conjugated coefficients. Independence forces each coefficient to be fixed. **Model.descend** applies this argument to the pullback of each base section.

For the intended varieties, [Milne, Theorem 8.2](https://www.jmilne.org/math/xnotes/AVs.pdf#page=13) gives a finite étale multiplication map since $p$ is prime to 18. The interpretation of the basis input uses [finite local freeness](https://stacks.math.columbia.edu/tag/02KB) and [the description of geometric fibers](https://stacks.math.columbia.edu/tag/0BL6). See also [descent of morphisms](https://stacks.math.columbia.edu/tag/02VV). The Lean proof still needs these inputs instantiated on actual opens, including base change for sections. The two abstract descent lemmas are candidates for reuse in other studies.

#### Polarization of the descended map

[Adjoint.lean](Adjoint.lean) records adjunction as a relation between point maps of the polarized objects. It requires uniqueness, additivity, symmetry under taking the dual twice, compatibility with sums and scalar multiples, and reversal of composition. The inputs for each cover are the dualities of pullback with norm and of a deck transformation with its inverse. The identifications of the two ordinary surfaces and of the two elliptic factors preserve the principal polarizations. All these laws concern morphisms realized on geometric points.

On the elliptic factor, $\alpha^\dagger=\alpha^2$ implies $\tau^\dagger=-\tau$. From $\pi^\dagger\pi=[p]$, $\pi^2=[-p]$ and surjectivity, $\pi^\dagger=-\pi$. Thus $(\tau\pi)^\dagger=\pi\tau=-\tau\pi$. Taking the dual of each column gives the conjugate transpose. On the ordinary factor write $\Phi$ for Frobenius. In [Pullback.lean](Pullback.lean), **real** uses $\Phi^\dagger=S-\Phi$ to obtain $S^\dagger=S$. **ThetaChange.generator** supplies the adjoint of the maximal order generator. This gives one for $J$ by its integral expression. Now $7J=2\Phi-S$ has adjoint $-7J$. Taking a seventh of the input gives $J^\dagger=-J$. For $T=sT_e$, **Ambient.norm** evaluates $T^\dagger T=[3(p+1)]$.

Write $I$ and $L$ for the ordinary and Prym inclusions, and use primes on the target. Set $m=6C_e$ and $B=\left(\begin{smallmatrix}2&-1\\-1&2\end{smallmatrix}\right)$. The equality $f d_e=h_e$ gives
```math
f\bigl(ISx+L[6]v\bigr)=I'Tx+L'mv.
```
Every source point has this form by **Polarization.onto**. First take a third and apply the reflection trace to lift the point to the product. Then use $S^2=[3]$, thirds on the ordinary factor and halves and thirds on the elliptic factor.

Let $G=f^\dagger$. Dualizing the equality separately on each input yields $SI^\dagger G=T^\dagger I'^\dagger$ and $[6]L^\dagger G=m^\dagger L'^\dagger$. Apply these to the displayed identity. The product polarization kills the mixed terms and leaves the two identities
```math
T^\dagger[3]T=(p+1)S[3]S,\qquad
m^\dagger Bm=(p+1)[6]B[6].
```
Thus **ordinaryGram** and **prymGram** give equality of the projections of $Gf$ and $[p+1]$ under $SI^\dagger$ and $[6]L^\dagger$ on all source points. Taking adjoints again gives equality on $IS$ and both columns of $L[6]$. Their images generate the whole source. **Polarization.full** concludes $Gf=[p+1]$ without cancelling an integer on torsion.

In [Descent.lean](Descent.lean), **Models.descend** applies the two section arguments to the map built by **pointWitness**. **factorThroughCover** produces an additive map pulling back geometric and base sections, unique for the chosen sign. **multiplierOnPoints** establishes the equation for its geometric adjoint before introducing the Hom group of forms. **polarizedDescent** uses the faithful realization of homomorphisms into the source dual in principal coordinates. It identifies $f^\vee\lambda_{-e}f$ with $(p+1)\lambda_e$. The older **gramIdentity** remains a separate check in the integral coordinates.

### Interpreting the restriction law

[Intersection.lean](Intersection.lean) and [Minimum.lean](Minimum.lean) derive the four tests in **Restriction**. The input **Restricts** describes the fixed pair of objects, including their elliptic trace and conjugation laws. [Restriction.lean](Restriction.lean) constructs a presentation for each competing map. It uses the actual morphism in the forward direction and its adjoint in the reverse direction. **targetFactors** transports the ordinary operator along the identification with the other ordinary surface. **forwardComparison** and **reverseComparison** recover the factor equations, thirds and Frobenius preimages from the same data as the witness.

**Reversing a similitude.** Suppose $GF=[k]$ with $k>0$ on the source $X$. Then $\ker F\subset X[k]$. In the first branch of [CountInput](TargetCounts.lean), [Torsion.lean](Torsion.lean) applies when the target $Y$ is divisible and torsion, and $X[N],Y[N]$ have equal finite cardinalities at every positive level, including levels divisible by the characteristic. These are assumptions on the two groups of geometric points. There is no formula $N^8$ imposed at the characteristic.

Set $m=\#X[k]$. If $y$ is missed, choose $z$ so that $y$ is a multiple of each $iz$ for $1\le i\le m$. **Levels.common** constructs such a lift by successive divisions. Pick $N$ killing $z$. For $0\le i\le m$ the sets $F(X[N])+iz$ are disjoint, since a collision would put a positive multiple $(j-i)z$ and hence $y$ in the image. Choose one representative $r(u)$ of each nonempty fiber of $F$. The map
```math
(i,x)\longmapsto (F(x)+iz,\ x-r(F(x)))\quad\text{in }Y[N]\times X[k]
```
is injective. **Levels.gridBound** gives $(m+1)\#X[N]\le m\#Y[N]$, impossible since zero belongs to $X[N]$. This proves **Levels.onto**.

**Counting on the target alone.** The second branch replaces equality of counts with the reflection trace on $Y$ and finiteness of $Y[N]$ for each $N>0$. Both branches use torsion and divisibility on $Y$. In [Transit.lean](Transit.lean), write $B$ for the return from a Jacobian to its three factors and $\Theta$ for the map back. Use $a$ from the target factors to the source factors and $b$ in the opposite direction. Here $ba=1$ uses the onto ordinary identification and its left inverse, together with **Polar.undo** for the reverse elliptic alignment. Set
```math
R=\Theta_X a B_Y,\qquad S=\Theta_Y b B_X.
```
**transitTwice** proves $SR=[9]$ by $B_X\Theta_X=[3]$ and $\Theta_Y B_Y=[3]$. Only the second equality needs the target trace. If $FR(z)=0$, then $R(kz)=0$ and $9kz=0$. [CountInput.onto](TargetCounts.lean) applies **Levels.onto** to $FR$ on $Y$ with kernel bound $9k$. **ofTarget** supplies the same finite list on both sides at each level. Surjectivity of $FR$ implies surjectivity of $F$.

On $F(x)$, the reverse composite is $F(kx)=kF(x)$. Commutation of $F$ with Frobenius also gives $G\Phi_YF(x)=k\Phi_X(x)=\Phi_XGF(x)$. In **reverseMap** these equalities now hold on the entire target.

**Explicit product lifts.** The target cover also has the quotient trace $jv=1+r$ for reflection $r$. Define
```math
Q=\operatorname{diag}(1,\operatorname{adj}(B))\Theta^\dagger,\qquad
\operatorname{adj}(B)=\begin{pmatrix}2&1\\1&2\end{pmatrix}.
```
In [Diagram.lean](Diagram.lean), **backTheta** gives $Q\Theta=[3]$ by the product polarization. For **thetaBack**, write $N=1+d+d^2$ for the deck trace. The ordinary term of $\Theta Q$ is $N$. Expanding the other terms with $jv=1+r$ and $rd=d^2r$ gives $4+d+d^2+2Nr$. Since $Nr=iur=-iu=-N$, the sum is $[3]$ on the full Jacobian.

**productLift** uses this identity on the target. Given a source product point $x$, choose a third $y$ of it componentwise. The point $Q'F\Theta y$ maps to $F\Theta x$ under $\Theta'$. This supplies every lift used below. The argument needs no surjectivity assumption on the target product map.

**Splitting the map.** Write $I$ for the ordinary pullback and $J$ for the Prym inclusion. Denote field Frobenius by $\Phi$ to distinguish it from the competing map $F$. In [Separation.lean](Separation.lean) use the integral polynomials
```math
L=\Phi^2+[p],\qquad U=L^2,\qquad V=[3]\Phi^2-U.
```
On the ordinary part $L=S\Phi$, where $S$ commutes with $\Phi$ and $S^2=[3]$. On the Prym, $\Phi^2$ acts componentwise by $\pi^2=[-p]$ for either sign. Thus on a product point $\Theta(a,v)$ the two polynomials give $I(3\Phi^2 a)$ and $J(3\Pi^2 v)$, with $\Pi$ componentwise Frobenius. This calculation neither cancels three nor requires a unique product lift.

By rationality and additivity $F$ commutes with these polynomial actions. Each ordinary source point can be written as $I(3\Phi^2 a)$ by taking two Frobenius preimages and a third on the geometric group. Applying $F$ and lifting the resulting input of $U$ through the target product puts the result in the target ordinary image. The same reasoning with $V$ gives the Prym assertion. This derives preservation of both images without a mixed-projection hypothesis.

The restriction $C$ on the Prym is now defined by $FJ=J'C$. Injectivity of $J'$ proves uniqueness and additivity. Its values on the two columns define the four entries. On the ordinary side a target representative can be chosen separately for each input. The proof needs no homomorphism lifting the ordinary restriction to $A$.

**Why one torsion level is insufficient.** [Finite.lean](Finite.lean) works on the quotient of the product nine-torsion by the graph with both identification signs positive. This is the image of product nine-torsion in the quotient. It need not exhaust the nine-torsion of the full Jacobian. For source sign $d$ write $i$ for the first ordinary coordinate modulo nine. Let $b=(0,3i)$ if $d=1$ and $b=(3i,0)$ if $d=-1$. Return ordinary coordinate zero and Prym pair $(b,0)$ for a split target or $(b,b)$ for an exchanged target.

**linear** and **independent** give a well-defined additive map. **frobClass** and **commutes** check Frobenius equivariance. At $i=1$ the two output coordinates have nonzero sum, so **escapes** excludes every ordinary representative. This works in both directions. By **noThird**, tripling any representative gives first coordinate zero modulo three. The source generator has first coordinate one modulo three even after adding a graph element. In particular this finite map cannot witness a competing geometric morphism.

**Elliptic bases.** In [Elliptic.lean](Elliptic.lean) use the cubic rotation $\alpha$ with $\alpha^2+\alpha+1=0$ and $\pi\alpha=\alpha^2\pi$. Then $\tau=1+2\alpha$ squares to $-3$ and anticommutes with $\pi$. Take a two-torsion point $R$ moved by Frobenius. The two points $R,\pi R$ are nonzero since $\pi^2=-p$ and $p$ is odd. They differ by hypothesis. **pairTwo** derives the parity test from this independence. The choice of $R$ and the rotation identities are geometric inputs.

Normalize the three-torsion chart so that $\tau$ carries the minus generator to the plus generator. Given any third $x$ of the minus generator, take $v=(\pi-7)x$. Then $3v=3x$ since $-8$ is one modulo three. Also $(\pi+7)v=-(p+49)x=0$ since $9$ divides $p+49$. This is **eigenLift**. In the basis $(\tau v,v)$, tripling both vectors gives the normalized basis of three-torsion. Applying the kernel test there twice gives **Pair.kerNine**. The two actions now follow from the rotation identities and the eigenvalue of $v$.
```math
\pi(i,j)=(7i,-7j),\qquad \tau(i,j)=(j,-3i).
```

**The elliptic centralizer.** [Central.lean](Central.lean) assumes the trace identity $u+u^\dagger=[t]$ with integral $t$ for geometric elliptic endomorphisms and closure under the twist $r\pi=\pi u$. Let $u$ commute with $\pi$ and put $w=u-u^\dagger$. Taking the trace of $\pi u$ gives $w\pi=[n]$. Since $w^\dagger=-w$, the trace law for $w^2$ gives $2w^2=[m]$. Evaluate this on $\pi^2x$ and use $w\pi=[n]$ twice. **skewDivides** gets $2n^2+pm=0$ by scalar faithfulness. Here $2\cdot819304752=p+1$, so $p$ divides $n^2$. In the given field of characteristic $p$, the image of $n$ vanishes. Thus $p$ divides $n$.

Surjectivity of $\pi$ gives $w=-(n/p)\pi$. Therefore $2u=t-(n/p)\pi$. Evaluation at $R$ forces both coefficients even by **pairTwo**. Taking a half of each argument proves **centralizer**, giving $u\in\mathbb Z[\pi]$. For arbitrary $u$, its twist satisfies $\pi r=u\pi$ by $\pi^2=-p$ and surjectivity. Both $X=u+r$ and $Y=\tau(u-r)$ commute with $\pi$. **coordinates** uses $6u=3X-\tau Y$. The choice of sign for $Y$ here is opposite to the convention in the column discussion.

**Constructing a competitor matrix.** On each source axis, apply the two target projections and the inverse elliptic identification. For a restriction column $(u,v)$ this gives $2u-v,2v-u$ in common coordinates. Both have adjoints by composition. The two rows of the adjugate give $3u,3v$. Applying **coordinates** to each yields an integral numerator for eighteen times the original entry.

For $18u=q$ the numerator kills $D[9]$. Testing the two basis vectors gives $a\pm7c=0$, $b-7w=0$ and $3(b+7w)=0$ modulo nine. **Pair.thirdCoefficients** deduces that all four coefficients are divisible by three. Write $q=3q'$. Evaluating $q'$ at $x=3y$ gives $q'(x)=q(y)=18u(y)=6u(x)$. This use of a third avoids cancellation on a group with three-torsion. **SixOrder.matrix** reassembles the four entries and **Comparison.present** identifies the map and dual used throughout.

**Alignment.entry** uses an additive injection identifying the elliptic factors on their three-torsion charts. It transports both bases and derives the entry tables from $f(6x)$ on geometric points. For competitors **Geometry.left** and **Geometry.right** specialize the sixfold equality to the two axes of the Prym square. **Geometry.transport** then obtains the entries of the induced restriction using the same identification as the adjoint calculation.

**Integral coordinates.** The quaternion numerator $q=(a,b,c,w)$ represents six times an entry $f$. On two-torsion take a point $R$ such that $R,\pi R$ form a basis. Since $\tau$ acts trivially there, the coordinates of $f(6R)$ are $a+b,c+w$ modulo two. On nine-torsion, use the basis from the witness. The coordinates of $f(6(i,j))$ are
```math
U=(a+7c)i+(b-7w)j,\qquad V=-3(b+7w)i+(a-7c)j .
```
Evaluating at $(3,0)$ and $(0,3)$ makes the input zero. Reducing the outputs modulo nine forces $3\mid a,c$ and $b\equiv w\bmod3$. Together with the two-torsion test this gives **entryOK**. Evaluating at twice a lift gives the actual action on three-torsion with coordinates $2U/3,2V/3$ modulo three. **liftValue** proves both divisions exact.

**The intersection.** By **everyAnti**, for each $z\in D[3]$ there exists an ordinary point $a$ with $\Theta(a,z,-z)=0$. This uses the invertible diagonal coefficients of the source graph. Apply $F$ to this equality and use the splitting above. The support of the target kernel forces opposite Prym components. **preserves** converts that equality into the plane test for the matrix, including the two divisibility flags.

**Faithfulness on geometric points.** [Quaternion.lean](Quaternion.lean) computes the action in the ordered basis $1,\tau,\pi,\tau\pi$. Left multiplication by $\tau$ takes $(a,b,c,w)$ to $(-3b,a,-3w,c)$. Left multiplication by $\pi$ takes it to $(-pc,pw,a,-b)$. These follow from $\tau^2=-3$, $\pi^2=-p$ and $\pi\tau=-\tau\pi$. Distributing gives **product** and then **compose** for matrices. Moving $\pi$ past the action gives **galois**.

If an integer $n$ kills every point, the point with coordinates $(1,0)$ on three-torsion gives $3\mid n$. For any point $x$ take a third $y$. Then $(n/3)x=ny=0$. Descent on $|n|$ gives $n=0$ in **scalarZero**. Now let a quaternion $z=(a,b,c,w)$ act as zero. Multiplying on the left by its conjugate shows that $a^2+3b^2+pc^2+3pw^2$ kills all points. This forces all four coefficients to vanish. **faithfulValue** applies this to the difference of two quaternions. Testing on both axes gives **faithful** for matrices. The divisibility hypothesis matters here since a single torsion level always has a nonzero scalar annihilator.

**Frobenius and adjunction.** On the common geometric square $D^2$ write $\Pi$ for componentwise Frobenius and $R_0$ for exchange. Let $F$ denote a competing map oriented from split to exchanged and $L,L'$ the two Prym inclusions. **Geometry** gives the sixfold coordinates of the restriction, $FL[6]=L'm$. Apply rationality to both sides. The two cover actions and injectivity of $L'$ give $R_0\Pi m=m\Pi$. Frobenius surjectivity and faithfulness give $\sigma(m)=R_0m$.

**Polar.columns** takes the adjoint of each column of $FL[6]=L'm$ and **adjNumer** gives $m^\dagger L'^\dagger=[6]L^\dagger F^\dagger$. No separate dual of the restricted map enters the geometric presentation. Applying this equality to $FL[6]$ and using $F^\dagger F=[k]$ gives $m^\dagger Bm=[36k]B$ in **weightedGram**. For a reverse competitor, surjectivity transfers the full equation to $FF^\dagger=[k]$ before the same argument. **competing** then supplies all four tests to **restrictionBound**.

### What fails if the intersection is omitted

For $3\mid h$, $t\equiv1\bmod3$ and $t^2<h^2$, put $r=3h^2-t^2$, $k=2h^2$. The two columns
```math
(2h,0,2h,0),\qquad (t-h,1,-t-h,-1)
```
pass the individual lattice and norm equations at $r$ and the real and alternating pairing tests. Yet $k<r$ and their $y$ residues differ. **omittedIntersection** proves these statements without a primality assumption.

At $h=3$, $t=-2$ the characteristic is 23 and the multiplier is 18. **rejected23** checks the full quaternion product with $\pi^2=-23$, the exchange rule, the lattice and all nine anti-diagonal inputs. Only the three inputs with first coordinate zero stay on the anti-diagonal. For example, $(1,0)$ gives the pair $((2,2),(2,1))$, whose sum is $(1,0)$ modulo three. The [independent Rust test](check.rs) checks the same failure. The example explains why the lower bound 24 for the full problem requires the intersection condition.

### Remaining geometric inputs

The explicit ordinary equation is checked in [ModelExample](ModelExample.lean). [Its point group and line sections](ModelRealized.lean) are constructed over any field with the specified data. [The shifted identities](DegreeResult.lean) now hold over closed constants. Realizing the geometric product adjunction and its change under $H$, and the actual identification on the two covers remains open. The [81-point bound on the product](ModelGeometric.lean) still needs to be transported to the covers. The direct model derives the exchange and both trace formulas under those inputs. The point-group laws used here include push-pull, naturality of the elliptic pullback, torsion coordinates, the two quotient traces, the Frobenius identities and divisibility on geometric points. The divisor presentation requires the cyclic action on functions, algebraically closed constants of characteristic different from three, degree and principal divisor rules, and compatibility of the two Picard groups with pullback. **BaseAction** also needs degree-zero representatives on the base, descent of fixed functions to principal divisors, and an additive and multiplicative action on functions raising nonzero constants to the witness prime. **PointDivisors** uses the free abelian group of divisors with degree one on points. **PointAction** requires the signed point action, the two Abel maps with their changes of origin and the interpretation of their sums on degree-zero representatives. **LocalRings** requires a bijection on base points, surjectivity on functions, an order-one parameter at every geometric point and preservation of regularity for both the signed point action and the deck rotation. Realizing these data on the actual curves remains open. The bound of 81 ordinary three-torsion points is used on each cover. The minimum no longer assumes invariant-class descent, the dual kernel count or vanishing of the mixed projections. The geometric presentations still require the realization of the morphisms and their adjoints, a point satisfying **Jordan.Seed** for each cover and Frobenius on the elliptic chart, the field characteristic, elliptic trace and twist laws, the two generator actions and the identification of the elliptic factors, torsion and division on the target, and for the reverse comparison either equal finite counts at every level or the target reflection trace and finite target counts, agreement of adjunction after reversing the objects, and the geometric and base section models. The latter require local frames for multiplication by 18, independence on fibers, the spanning and Frobenius laws on sections, and agreement between regular additive maps and the adjoint relation. Neither a descended witness nor the restriction tests on competitors are supplied as hypotheses.

## Proof map and scope

The modules in the [Lake project](lakefile.toml) use Lean 4.35.0 and Std only. The companion library was inspected at 6cedf744660abed73c0e4e942210e0d50b5a0352. The assembly probes checked additive groups, torsion charts, ordered ring inequalities, multiplication of natural number bounds, finite coordinates and **Quotient.lift**. No external packages, limit overrides or trusted native entries were used. All kernel computations of closed propositions use decidable reduction or definitional equality.

| Claim | Lean declarations | Inheritance and exact scope |
| --- | --- | --- |
| Prime, factorization, trace and norm | ThetaWitness.characteristic, factors, fieldData | Nat.mul_le_mul and Nat.dvd_iff_mod_eq_zero with a balanced interval test. Prime means greater than one with no nontrivial natural factor pair. |
| Integral matrices, descent and weighted identities | ThetaWitness.pryms, weights, pulledBack | Int product coordinates with $\tau^2=-3$, $\pi^2=-p$ and anticommutation. Tests both conjugation rules and the stated order lattice. |
| Nine-torsion actions | ThetaWitness.prymAction, ordinaryScalars, liftShape, sourceLift, ordinaryDescent, liftedImage, antiAction | Fin 9, Fin 3 and exact integer division on lifts in the indicated bases. |
| Sign and graph compatibility | ThetaWitness.matchGraphs, commonSign, graphImage | Every nonzero sign choice, with commonSign conditional on the extra opposite-product relation. The proof of existence does not require commonSign. |
| Induced map on quotients | ThetaWitness.descent | Quotient.lift with explicit assumptions identifying source differences, the two block actions and target differences. This constructs the quotient function. Descent as an algebraic homomorphism uses the geometric quotient theorem. |
| Uniform lower bound | ThetaEndpoint.lowerBound, detImpossible | Int.sq_nonneg, ordered multiplication, determinant descent. Positive odd $p$, positive multiplier, the two norms and congruences, alternating and real pairings, shared $y$ residue. No assumption on the ordinary order. |
| Classification and converse | ThetaEndpoint.small, window, realImpossible, realBox, twoHeavy, extreme, head, rotate, normalize, classify, append, converse, turn | Integer ring and residue calculations. The converse checks Pair. |
| Exact count of ordered pairs | ThetaEndpoint.pairAtInjective, twentyFour | Fin 24, Int.mul_eq_zero and the classification in both directions. Assumes $p\ge11$, $p\equiv2\bmod3$ and an integer square root. |
| Action at equality | ThetaEndpoint.action, endpoint | Nonzero plus-line residue for all permissible triples, with the torsion interpretation as above. |
| Ordinary integral basis | ThetaConductor.leaf, check, join, reduced, squarefree, integralRoot, normEq, parity, integralIff, maximal, noCubeRoot | Integer division, Int.mul_emod, Bézout identities, descent on the positive denominator and the trace and norm equations. |
| Ordinary orders at the witness | ThetaConductor.Between.seven, full, inverseSeven, classify, distinct, realizes, product, excludeSeven | Integer linear combinations of the identity and Frobenius, multiplication in the quadratic algebra, ThetaWitness.fieldData and ThetaOrder.minimalOrder. |
| Restriction on arbitrary ordinary orders | ThetaOrder.parity, completeSquare, imaginary, conductorBound, minimalOrder | Fin 4, Int.add_emod, Int.mul_emod and ordered multiplication. Conditional on Numerator. |
| Obstruction at 13 | ThetaOrder.splitThirteen, exclude2963 | Fin 13, Int.pow_add and Euclidean remainder. Uses Numerator and the odd-power field equation. |
| Polarization on the product | ThetaCover.Diagram.crossU, crossV, sumZero, offDiagonal, polarization, coefficients | Lean.Grind.IntModule supplies the additive laws and scalar actions. Uses the two push-pull formulas, deck trace, reflection and halves. |
| Kernel support and alternative adjoint count | ThetaCover.Diagram.gramKernel, support, killed, trivialPrym, vertical, ordinaryInjective, kernelPairs, exactSize | Subtype.ext, Classical.choose_spec, List.pairwise_map and List.Nodup.length_le_of_subset. Only the alternative count uses Duality. |
| Cyclic norm equation | ThetaCover.Cubic.nonzeroTrace, solve and Divisors.emptyOne, root, unity, normEmpty, normalize | Lean.Grind.Field.of_mul_eq_zero, List.foldl and the two constant polynomials. |
| Descent and direct count | ThetaCover.Sheets.diagonal, total and Divisors.descend, fixedOfSame, kernelPoint, threePoints, twentySeven, coversLabels | Field.inv_mul_cancel, Diagram.antiPreimage and fills. Uses the divisor presentation on three sheets and the rotation identity proved in LocalRings.deckLaw. |
| Twist at the witness | ThetaTwist.representatives, classes, translation, cycle, rationalRoot, sixth, twist | Fin 9 and Fin 3 with the Witness chart. Lean.Grind.Field.of_mul_eq_zero, CommSemiring.mul_pow and Semiring.pow_add. Uses the label permutation and equivariant ordinates. |
| Fixed inversion orbits | ThetaTwist.overIff, thirdChart, Rotation.fixesLine, fixedClass, distinctSheets, overSame, OrbitMap.fiber, orbitTwist | ThetaWitness.liftShape, Prod.ext and congrArg on Fin 9. Uses the conjugate differences and quotient action. |
| Short model | ThetaTwist.Model.vanish, Fiber.injective, action, nonzero, ordinate, shortTwist | Diagram.mapZero, mapNeg and Field.of_mul_eq_zero. Uses the rotation and geometric fiber laws. |
| Ordinary three-torsion | ThetaWitness.Conjugates.seedExists, Jordan.Seed.injective, plus, twice, swap, Arithmetic.allThree, Ambient.basis | The existence lemma uses the projection, conjugate factors, third preimages and nontrivial three-torsion. The chart uses a chosen point. Coverage uses Diagram.fills and the size bound. |
| Point divisors and Abel maps | ThetaWitness.PointDivisors.firstPoint, single, degreeFirst, PointAction.degreeTransport, lowerAffine, upperAffine, downstairs, upstairs | The free extension and uniqueness properties, degree one on points, additive Frobenius maps and a constant change of origin for each Abel map. |
| Orders and principal divisors | ThetaWitness.LocalOrder.monotone, scale, unique, PointDivisors.coeffExt, sheetExt, PointAction.atImage, LocalRings.compareAt, exactOrder, rotateCoeff, deckLaw, divisor | Point generation and extension, additivity of orders on products, local parameters, the bijection on points, surjectivity on functions and forward preservation of regularity for both actions. |
| Frobenius on the three sheets | ThetaWitness.SheetMap.turn, total, BaseAction.proportional, rigid, rootOfConstant, reflectDiv, reflectFixed, conjugate, diagonal, pullI, onClass | The derived point transport and class identities, algebraically closed constants, LocalRings.divisor, LocalRings.deckLaw and the class action from Divisors. |
| Deck and Prym actions | ThetaWitness.imageW, Arithmetic.ordinaryAction, deckSplit, deckExchange, splitF, exchangedF, onKernel | Fin 3 arithmetic, Diagram.mapZero and mapNeg. Uses BaseAction.onClass and pullI, the two torsion actions and elliptic pullback compatibility. |
| Factor kernels | ThetaCover.Diagram.fixedDifference, antiPreimage and ThetaWitness.middleAxis, DeckData.ontoPlane, prymKernel, ordinaryKernel, factorKernels | The deck trace, invariant descent and secondDifference give the two inclusions. Uses DeckData. |
| Pullback character | ThetaWitness.BaseAction.ratio, functionOfKernel, power, sign | Divisors.equal and fixed, the BaseAction laws and the residue of the witness prime modulo three. |
| Projection and graph | ThetaWitness.Arithmetic.squareKernel, signedDelta, projection, DeckData.kernelU, kernelCoordinates, kernelImage, kernelTotal, kernelGraph | The character calculation, both torsion charts, coversLabels, imageW and planeInjective. |
| Explicit ordinary curve | [ModelEquation](ModelEquation.lean), [ModelExample](ModelExample.lean), Example.geometry | Characteristic and a square root of minus one. No supplied point count. |
| Chord group and line sections | [ModelChord](ModelChord.lean), [ModelGroup](ModelGroup.lean), [ModelRealized](ModelRealized.lean), Cubic.sections | Smooth short equation in characteristic different from two. Example.Realized.data supplies these conditions. |
| Coordinate action | [ModelPower](ModelPower.lean), [ModelAction](ModelAction.lean), [ModelCoordinate](ModelCoordinate.lean), Example.Realized.action | Exact characteristic and existence of field roots. |
| Division and torsion | [ModelQuotient](ModelQuotient.lean), [ModelHorner](ModelHorner.lean), [ModelLeading](ModelLeading.lean), [ModelDivision](ModelDivision.lean), [ModelBounds](ModelBounds.lean), [ModelGeometric](ModelGeometric.lean) | Smooth equation, characteristic different from two and the relevant odd prime for the bounds. Algebraic closure for division. |
| Ordinary Frobenius and trace | [ModelShift](ModelShift.lean), [ModelAxes](ModelAxes.lean), [ModelTrace](ModelTrace.lean), [Example.Geometric.curveTrace](DegreeResult.lean) | Specified field data and algebraic closure in the indicated characteristic. [The degree laws](DegreeActual.lean) give every shift. |
| Simple pole at infinity | [PicardAffine](PicardAffine.lean), [PicardInfinity](PicardInfinity.lean), [PicardPeak](PicardPeak.lean), [PicardPole](PicardPole.lean) | Smooth short cubic, characteristic different from two, algebraically closed constants. Regularity is expressed by local polynomial fractions. |
| Elliptic divisor classes | [DivZero.criterion](PicardDivisor.lean), [abelSum](PicardClasses.lean), [pullAll](PicardResult.lean) | Smooth cubic over closed constants with the given field data for the explicit action. |
| Exchange on factor classes | [swapAdjoint](PicardExchange.lean), [factorProduct](PicardProduct.lean) | The paired action uses the two equations. The product conclusion uses [actualSquare](AddProduct.lean) and [actualCover](ScalarProduct.lean). It still requires geometric adjunction and comparison with factor classes. |
| Direct basis and graph | [ModelProof](ModelProof.lean), [ModelGraph](ModelGraph.lean), Example.Geometric.labels, exchangeFour, [curveBoth and curveProduct](DegreeResult.lean) | The labels on seven-torsion and the fourth power test use the explicit curve over closed constants. The Jordan seeds use the proved shifts. The frame is supplied by [scalarSeven and actualCover](ScalarProduct.lean). [ordinaryGraph](LineResult.lean) gives regularity without product duality. |
| Translated origin lines | [swapMatch and projMatch](LineAdjoint.lean), [bothMatches](LineReverse.lean) | Exchange and projection are proved. [AdditionLaw](LineSum.lean) is proved on the product, giving both component and generator pullbacks in both directions. |
| Trace identities and product adjoint | ThetaWitness.SevenFactor.torsionTest, criterion, first, second, residue, iffPair, component | Projected Frobenius trace, exchange, division by seven, the seven-torsion test and product regularity model. |
| Image and compatible points | ThetaWitness.SevenFactor.quadratic, Image.factor, genSeven, rational, actual, boundThree, seeds | The original seven-factor laws without the torsion test. Seed construction also uses the idempotent projection, thirds, a nonzero three-torsion point and the identification. |
| Restricted image and first projection | ThetaSections.into, Image.chart, companion, componentReg, axis, opposite, sameCount, finiteAxis | Ambient product and group laws, regularity of source maps, projection idempotence and finite source seven-torsion. |
| Product adjunction on the image | Image.degreeFromPull, ProjectionData.norm, ontoDegree, Adjoints.reflect, Geometry.product | Source adjoints, existence of adjoints for regular additive maps and AbelPull on both axes. |
| Local multiplicities | LocalPull.simple, Parameter.slope, simpleSeven, Composite.one, WeightedPull.unramified, abel | Local pullbacks preserving positive order, the parameter and composition laws, and the weighted divisor formula. |
| Ordinary surface | ThetaWitness.traceCriterion, Conjugates.both, realSquare, deltaSquare, gapDelta, gapScaled, coeffEq, axisSeven, transport, rootSeven, order | ThetaConductor.classify, scalar composition on integer modules, exchange of the two factors, the two trace identities and seventh preimages. |
| Changed line | [changed](LineChanged.lean), [powerLaw](LinePower.lean), Conjugates.changeInverse, vH, barH | Direct comparison by translating the new line. The separate ThetaChange interface still assumes transport to the geometric diagram. |
| Shared ordinary operators | ThetaWitness.Polarization.targetFactors, forwardComparison, reverseComparison | Polarization.undo and Ambient.equivA, mapShift, the elliptic identification and source division. |
| Ordinary generator and lifts | ThetaWitness.OrdinaryData.seven, commute, square, onGenerator, eigen, generatorLift | IntModule identities, the order equation and divisibility by seven and three. |
| Ordinary nine-torsion chart | ThetaWitness.Roots.incRead, readTriple, faithful, complete, chart, imageRead | Fin 9 reductions, additivity and the constructed three-torsion chart. |
| Division on geometric points | ThetaIntersection.multiples, Alignment.killTwo, killThree, killSix, factorPoints, divide and ThetaWitness.Ambient.rows | entryOK, lifted three-torsion, halves and thirds. Classical.choose supplies preimages. |
| Ambient action | ThetaWitness.PrymBlock.anti, Ambient.transfer, vanish | Alignment.entry on four sixfold Prym maps, liftValue, antiAction and Ambient.basis. |
| Vanishing on the product and the S-cover | ThetaWitness.Chart.lift, membership, coverKernel | Additivity, the square of S, the action on the ordinary chart and the support theorem. |
| Identifications and lifts | ThetaWitness.graphCoordinates, kernelLifts, mapsKernel | Finite-plane additivity, injectivity and equivariance. No input graph signs. |
| Adjoint of each column | ThetaIntersection.Adjoints.transfer, Polar.tau, pi, mixed, value, columns | Uniqueness, composition, scalar and sum rules, the rotation and Frobenius adjoints, deck and norm. |
| Ordinary block adjoint | ThetaWitness.Polarization.real, imaginary, signed and Ambient.norm | Uses the transported Frobenius and generator adjoints, the derived order equation and sevenths. |
| Polarization on points | ThetaWitness.Polarization.onto, ordinaryAdj, ordinaryGram, targetProjection, prymGram, full | Reflection trace, divisibility, Polar.columns, Diagram.polarization and adjunction in both directions. |
| Frobenius and chart descent | ThetaWitness.Ambient.jComm, tComm, chartF, Polarization.prymF, rational, chooseMap, additive, columns | Directional quaternion exchange, chart surjectivity, differences, full Frobenius action and geometric adjunction. |
| Point witness | ThetaWitness.pointWitness | Kernel matching, equivariance and the three columns, before geometric realization. |
| Return map and exact exponent | ThetaWitness.Ambient.returnChart, chartReturn, scalarRequired, kernelKilled, kernelExponent, Polarization.multiple | Diagram.thetaBack, backTheta, IntModule, Adjoints.comp, sum and scale, anti-diagonal intersection and the two torsion bases. |
| Local section descent | ThetaSections.FiniteCover.descend, cancel | Local expansions beginning with the unit, independence on fibers, openness and locality. |
| Ground field | ThetaSections.Frobenius.expand, Model.combination, fixed, descend | Lean.Grind.Field, independent base sections and surjectivity on geometric points. |
| Polarized descent | ThetaWitness.Models.descend, factorThroughCover, multiplierOnPoints, polarizedDescent | Regularity of geometric homomorphisms, the two section lemmas, existence of adjoints, Polarization.full and faithful realization of forms. |
| Product lift | ThetaCover.Diagram.backTheta, thetaBack, liftTriple, tripleOrdinary, triplePrym and ThetaIntersection.Separated.productLift | Diagram.polarization, the two trace identities, the dihedral relation, negU and thirds on the source factors. |
| Frobenius polynomials | ThetaIntersection.mapShift, Factors.ordinary, piSquare, killsPrym, onProduct, complement, prym | IntModule.zsmul_add, Factors.square, Arithmetic.splitF and exchangedF, the trace and elliptic equations. |
| Splitting on geometric points | ThetaIntersection.Separated.naturalOrd, naturalPrym, pairOnto, ordinaryImage, prymImage, restrictAdd, split | Diagram.includeInjective, Classical.choose_spec, rationality, source Frobenius surjectivity, productLift and thirds. |
| One finite quotient | ThetaFinite.linear, killsGraph, independent, onGraph, frobLinear, frobClass, commutes, escapes, noThird | ThetaTwist.blockF, ThetaWitness.frobW and distributivity in Fin 9. |
| Elliptic bases | ThetaIntersection.RotationData.square, anti, pairTwo, eigenLift, Pair.kerNine, piLine, tauLine | Cyclotomic relation, Frobenius, normalization, a nonfixed two-torsion point and thirds. |
| Centralizer and denominator | ThetaIntersection.noSquare, EllipticLaws.skewDivides, centralizer, coordinates | Lean.Grind.IsCharP.intCast_eq_zero_iff, Ring.intCast_mul, scalarZero, pairTwo, halves, Frobenius and elliptic trace. |
| Recovering both columns | ThetaIntersection.Pair.thirdCoefficients, Alignment.reduceEighteen, Polar.projections, SixOrder.coordinate, axis, matrix, Comparison.present | Pair.valueNine and kerNine, prymForm, Adjoints.comp and sum, Separated.restrictAdd and expand. |
| Surjectivity on geometric points | ThetaIntersection.Levels.common, lengthGrid, gridBound, onto, ThetaCover.Diagram.transitTwice, ThetaIntersection.CountInput.ofTarget, onto | Torsion and division on the target. Compare both groups at every level or use finite target levels with the target trace and the two factor identifications. |
| Quaternion coordinates | ThetaIntersection.Pair.valueNine, Alignment.entry, Geometry.left, right, transport | IntModule, the two axes of the integral action and the additive identification of elliptic factors. |
| Integral entries and their actions | ThetaIntersection.lattice, difference, liftValue, matrixLattice | Int residues in the two and nine charts. The opening of onLift in liftValue interprets both division flags and output coordinates. |
| Intersection on competitors | ThetaIntersection.everyAnti, opposite, preserves | graphCoordinates and target support give the plane condition. Uses the actual restriction columns. |
| Quaternion algebra on points | ThetaIntersection.RotationData.product, scalarZero, faithfulValue, faithful, compose, galois, action | The two generator identities, nonzero three-torsion, thirds and descent on Int.natAbs. |
| Frobenius and adjunction | ThetaIntersection.inclusion, twisted, rowExchange, prymMultiplier, weightedGram | Function.Injective and Diagram.projectScale. Uses the derived integral matrix action and the full multiplier identity. |
| Dropping the intersection | ThetaMinimum.omittedIntersection, rejected23 and ThetaWitness.negScalar | Integer equations, the quaternion product mmAt at 23, and kernel reduction over Fin 3. |
| Matrix problem | ThetaMinimum.expandGram, commonResidue, restrictionBound, witnessRestriction, matrixMinimum | Integer quaternion products, Fin residues and the general column bound. The exact minimum at the displayed characteristic is unconditional. |
| Full minimum | ThetaMinimum.fromPresentation, reverseMap, competing, minimum | Applies polarizedDescent and restrictionBound to the two geometric inputs detailed above. Uses surjectivity to reverse the full identity. |

The [expected axiom reports](lean-check.txt) list only standard foundations. The project gate audits all tracked Lean modules, including the declarations without printed reports. The independent program **lean4checker** was unavailable on the lab host.

## Finite checks

The [return test](return-levels.c) uses a synthetic integral model with an independent coordinate formula. Each direction checks 20,412 input slots modulo 27 and 183,708 modulo 81, counting repeated one-axis points. There are 114 exact order-nine kernel cases per direction at each level. At level 81, omitting a projection gives 1,368 failures of the bound of nine. Tripling the map gives 1,026 failures of that bound and none of the bound of 27. See [expected output](return-levels.txt).

The **section_descent** test works over $\mathbb F_5[r]/(r^2-2)$. The 625 functions $a+bt$ on the fiber $t^2=2$ give 625 different value pairs at $r,-r$. Exactly 25 are constant there and exactly 25 are Frobenius-equivariant. At the repeated root of $t^2=0$ there are only 25 value pairs. Point evaluations alone would lose the linear coefficient.

The **cover_diagram** test in [check.rs](check.rs) is an independent synthetic control on eight three-torsion coordinates. The deck action cycles three copies of the plane and fixes two additional scalars. The ordinary pullback repeats the plane coordinates and acts on the extra pair by $(j,l)\mapsto(3j,l)$. The Prym maps are the two translates of $(0,z,-z)$. The program enumerates all 6,561 inputs for each Frobenius sign, checks equivariance of both maps and the product matrix, and counts the kernels of the map, adjoint and composite. The counts are 27, 27 and 729 in both directions. The wrong deck sign fails on all 6,480 points outside the fixed subgroup for each direction. The test compares the projected kernel with the image of $F+e$, the ordinary kernel with the image of $F^2-1$ on that subspace, and the nine anti-diagonal images with the ordinary image. The integral chart and its return map compose to multiplication by 18 in both orders on all eight basis vectors. Reducing a return image modulo 18 gives a kernel element of exact order 18. This control does not instantiate the varieties in Lean. It reconstructs the whole kernel by translating one lift for each anti-diagonal input by all three ordinary kernel points. The test checks both composites with $Q$ on the integral basis and on each pair of coordinates modulo nine, reducing even the intermediate values. Replacing $Q$ with the adjoint alone fails on the integral basis. It also checks equivariance of $Q$ modulo three for both signs.

The **local_orders** test uses the projective line over the field of 121 elements. The two point actions are $x\mapsto x^{11}$ and $x\mapsto x^{-11}$, which have opposite effects on the order-three deck generator on the multiplicative group. For each action the test checks 121 rational functions at all 122 points, including zero and infinity. Synthetic division handles repeated zeros, poles and a common factor. Using the opposite action fails on 708 of the 14,762 pairs in each direction. For each primitive cube root $z$ the test also compares $f(X/z)$ at $zx$ to $f$ at $x$. Using $z^{-1}x$ instead fails on 478 pairs for each root. Substitution of $X^2$ preserves regularity of the tested monomials at zero and infinity while doubling their orders. These are local controls on a different curve.

The **abel_origins** test uses the degree-zero lattice of nine points. For each sign, each of 27 offsets and each of nine origins, all 81 ordered point differences transform correctly. Giving just one sheet a different origin breaks exactly the 36 pairs with one point on that sheet. A signed divisor also tests the projection to the three base points.

The **signed_sheets** test compares the sum of translates with a direct permutation of nine points for all 27 assignments of offsets and both signs. It checks all nine basis divisors, their degrees, and a degree-zero diagonal. Using the opposite sign gives the wrong permutation on every basis divisor.

The **cyclic_descent** test works in $\mathbb F_7[T]/(T^3-2)$ for both Galois generators. It compares the trace construction with exhaustive enumeration of $u=f\sigma(u)$ for all 342 nonzero $f$. Each generator gives 57 norm-one inputs with six nonzero solutions apiece. The other 285 inputs have none. In eight of the 57 cases the trace at 1 vanishes. For each of the 336 moved elements, the first cross-product test admits six nonzero candidates and the translated test leaves only the original element. For the six fixed nonzero elements, both tests together still admit six candidates. This explains the separate cancellation step in **conjugate**.

The **frobenius_images** test uses the finite quotient above. It checks both polynomial actions on all 6,561 inputs of each factor separately and on 6,561 paired inputs. The two polynomial images have sizes 27 and 81 with nine common classes. It also checks the finite counterexample for all four sign pairs.

The **pullback_characters** test uses the three geometric sheets with values in $\mathbb F_{11}[i]/(i^2+1)$. It checks all 14,640 nonzero polynomials of degree at most one over these constants. The 122 classes modulo scaling stay distinct after coefficient Frobenius, and the scalar is recovered in each case. For each deck action it checks all three characters and 120 nonzero initial values. Switching the product exponent fails in all 240 nontrivial cases. The **ordinary_projection** test enumerates all 81 vectors for each direction. The sign condition on $(F^2-1)x$ selects exactly the 27 elements of $(F-d)A[3]$. The opposite sign selects another set of 27 with nine in common.

The **ordinary_orbits** test computes $F$ using $\pi_E=1+\lambda$ over $\mathbb F_3[\lambda]/(\lambda^2)$. It constructs the blocks directly from $x\mp F^3x$ and their $S$-images, independently of **mix**. On each axis six points give 81 distinct images for each direction. The other three give one or nine images. Omitting the swap preserves only nine inputs for each valid chart. The test also checks the projection choice on all points moved by $F^2$.

The **local_seven** test computes the formal group in $z=-x/y$ and $w=-1/y$ through degree ten from $w=z^3+Azw^2+Bw^3$ for the synthetic choices $(A,B)=(1,1),(2,-1)$. It uses polynomial divided differences for chords and tangents, checking the cubic at each third intersection. All eight splits of seven give the same power series. The leading order is one at the candidate characteristic and seven in characteristic seven. The two substitution orders agree, and replacing one series by its square fails in both orders. This tests the local implication independently of the lattice models.

The **projected_duals** test independently enumerates the fibers over all $m^2$ labels on each axis at level $7m$ for $m=7,21,49,63$. It compares the two divisor sums with the dual of $\operatorname{diag}(f,1)$ for $f=1,7$. Both conjugate actions are checked against all four basis vectors of the product with alternating forms weighted by $1,p$. Using $V$ in place of $-V$ fails on six of seven kernel points for $f=7$. Doubling the second weight breaks the Frobenius adjunction on all $m^2-1$ nonzero inputs of each axis. The scalar $[f]$ misses $m^2-(m/f)^2$ labels at the same level, and lifting to $7m$ recovers every label.

The **seven_image** test uses bases $1,f\lambda$ for $f=1,7$ and both conjugate embeddings at levels $m=7,21,49,63$. The fourth power fixes 49 and 7 of the 49 seven-torsion points respectively. The image agrees with the direct coordinate map to the maximal lattice. The companion at level $m$ is checked by a lift at level $7m$. For $f=7$, restricting to the image of inputs already killed by $m$ loses $6m^2/49$ companion images. The wrong adjoint disagrees at $m^2-\gcd(m,D)$ inputs. These tests use lattice coordinates.

The **conjugate_axes** test starts from the quadratic basis $1,\lambda$ at levels 2, 3, 7, 9, 49 and 343. It uses $F(x,y)=(\pi_E y,x)$ and $V(x,y)=(py,\bar\pi_E x/p)$. Both projections and all $U=5+b\lambda$ with $-7\le b\le7$ are checked on the four basis vectors. A bounded search for Bézout coefficients fails exactly when $7\mid b$. For all other inputs the reconstructed generator agrees with direct multiplication even at the three powers of seven. The alternating product form is the sum of determinants weighted by $1,p$. With $H$ applied on the right, the test verifies the Frobenius and generator adjoints on every basis pair. Assuming the projection remains self-adjoint fails for both projections at every level.

The **ordinary_conductor** test checks all numerator pairs modulo each denominator from 1 through 49 and the two remaining discriminant primes 1,873 and 4,201. It uses $0\le a,b<d$, so the integral trace $(2a+3b)/d$ can only be $0,1,2,3,4$. Of the pairs passing that filter, only $(0,0)$ has integral norm. A separate enumeration of the subsets containing zero in the quotient modulo the Frobenius order finds exactly two additive subgroups.

The **elliptic_traces** test starts with every two by two matrix over the fields of orders 7 and 19, for both signs of Frobenius in the Eisenstein basis. It reconstructs the sixfold multiple from the traces of both commuting parts and their products with Frobenius. The centralizers have 49 and 361 elements respectively. These small fields test the matrix identities. The characteristic argument is in Lean.

The **level_translates** test exchanges the diagonal weights $1,k$ for $k=2,3$ at level $N=6k$. It checks the labels and all $k$ disjoint translates. A target generator is missed at that level and has no $k$-division there. All points have preimages after embedding into level $kN$.

The **sixfold_descent** test also enumerates all 6,561 residues of a numerator modulo nine. Exactly $(0,0,0,0),(0,3,0,3),(0,6,0,6)$ annihilate the module. The numerator $(0,1,0,1)$ kills the three-torsion but fails at nine. The test evaluates the eight integral numerators on all 2,916 vectors of the synthetic Eisenstein module modulo 54, with $\pi$ equal to $-25$ times conjugation. Its square is $-p$ modulo 54. Each table has 81 outputs with 36 agreeing preimages per input. The test checks additivity, agreement with **act** on three-torsion and Frobenius exchange on all 6,561 pairs in both directions. Adding the identity to a numerator breaks the zero fiber. Omitting the exchange fails in both directions.

The **adjoint_forms** test uses finite alternating forms modulo five and nine. The ordinary form is the coefficient of $S\theta$ in $\overline{x}y$ in the regular order. On the Prym square it uses the sum of two determinants and applies $B$ to the second argument for the pullback. Frobenius is $u$ times conjugation in the Eisenstein coordinates, with $u=3+\alpha$ modulo five and $u=-7$ modulo nine. Both norms equal $-p$ at their respective levels. It compares every vector with each basis vector, for both directions and ordinary signs. Both levels reject the ordinary transpose in place of conjugate transpose. These are checks in finite modules.

The **elliptic_frames** test uses synthetic torsion modules in the basis $1,\alpha$ modulo two and nine with $\pi$ acting by $-7$ times conjugation. It tests the rotation identities, both nonfixed choices of $R$ and all nine thirds of the minus generator. The projection gives three distinct lifts. For each of the nine choices, all 81 coordinate pairs are checked against direct evaluation on the four quaternion generators, all entries of the witness and adjoint, and their row differences. The integral cases also check the division convention on three-torsion. At both torsion levels the test compares all ordered products of the 16 listed entries with composition on every point and checks Frobenius conjugation. The level itself acts as zero in each finite module.

The **projected_basis** check uses the regular representation of the integral order, with $\lambda=S\theta$ and $J=2\theta-S$. For each generator it tries all 81 thirds. They yield nine distinct projected lifts, each nine times. Choosing one lift per generator, it checks bijectivity, the action of $S$ and both signs of the ordinary numerator at all 6,561 points in each direction.

For the witness the [Rust check](check.rs) tests primality and both possible orders, forms the adjoint from the forward matrix and uses the regular basis $1,S,\theta,S\theta$ on $A[9]$. It computes $W_e$ by Frobenius and enumerates all 6,561 elements before projecting. The twist check reduces each of 81 lifts per point to its least representative modulo $W_e$. For both signs it finds a three-cycle above each nonzero point of $H_{-e}$ and three fixed classes above zero. For a synthetic order-three rotation, let conjugation negate $S$ and $\theta$ in the regular basis. Put $\tau=S\circ\text{conjugation}$, so $\tau^2=-3$, and use $(\tau-1)/2$ as the rotation. The test checks the two norm identities, Frobenius conjugation and the fixed-class equivalence at all 6,561 inputs for both directions. It finds 243 lifts fixed modulo $W_e$ per sign, including the lifts over zero. For each direction the witness check finds 243 lifts, nine intersection classes and exactly one ordinary sign for each of 16 pairs of graph identifications. The ecdb query for the trace-zero prime field class and the required ordinary square field class returned no rows. The existence argument uses Waterhouse independently of catalogue coverage.

In the small-prime tests the [Rust program](check.rs) enumerates the lattice and evaluates quaternion matrices with denominators cleared by six. It verifies the reverse $B$-adjoint and both composites, and evaluates every anti-diagonal point by lifting to nine-torsion. For the ordinary part it multiplies directly in the regular representation and tests descent on 27 points for each sign. It tries every $M$ with $M^2\mid4q-3$ for the indicated fields. The coefficient bounds follow by bounding each square in the displayed norm and then solving for $a,b$.

For the 25 primes below 500 it found [216 ordered pairs per direction](expected.txt), at nine primes. For $q=p,p^3$ with $q\ge17$ there were 53 order cases. Of the 22 descending numerators per direction, none gave a matching nonzero line when a Prym pair existed. The initial ecdb query returned trace-zero classes at 11, 23, 47 and 59. The sample comes from integer enumeration independently of catalogue coverage.

Two **synthetic controls** set $(p,R)=(23,17),(59,41)$ with $M=1$. Both gave two ordinary numerators per direction acting nontrivially on the line. They deliberately omit the field equation $RM^2=4p^n-3$. They test the obstruction and supply no example in the family.

Run from the repository root on the lab host.

```sh
set -eu
d=docs/genus2-theta-multipliers
g=$(mktemp -d /dev/shm/polarized-gate.XXXXXXXX)
echo "$g"
exp build -- env LEAN_NUM_THREADS=1 bash tools/lean/proof-gate.sh --out "$g" "$d"
cd "$d"
sed -n "s/^info: [^ ]*\.lean:[0-9]*:[0-9]*: '\(Theta.*\)$/'\1/p" \
  "$g/docs_genus2-theta-multipliers/build.log" | LC_ALL=C sort | diff -u lean-check.txt -
work=$(mktemp -d /dev/shm/theta-endpoint.XXXXXXXX)
exp build -- gcc -std=c11 -O0 -Wall -Wextra -Werror return-levels.c -o "$work/return-levels"
exp compute -- "$work/return-levels" > "$work/return-levels.txt"
diff -u return-levels.txt "$work/return-levels.txt"
rustfmt +stable --edition 2021 --check check.rs
exp build -- env TMPDIR="$work" rustc +stable --edition 2021 -Dwarnings -C opt-level=2 -C overflow-checks=yes -C strip=symbols check.rs -o "$work/check"
exp compute -- "$work/check" > "$work/output"
diff -u expected.txt "$work/output"
exp build -- env TMPDIR="$work" rustc +stable --edition 2021 -Dwarnings -C opt-level=2 -C overflow-checks=yes -C strip=symbols --test check.rs -o "$work/tests"
exp compute -- "$work/tests"
```
