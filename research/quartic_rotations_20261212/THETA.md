# A mixed derivative forced to vanish

Work over an algebraically closed field of characteristic $p\ge5$. Write $\mathcal A_3$ for the stack of principally polarized abelian threefolds and $Z$ for the reduced closure therein of the smooth hyperelliptic Jacobian locus. For an elliptic curve $E$ take $A_0=E^3$ with product polarization. With one common differential on all three factors identify the polarized tangent space with symmetric matrices. We prove that every formal arc through $A_0$ in $Z$ has derivative $D$ satisfying
$$
 D_{12}D_{13}D_{23}=0 .
$$
This is a statement about derivatives of arcs. A first-order point of the reduced union of several components need not factor through one component. [pcc:unverified]

## Symmetric theta divisors

For a principally polarized abelian variety the symmetric rigidified line bundles inducing the polarization form a torsor under the dual two-torsion. Indeed choices differ by a degree-zero bundle invariant under inversion, and symmetrizing any choice amounts to taking a square root in the dual. This is a finite étale cover in our characteristics. Rigidification removes scalar automorphisms. The universal line bundle $L$ on the abelian scheme over the cover has a unique normalized symmetry acting trivially on its fiber at the identity. Its space of sections is a line in families, by the index theorem for ample line bundles on abelian varieties and base change. Inversion on this line gives a locally constant sign. Keep the plus choices, called even. At a product, every choice is an exterior product: the difference from one such product lies in the dual two-torsion, itself a product.

On an elliptic factor one symmetric degree-one divisor is the identity and three are the other two-torsion points. The normalized signs are respectively minus and plus, by the order of the section at the identity. At $E^3$ there are $3^3+3\cdot3=36$ even choices. This is the degree of the even cover everywhere by geometric connectedness of $\mathcal A_3$. Of these, exactly nine vanish at the identity, each with two odd factors and one even factor. There are three for each unordered pair. Vanishing of an even choice is a closed condition downstairs by finiteness.

**Why the zero set is $Z$.** Use the classical genus-three Jacobian theorem (Oort–Ueno), Riemann's theta divisor and the Riemann singularity theorem for Jacobians. On a smooth Jacobian symmetric theta divisors correspond to theta characteristics $\kappa$ by translating $W_2$ to the identity using $\kappa$. Indeed inversion corresponds to taking the residual degree-two bundle and the theta stabilizer is trivial for a principal polarization. The multiplicity at zero is $h^0(\kappa)$, including zero off the divisor. The normalized sign of a nonzero section equals $(-1)^{\mathrm{mult}_0}$ by inversion on the lowest nonzero term. Thus a vanishing even choice is exactly an effective theta characteristic with two sections, by Clifford's bound. This is equivalent to hyperellipticity in genus three, since the hyperelliptic pencil squares to the canonical bundle and any degree-two pencil realizes the double cover.

Each indecomposable principally polarized threefold over this field is a smooth Jacobian. Decomposable ones are products of an elliptic curve and a genus-two Jacobian or three elliptic curves, using the genus-two theorem. They lie in $Z$. Glue the factors as a tree at ramification points using two distinct such points on a middle elliptic component. For elliptic curves use the involution $[-1]$. The resulting stable compact-type curve admits an equivariant smoothing: its unobstructed deformations map smoothly to the node smoothing parameters, the involution acts by $(-1,-1)$ on the two tangent lines at each node, and averaging lifts over successive square-zero extensions since two is invertible. Thus all node parameters can be smoothed. The involution has no invariants on $H^1(\mathcal O)$ on the tree and hence on the smooth generic curve, so its tame quotient has genus zero. Use effectivity of stable curve deformations and the compact-type Jacobian to specialize to the product. This proves the assertion about $Z$ since the even zero set is closed and contains all smooth hyperelliptic Jacobians. It also shows that products of three varying elliptic curves give arcs in $Z$.

## The first derivative on an elliptic axis

Take an arc in $Z$ through $A_0$ over $k[[t]]$, with $k$ algebraically closed. Split the finite étale cover over this strictly henselian ring. At least one even evaluation vanishes identically since their product vanishes and the ring is a domain. Fix such a choice. Its special section is a product with odd factors $i,j$ and an even remaining factor. Write $C=E_i$ for the axis with the other coordinates at zero. The special section vanishes identically on $C$. Identify $L|_C$ with $\mathcal O_C(0)$ up to a constant line, and let $s_i$ be its section vanishing simply at zero.

Reduce the abelian scheme, line bundle and a generating theta section to the dual numbers with parameter $t$. Lift the inclusion of $C$ locally on affine opens $C_a$ to maps from the trivial first-order thickenings. These maps exist by smoothness. On overlaps their differences divided by $t$ are sections $v_{ab}$ of $T_{A_0}|_C$. Their cohomology class is the restriction of the deformation class in $H^1(A_0,T_{A_0})$, up to a uniform sign. This follows by taking local splittings of the smooth deformation and restricting the transition derivations to the axis.

Each pulled-back section is $t u_a$ with $u_a$ a well-defined section of $L|_{C_a}$, since the reduction is zero everywhere on that axis. Subtracting on an overlap differentiates only the central section. Derivatives of changes of frame multiply its zero restriction. With invariant vector fields on the three factors this gives
$$
 u_a-u_b=c\,s_i\,v_{ab,j},\qquad c\in k^\times .
$$
Indeed the derivative along $j$ uses the simple zero of its odd section and the nonzero value on the even factor. Derivatives along the other two directions vanish on $C$.

At the origin the central section vanishes to order two. Thus the value of $u_a$ there is independent of the lift of that point, even if the local lift did not take it to the identity. The identity evaluation of the chosen section is zero, so $u_a$ vanishes there. Consequently $u_a/s_i$ is regular everywhere on its open. Dividing the displayed identity proves that the $j$-component of the restricted deformation class is zero.

Finally $H^1(A_0,T_{A_0})=H^1(A_0,\mathcal O)\otimes\operatorname{Lie}(A_0)$, and restriction to $C$ selects the $i$th cohomology coordinate. Under the principal polarization the Kodaira–Spencer identification gives the symmetric subspace. Hence the vanishing just proved is exactly $D_{ij}=0$. In fact the connecting map for
$$
 0\longrightarrow\mathcal O_C\xrightarrow{s_i}\mathcal O_C(0)
 \longrightarrow\mathcal O_C(0)|_0\longrightarrow0
$$
is an isomorphism from the fiber to $H^1(C,\mathcal O_C)$ by genus one. The same overlap calculation identifies the first evaluation with that mixed coordinate up to a nonzero scalar. This proof requires no analytic heat equation, generic ordinarity, or bound on the order of a jet spread from characteristic zero. ∎
