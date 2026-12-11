# Why the point labels describe actual quartics

See the [selection protocol](MODEL.md), [native certificate generator](curve.rs) and the first twelve lines of the [transcript](finite.txt). The following derivation gives an independent way to check those lines. All curves and point sets here are synthetic.

## Smoothness over the algebraic closure

Write $f=x^4+ax^2+bx+c$ and homogenize $y^3+y=f(x)$ to degree four. The only point at infinity is $O=[0:1:0]$. The derivative in the homogenizing variable is one there, and the line at infinity cuts $4O$. For a finite singular point, $f'=0$ and $3y^2+1=0$, so $f=2y/3$. Conversely, a common root of $f'$ and $27f^2+4$ yields just such a point by setting $y=3f/2$. Thus the Euclidean gcd test is necessary and sufficient in these characteristics, including for nonrational singularities. All selected gcds are one. The negative control $(p,a,b,c)=(7,0,0,2)$ has a common root at zero.

These smooth plane quartics have genus three by adjunction. A canonical section is a line section and the canonical class is $4O$. The pole orders at $O$ of $x,y$ are 3 and 4. For instance the line $X=0$ meets $O$ simply and $Y=0$ avoids it, while $Z=0$ meets it four times.

## Orders by two counts

| $p$ | $(a,b,c)$ | $N_1,N_2,N_3$ | $r$ | Skips in protocol order |
|---:|---|---|---:|---|
| 5 | 1,1,4 | 6,30,159 | 149 | 0,16,18,0 |
| 7 | 1,2,0 | 10,38,331 | 397 | 20,5,38,0 |
| 11 | 0,2,8 | 8,110,1331 | 881 | 0,0,29,1 |

Here $N_j$ counts points over the degree-$j$ extension. Skip columns count singular, too few points, composite order and insufficient rank in sequence. In particular the first prime-order, size-eligible candidate at 11 failed the rank test. This is a selected panel and cannot estimate the frequency of any curve type.

For degrees two and three take the first monic polynomial without a base-field root in order of its little-endian lower-coefficient code. These degrees make absence of a root sufficient for irreducibility. The transcript gives the coefficient lists with leading one suppressed. Count the histogram of $y^3+y$ over this quotient field, sum its values at $f(x)$ over all $x$, and add one. Over the ground field a separate double loop lists the affine coordinates.

Set $s_j=p^j+1-N_j$, $e_2=(s_1^2-s_2)/2$ and $e_3=(s_1^3-3s_1s_2+2s_3)/6$. Newton's identities and the reciprocal symmetry of the genus-three zeta numerator give

$$
r=1-s_1+e_2-e_3+pe_2-p^2s_1+p^3.
$$

Independently, count rational effective degree-three divisors by their closed-point types. Their number is

$$
\binom{N_1+2}{3}+N_1(N_2-N_1)/2+(N_3-N_1)/3.
$$

By Riemann–Roch each degree-three class has one effective representative except the $N_1$ classes $K-Q$ for rational $Q$, which have $p+1$. Subtracting $pN_1$ gives the same $r$. These two order formulas share their extension counts. Trial division through the square root certifies primality.

## Recovering the incidence coordinates from geometry

Let $D$ range over multisets of affine points of degree $1\le d\le 8$. The functions

$$
1,\ x,\ y,\ x^2,\ xy,\ y^2
$$

have distinct pole orders $0,3,4,6,7,8$ at $O$. Keeping just orders at most $d$ gives a basis of $L(dO)$. Indeed a function regular off $O$ is a polynomial in the smooth affine coordinate ring and reduces to degree at most two in $y$. The monomials $x^i y^j$ with $0\le j\le2$ have mutually distinct pole orders. Skip degrees missing from this list since a nonzero function with the specified zeros must have pole order exactly $d$.

For each candidate $D$ evaluate this basis at each point to its multiplicity. In a local parameter $t=x-x_0$ when $3y_0^2+1\ne0$, solve for the coefficients of $y(t)$ successively. At order $k$ the next coefficient is minus the current residual coefficient divided by the nonzero partial derivative. Use $t=y-y_0$ and solve for $x$ in the other case. The checker substitutes the resulting series back into the equation. Each point of multiplicity $j$ contributes the coefficient rows at orders zero through $j-1$. A nontrivial kernel over the base field means exactly that $D-dO$ is principal, since the zeros already exhaust the pole degree.

Each such $D$ then contributes its multiplicity vector to a **different** matrix over $\mathbf F_r$. Its nullspace contains the true vector of affine Abel–Jacobi classes under any identification of the prime-order group with the additive group of $\mathbf F_r$. The point embedding is injective since a degree-one pencil is impossible. In particular the first affine coordinate is nonzero. Nullity one therefore determines every class uniquely once the first coordinate is normalized to one. Changing this normalization permutes the generators and does not affect the reported means.

| $p$ | Principal rows | Rank / affine columns | Coordinates in point order, starting at $O$ |
|---:|---:|---:|---|
| 5 | 10 | 4 / 5 | 0, 1, 99, 146, 88, 64 |
| 7 | 76 | 8 / 9 | 0, 1, 293, 62, 10, 377, 76, 361, 18, 244 |
| 11 | 12 | 6 / 7 | 0, 1, 589, 112, 550, 397, 752, 613 |

## Independent degree-three check

The second route uses no local expansions or row reduction. Restrict the equation to every line $y=ux+v$, every vertical line and the line at infinity. Count repeated roots by synthetic division, adding $O$ once on each vertical and four times at infinity. Each ordered triple is classified by its sorted multiset. A rational triple contained in a line section leaves a rational fourth point $Q$, so enumerating the fully split sections suffices. All such triples must sum to $-[Q-O]$ and two have the same class precisely when they omit the same point. Every other multiset must have a unique class outside these negatives by the degree-three Riemann–Roch argument. The checker tests this partition and the predicted signs, then repeats the check with the first affine label corrupted to zero and requires rejection.

| $p$ | All ordered | Special | Ordinary | Zero rejected | Accepted special | Positive-mass classes |
|---:|---:|---:|---:|---:|---:|---:|
| 5 | 216 | 33 | 183 | 7 | 26 | 52 |
| 7 | 1,000 | 125 | 875 | 7 | 118 | 198 |
| 11 | 512 | 41 | 471 | 7 | 34 | 116 |

The special columns count ordered triples with repetitions. All zero sums were special. The seven zero draws per curve are removed once when defining the input law. Every other triple, including every remaining special one, contributes its full multiplicity. The resulting distribution is fixed across a walk history.
