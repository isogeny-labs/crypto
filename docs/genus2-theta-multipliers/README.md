# Can the diagonal polarization multiplier equal p + 1?

16 December 2026 · [Underlying surface](../genus2-theta-fixed/README.md) · [Theta cosets](../genus2-theta-cosets/README.md) · [Prym proof](Endpoint.lean) · [Ordinary proof](Order.lean) · [Axiom output](lean-check.txt) · [Native check](check.rs)

**The integral column and quotient conditions below force both**
```math
z^2=2p+3,\qquad 4dg^2\le3(p+1).
```
Here $q=p^n\ge17$, $p\equiv11\bmod12$ is prime, $n$ is odd, $4q-3=dm^2$ with $d$ squarefree, and $g\mid m$ is the conductor of the actual elliptic endomorphism order. In particular the second condition excludes $g=m$ in every degree. The possibility of simultaneous realization for some smaller conductor remains open. [pcc:unverified]

The question concerns a map $f$ between the full genus-four Jacobians of the two diagonal triple covers of the smooth genus-two theta, with $f^\vee\lambda_{\rm target}f=(p+1)\lambda_{\rm source}$. The principal polarizations make the adjoint integral, with the same multiplier in reverse. We orient the calculation from split to exchanged Prym coordinates. This study concerns the arithmetic conditions for that question. It makes no discrete-logarithm claim.

## Geometric inputs to the arithmetic

These are the hypotheses needed to apply the two Lean modules. The actual curve-to-lattice identifications still need formalization.

* Write $A=\operatorname{Res}_{\mathbb F_{q^2}/\mathbb F_q}E$ for the surface with elliptic trace $3-2q$, $F$ for its Frobenius, $S=F+q/F$, $S^2=3$. Write $Q_e:A\to A/H_e$ for quotient by $H_e=\ker(F-e)$ on $A[3]$ with $e=\pm1$. The common subgroup with the Prym is $Q_e((F+e)A[3])$. Its line $Q_e(H_{-e})$ corresponds to the anti-diagonal copy of the plus eigenline on $D[3]$ for $D:Y^2=X^3+1$. Compatibility requires the same action on this line in the two factors, up to the chosen graph identifications.
* Use the Prym polarization $B$ with diagonal entries 2 and other entries $-1$. For $p$-Frobenius $\pi$ on $D$, take $\tau=\alpha-\alpha^2$ where $\alpha$ scales $X$ by a primitive cube root. Use $\pi^2=-p$, $\tau^2=-3$, $\pi\tau=-\tau\pi$. The Galois involution $\sigma$ fixes $\pi$ and negates $\tau$. The two entries of a forward column are $u,u^\sigma$. Write $X=u+u^\sigma=x+y\pi$ and $Y=-\tau(u-u^\sigma)=z+w\pi$. The fixed order used here is $\mathbb Z[\pi]$. On two-torsion $\tau$ acts as 1. On three-torsion it kills the plus line and maps the minus line onto it. The column lattice below expresses divisibility in $6u=3X+\tau Y$. The [quotient property for torsion](https://www.jmilne.org/math/xnotes/AVs.pdf#page=21) explains division by two and three.
* For an ordinary restriction $a_0:A/H_e\to A/H_{-e}$ take $T=r_{-e}a_0 Q_e$ with $r_{-e}Q_{-e}=S$. Then $Q_{-e}T=a_0 Q_e S$. Use the ordinary order and relative norm specified below, with $\bar T T=3(p+1)$ because $T/S$ represents the restriction and the two pulled-back ordinary polarizations coincide. This convention includes maps whose representatives have a denominator.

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
The converse checks the full Hermitian equation including its imaginary part. Cyclic permutation preserves the pair conditions. At a prime in this class each square root determines one $w$, giving 24 ordered pairs if the square exists.

For the plus line, lift to the two Frobenius eigenlines on $D[9]$, using a generator $t_-$ and $t_+=\tau t_-$. Since $\tau t_+=-3t_-$, the minus coordinate of $u t_+$ modulo three is $-(z+w)/2=z+w$. Thus the action of the difference of consecutive entries is measured by **onPlus** in the Lean file. All three differences are nonzero.

## Ordinary calculation

Put $R=dg^2$, $M=m/g$ and $\theta=(S+(2F-S)/M)/2$. Use the order $\mathbb Z[S]+\mathbb Z[S]\theta$ with $\theta^2=S\theta-(R+3)/4$ and conjugation $\bar\theta=S-\theta$. Write $T=a+bS+(C+D S)\theta$. Here $R\equiv1\bmod8$ because $4q-3=RM^2$ and $M$ is odd. On the two generalized Frobenius spaces modulo three, $\theta$ acts as $\pm\rho+S/2$ with $\rho=e/M\bmod3$.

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

## Proof map and scope

Lean 4.35.0 with Std only. The companion library was inspected at 6cedf744660abed73c0e4e942210e0d50b5a0352. No external Lean packages are imported. The assembly probe used **Int.sq_nonneg** and **Int.mul_le_mul_of_nonneg_left** on the two real squares and $5\le y^2+w^2$ to force $p\le4$. The checked files contain the resulting instance at $p\ge11$. No new general library laws or limit overrides are needed.

| Arithmetic statement | Lean declarations | Inheritance and scope |
| --- | --- | --- |
| Column window and real obstruction | ThetaEndpoint.small, window, detImpossible, realImpossible, realBox, twoHeavy | Int order, squared norms and descent by division by three. |
| Triple classification | ThetaEndpoint.append, rotate, extreme, head, normalize, classify | Int ring and remainder, Pair implies Triple. Only the necessary equations enter Triple. |
| Sufficiency for the column equations | ThetaEndpoint.converse, turn | Int multiplication and addition. The count of 24 is a written consequence and tested independently. |
| Nonzero residue and square condition | ThetaEndpoint.action, endpoint | Int remainder. Interpreting onPlus on geometric torsion uses the eigenbasis above. |
| Ordinary parity and bound | ThetaOrder.parity, completeSquare, imaginary, conductorBound, minimalOrder | Fin 4, Int.add_emod, Int.mul_emod and ordered multiplication. Conditional on Numerator. |
| Split prime 13 | ThetaOrder.splitThirteen, exclude2963 | Fin 13, Int.pow_add and Euclidean remainder. In addition to Numerator this requires the odd-power field equation. |
| Full Jacobian application | Geometric inputs above | Open Lean dependencies include the polarizations and gluing, lattice identifications, ordinary order and the link from the graph to the two line conditions. |

Both targets passed the repository proof gate with respectively 40 and 13 audited declarations, zero trusted native entries. The [printed dependencies](lean-check.txt) use only standard foundations. The independent checker **lean4checker** was unavailable on the lab host.

## Finite checks

The [Rust program](check.rs) enumerates the lattice and evaluates quaternion matrices with denominators cleared by six. It verifies the reverse $B$-adjoint and both composites, and evaluates every anti-diagonal point by lifting to nine-torsion. For the ordinary part it multiplies directly in the regular representation and tests descent on 27 points for each sign. It tries every $M$ with $M^2\mid4q-3$ for the indicated fields. The coefficient bounds follow by bounding each square in the displayed norm and then solving for $a,b$.

For the 25 primes below 500 it found [216 ordered pairs per direction](expected.txt), at nine primes. For $q=p,p^3$ with $q\ge17$ there were 53 order cases. Of the 22 descending numerators per direction, none gave a matching nonzero line when a Prym pair existed. The initial ecdb query returned trace-zero classes at 11, 23, 47 and 59. The sample comes from integer enumeration independently of catalogue coverage.

Two **synthetic controls** set $(p,R)=(23,17),(59,41)$ with $M=1$. Both gave two ordinary numerators per direction acting nontrivially on the line. They deliberately omit the field equation $RM^2=4p^n-3$. They test the obstruction and supply no example in the family.

Run from the repository root on the lab host.

```sh
set -eu
d=docs/genus2-theta-multipliers
g=$(mktemp -d /dev/shm/endpoint-gate.XXXXXXXX)
exp build -- bash tools/lean/proof-gate.sh --out "$g" "$d/Endpoint.lean" "$d/Order.lean"
cd "$d"
{ sed '$d' "$g/docs_genus2-theta-multipliers_Endpoint_lean/build.log"
  echo
  sed '$d' "$g/docs_genus2-theta-multipliers_Order_lean/build.log"
} | diff -u lean-check.txt -
work=$(mktemp -d /dev/shm/theta-endpoint.XXXXXXXX)
rustfmt +stable --edition 2021 --check check.rs
exp build -- env TMPDIR="$work" rustc +stable --edition 2021 -Dwarnings -C opt-level=2 -C overflow-checks=yes -C strip=symbols check.rs -o "$work/check"
exp compute -- "$work/check" > "$work/output"
diff -u expected.txt "$work/output"
exp build -- env TMPDIR="$work" rustc +stable --edition 2021 -Dwarnings -C opt-level=2 -C overflow-checks=yes -C strip=symbols --test check.rs -o "$work/tests"
exp compute -- "$work/tests"
```
