# Counting the full two-prime family

[Protocol](MODEL.md) · [Variance proof and source audit](AUDIT.md) · [Finite checks](CHECKS.md) · [Exact transcript](finite.txt)

The same-bin subset in [#7847](https://github.com/isogeny-labs/crypto/pull/7847) accounts for asymptotically **one half** of the two-prime family of [#7843](https://github.com/isogeny-labs/crypto/pull/7843). The other half comes from pairs crossing bin boundaries. Both have the same local correction for the field. The statement is about distinct field and Frobenius-polynomial pairs. The proof is submitted for review. [pcc:unverified]

## Theorem

Write $P=R^{1/3}$, $D=\log R$, $\alpha=(5/4)^{1/3}$ and $\beta=(7/4)^{1/3}$. Sum over primes $\alpha P\le p\le\beta P$. Let $T_p$ count all polynomials specified below, $S_p$ the retained same-bin subset, and set
$$
 L_p=\frac{p+1}{\varphi(p+1)},\qquad
 M_p=\frac{p^3 L_p}{1152\log^2 p},\qquad
 \mathfrak S=\sum_{d\ge1}\frac{\mu^2(d)}{\varphi(d)^2}
            =\prod_{\ell\ {\rm prime}}\left(1+\frac1{(\ell-1)^2}\right).
$$
For every fixed $A>0$,
$$
 \sum_p\big(|T_p-M_p|+|S_p-M_p/2|\big)\ll_A P^4D^{-A}. \tag{1}
$$
Consequently for any fixed $B,E>0$, except for $O_{B,E}(P D^{-E})$ fields, both relative errors are at most $D^{-B}$. Indeed a violation costs $\gg P^3 D^{-2-B}$ in (1), so take $A>B+E+2$. The prime number theorem gives $\asymp P/D$ fields in all.

The full count satisfies
$$
 \sum_p T_p =
 \frac{\mathfrak S}{1152}\int_{\alpha P}^{\beta P}\frac{u^3}{\log^3 u}\,du
 + O_A(P^4D^{-A})
 = \frac{3\mathfrak S}{128}\left(\int_\alpha^\beta t^3\,dt\right)
   \frac{R^{4/3}}{\log^3 R}+O\left(\frac{R^{4/3}}{\log^4 R}\right).
 \tag{2}
$$
The second equality uses $A\ge4$. The same-bin total has half the main term. These are unconditional estimates using the cited theorems, with no independence hypothesis on primality or the descent sign. The error constants need not be effective.

## Exact family and integer strip

Use the [L8 convention](https://github.com/isogeny-labs/crypto/blob/aa2026b73867915348cfce37a2408ecad1f1c78c/research/quartic_weil_family_20261211/README.md)
$$
 F(T)=T^6+aT^5+bT^4+cT^3+pbT^2+p^2aT+p^3,
 \quad B_0=p^3+1,\quad U=p^2+1,\quad h_0=p(p+1)/2 .
$$
Require $r=F(1)$ prime in the **closed** window $p^3+[1/32,3/32]p^{5/2}$ and $t=F(-1)$ prime. Round $(r-B_0-h_0)/U$ to the nearest even integer $a$ with ties down. Require
$$
 0<a\le\sqrt p/8,\qquad b\in 2\mathbf Z,\quad -5p/8\le b\le13p/8,
 \qquad |c|\le C=\lfloor p^{3/2}/8\rfloor,\quad p\nmid c .
$$
Write $r=B_0+aU+x$, $t=B_0-aU+y$, $Q=4(p+1)$ and $H=2C+1$. The allowed integer interval $X_a$ for $x$ is the translated closed window intersected with $(h_0-U,h_0+U]$. At a shared tie only the smaller even coefficient owns the endpoint. For large $p$ the unrounded value ranges from $\sqrt p/32+O(1)$ to $3\sqrt p/32+O(1)$, so every rounded coefficient is admissible. The total length in integer positions is $p^{5/2}/16+O(1)$ over $O(\sqrt p)$ intervals. The finite checker retains the cutoff explicitly.

Before ordinarity the exact conditions on primes in this parametrization are
$$
 x\in X_a,\qquad |x-y|\le 2C,\qquad x+y\equiv0\pmod Q .
$$
Indeed $b=(x+y)/(2(p+1))$ is even and $c=(x-y)/2$ is odd since $x,y$ are odd and their sum is divisible by four. Since $|x/(p+1)-p/2|\le U/(p+1)<p$ and $|b-x/(p+1)|\le C/(p+1)<\sqrt p/8$, the full $b$ restriction follows. The converse is substitution. Both primes lie in $[1.1R,1.9R]$ for large $R$ because they differ from $p^3$ by $O(p^{5/2})$. In particular no extra restriction on $y$ to stay in $X_a$ is justified.

The congruence pairs residues $u$ of $r$ with $2B_0-u$ of $t$. This permutes the reduced classes since every prime divisor of $Q$ divides $2B_0$. The primes here exceed $Q$. For fixed $r$ there is at most one rejected $y$ with $p\mid c$ since $y\equiv x\bmod p$, $(p,Q)=1$ and $4C<pQ$. This costs $O(P^{5/2})$ per field. The rounding rule and reconstruction give each polynomial exactly once, even when different intervals for the second order overlap.

## Enclosing the strip

Partition each $X_a$ from the left into complete bins of length $H$ and a tail of length less than $H$. In $S_p$, both $x$ and $y$ lie in the same complete bin. In $T_p$, keep all pairs. The total tail width in $x$ is $O(P^2)$ per field. For each $x$ at most $1+4C/Q=O(\sqrt P)$ partners meet the congruence, so all tails together contribute $O(P^{5/2})$ per field.

Take $m=\lceil D^k\rceil$ for a fixed $k>0$. Divide each complete bin at offsets $\lfloor jH/m\rfloor$, $0\le j\le m$. On a piece $[l,v]$ of integer width $w=v-l+1$, the intersection and union of the allowed $y$ intervals are respectively
$$
 Y^-=[v-2C,l+2C],\qquad Y^+=[l-2C,v+2C].
$$
Taking all $x$ in the piece and all $y$ in either interval gives inner and outer rectangles. They respectively lose and gain $w(w-1)$ integer positions from the strip area $w(4C+1)$. Keep $y$ even when it crosses a rounding or window endpoint. The rectangles are disjoint in the first order within each enclosure. Summing the areas at one field gives
$$
 A_p^\pm=(p^{5/2}/16+O(P^2))(4C+1)+O(P^4/m)
          =p^4/32+O(P^{7/2}+P^4/m).
$$
Here $\sum w(w-1)\le (H/m)\sum w$. Taking $m=1$ in the **inner** construction gives the same-bin squares exactly, of total area $(p^{5/2}/16+O(P^2))H=p^4/64+O(P^{7/2})$. This explains the factor two before any estimate for primes.

## Counting primes in the rectangles

Fix a subdivision index $j$ and an enclosure. Use the [audited estimate](AUDIT.md) twice, for the first and second order intervals translated from the pieces and the $Y$ intervals. Both have length $O(P^{3/2})$. For fixed $p$ the first-order parent bins are disjoint. For the second order, translating the full half-open rounding range by $B_0-aU$ gives disjoint ranges as $a$ varies by twos. Thus the translated parent bins on that side are also disjoint. Each assigned left endpoint is within $O(H)$ of its parent bin and there is one per parent at fixed $j$. This proves the required packing on both sides, including the outer intervals. The constants are uniform in $j$ and $m$. Apply the estimate separately for each $j$ and sum, paying a factor $m$.

For each rectangle and reduced $u$, let $f,g$ be the two sums of log primes in the matched residues, $\lambda=w/\varphi(Q)$ and $\nu=|Y^\pm|/\varphi(Q)$. The total squared error $V$ of both lists satisfies $V\ll_N mP^4D^{-N}$ for every fixed $N$. For the two mean lists the sum of squares $W$ is $O(mP^4 D)$ since there are $O(mP^2)$ rectangles, each costing $O(P^3/\varphi(Q))$, and $Q/\varphi(Q)\ll D$ by Mertens. Consequently
$$
 \sum |fg-\lambda\nu|\le\sqrt{WV}+V/2.
$$
The sum is over fields, rectangles and residues. This follows by expanding and applying Cauchy to the two linear terms together. It bounds the **sum of absolute field errors** even if errors have the same sign. For fixed $k$ we can make the right side $O_A(P^4D^{-A})$ by taking $N>2(A+k)+4$. The same proof applies separately with $m=1$.

The products count every congruent prime pair in a rectangle with weight $\log r\log t$ exactly, since the rectangle is Cartesian. The summed mean at $p$ is $A_p^\pm/\varphi(Q)$. Both logs are $3\log p+O(P^{-1/2})$. Replacing weights by $(3\log p)^2$ and dividing costs $O(P^{5/2})$ per field or less, using the elementary $O(P^3)$ bound on congruent pairs even in the outer rectangles. Thus each unweighted enclosure has mean $A_p^\pm/(9\log^2 p\,\varphi(Q))$ to the stated aggregate accuracy.

Now $\varphi(Q)=4\varphi(p+1)$ for odd $p$. Therefore the full area term gives
$$
 \frac{p^4}{32\cdot 9\log^2 p\cdot4\varphi(p+1)}
 =M_p\,\frac{p}{p+1}.
$$
Replacing $p/(p+1)$ by one has a power-saving cost. The summed area errors after normalization cost $O(P^{7/2}+P^4/m)$ using $Q/\varphi(Q)\ll D$. Choose $k>A+2$ before choosing $N$. The smaller and larger counts now enclose the complete-bin strip before ordinarity with the same main term to the required accuracy. Adding tails and removing nonordinary pairs costs $O(P^{7/2})$ in total. The same-bin squares give half the main term, proving (1). Pairs with $x$ complete but $y$ outside all complete bins for that $a$ have $x$ within $2C$ of an end of the complete run. The same tail estimate applies. This leaves half the main term for crossings between different complete bins.

## Averaging over the field primes

The exact identity
$$
 L_p=\sum_{d\mid p+1}\frac{\mu^2(d)}{\varphi(d)}
$$
follows by multiplying the factors $1+1/(\ell-1)$ for primes dividing $p+1$. For a target error $O_A(P^4 D^{-A})$ write $Z=D^{A+6}$. Since $1/\varphi(d)\ll\log(2d)/d$ by Mertens, the unweighted sum of the omitted local terms over all field primes is bounded even on replacing primes by integers:
$$
 \sum_{Z<d\le\beta P+1}\frac{1}{\varphi(d)}\,O(P/d+1)
 \ll P\log(2Z)/Z+D^2 .
$$
Multiplication by $O(P^3/D^2)$ disposes of this tail. Also $\sum_{d>Z}1/\varphi(d)^2\ll\log^2(2Z)/Z$, which proves convergence and controls extending the main constant.

For $d\le Z$ use the classical **Siegel–Walfisz theorem** in its prime-counting form. For any fixed $J,L>0$, uniformly for $d\le(\log u)^J$ and $(v,d)=1$,
$$
 \pi(u;d,v)=\operatorname{Li}(u)/\varphi(d)+O_{J,L}(u(\log u)^{-L}).
$$
Use $J=A+8$, $L=A+8$, $v=-1$ and $u\asymp P$, treating $d=1$ by the prime number theorem with the same error. Partial summation against $u^3/\log^2u$ costs $O(P^3/D^2)$ times the uniform counting error since the weight is increasing here. A possible lower endpoint prime costs at most one term per residue. The outer weights sum to $O(\log^2(2Z))$. Thus
$$
 \sum_p M_p=
 \frac1{1152}\sum_{d\le Z}\frac{\mu^2(d)}{\varphi(d)^2}
 \int_{\alpha P}^{\beta P}\frac{u^3}{\log^3u}\,du
 +O_A(P^4 D^{-A}).
$$
The second totient in the constant comes from averaging over **prime fields** in the class $-1\bmod d$. The factor at two is two. Extending the sum and using (1) proves the integral formula. Finally $u=Pt$ gives $(\log u)^{-3}=27D^{-3}(1+O(D^{-1}))$ on this fixed interval. The coefficient $27/1152=3/128$ proves (2).

## What reaches plane quartics

The [L8 geometry](https://github.com/isogeny-labs/crypto/blob/aa2026b73867915348cfce37a2408ecad1f1c78c/research/quartic_weil_family_20261211/DESCENT.md) applies unchanged. The coefficient box makes the cubic $z^3+az^2+(b-3p)z+c-2pa$ alternate in sign at $-2\sqrt p,-\sqrt p,\sqrt p,2\sqrt p$, giving the Weil roots. Reduction modulo two is the irreducible separable $\Phi_9$, $p\nmid c$ gives ordinary slopes, and Honda–Tate gives a simple ordinary threefold. Nonzero trace and inertness of two are exactly the additional inputs to L8's proof of absolute simplicity. Howe's odd-dimensional ordinary theorem gives a principally polarized representative. Geometric indecomposability, the dimension-three Jacobian theorem and arithmetic Torelli give a genus-three curve over the original field up to the sign on its Jacobian. Order nine on two-torsion excludes an action through permutation of eight hyperelliptic branch points. The canonical model is a smooth plane quartic.

Both signs give prime orders in $[R,2R)$ for large $R$. The sets $\{F(T),F(-T)\}$ are disjoint across retained polynomials at a field because the chosen coefficient $a$ is positive and every polynomial is counted once. Hence at least $\sum_p T_p$ distinct field and Jacobian-polynomial pairs exist. Formula (2) counts the constructed polynomial family exactly in the asymptotic sense. It supplies only a lower bound for the entire realized population. It gives neither one explicit curve per polynomial nor a distribution on equations.

For either fixed order $s$ the Weil interval restricts $p=s^{1/3}+O(\sqrt P)$. The identity $s=B_0\pm aU+(p+1)b\pm c$ with $b=O(P),c=O(P^{3/2})$ leaves $O(1)$ possible $a$ per field, then $O(\sqrt P)$ possible $b$, then one $c$. Thus either multiplicity is $O(P)$. The common exceptional set of [#7841](https://github.com/isogeny-labs/crypto/blob/081330d80600fe92021db9722835f6e230e4fcda/research/quartic_prime_blocks_20261211/README.md) costs $O(PR^{11/12})=O(R^{5/4})$ pairs even when both signs are tested. Removing them preserves (2), including its arbitrary fixed log-power accuracy in the integral version. The exceptional fraction under uniform sampling of these pairs is $O(R^{-1/12}D^3)$.

Any use of the earlier first-link result retains [all its model hypotheses](https://github.com/isogeny-labs/crypto/blob/db87ce7f48e95cb4d5586da5991858e5ac89cf70/research/quartic_two_prime_20261211/README.md#5-scope-of-the-lower-bound), including the rational origin, fixed base and signed lists, public menu, generator law, retained history, stride and prefix choices before fresh starts, conditional atom bound, necessity of a first link and cold charges. This count has no algorithmic recovery implication by itself.
