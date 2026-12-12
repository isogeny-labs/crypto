# A metric with a logarithmic correction

On $\mathrm{Sp}_4(\mathbf R)/U(2)$ take $X\ge Y\ge0$ equal to twice the logarithms of the two largest singular values of a relative matrix. Put $H=(X,Y)$ and $r=|H|$. Use
$$
 C=1+\sqrt{(13+5\sqrt{17})/8},\quad z^4+4z=4,\quad z>0,\quad v=Cz,\quad
 w=\frac{2-z}{1+z^2},\quad \rho=\frac{4-2z-z^2}{2+2z^3}.
$$
The characteristic direction comes from [#7995](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/FEASIBLE.md). We propose the following correction. [pcc:unverified]

## Heat profile at positive initial time

For $0<a<1$, $D>0$, $\sigma>0$ set $L=1+X$ and
$$
 Q(X,t)=\int_{\mathbf R}\frac{e^{-(t-y)^2/(4DL)}}{\sqrt{4\pi DL}} |y|^{-a}\,dy,\qquad
 P=Q^\sigma,\qquad B=\sqrt L+|t|.
$$
Starting the heat evolution one unit early gives a smooth initial profile comparable to $(1+t^2)^{-a/2}$ and exact scaling. The kernel equation gives $Q_X=D Q_{tt}$ at fixed $t$. Uniformly,
$$
 Q\asymp B^{-a},\qquad |\partial_t^j Q|\ll B^{-a-j}\quad(1\le j\le4).
$$
Indeed $Q=L^{-a/2}q(t/\sqrt L)$. On a compact interval the fixed profile $q$ is positive with bounded derivatives by local integrability and Gaussian decay. At a point $s$ with $|s|>2$, split the power by a smooth cutoff equal to one for $|y-s|\le |s|/4$ and zero beyond $|s|/2$. Freeze this cutoff at the evaluation point. On its support integrate the differentiated kernel by parts onto the cut-off power, costing $O(|s|^{-a-j})$ for derivative $j$. For the complement extract an exponentially small factor from the Gaussian derivatives and integrate the remaining wider Gaussian against the power, bounded by splitting at $|y|=1$. A fixed neighborhood of $s$ supplies the lower bound. These comparisons are effective, for instance by taking the cutoff with fixed bounded derivatives on the unit scale. Also $q'(s)<0$ for $s>0$. Write the power as the integral of interval indicators $1_{|y|<b}$ against $a b^{-a-1}\,db$. For each interval the differentiated convolution is the Gaussian at $s+b$ less that at $s-b$. Absolute convergence follows from the same integrability.

Write $h=P_t/P$, $j=P_{tt}/P$, $\ell=P_X/P$, with all $X$ derivatives here at fixed $t$. Then
$$
 \ell=Dj+D\frac{1-\sigma}{\sigma}h^2,\qquad
 h_t=j-h^2,\qquad h=O(B^{-1}),\quad j,\ell=O(B^{-2}),\quad h_X=O(B^{-3}).
$$
The last bound uses $Q_{Xt}=D Q_{ttt}$. In the metric take $t=Y-\rho X$. Put $Z=-C\log P$ and $c=Ca\sigma$. Thus $|Z-c\log B|\le K$ for a fixed $K$. In particular, the correction on the first axis is twice the leading correction on the characteristic ray.

## Global distance

Keep [#7993's length](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/FIELD.md) with $u=(\sqrt{17}-1)/4$, $P_0=(2,1)$, $n=(1+u^2)P_0+C(u,u(2-u))$ and $\varepsilon=1/20000$,
$$
 F_0=\max\{vX,\ 2.33X+0.48Y,\ (P_0-\varepsilon n)\cdot H+\varepsilon |n|r,\ 1.51(X+Y)\}.
$$
It is between $2.1r$ and $3r$. The disk is a supremum over ordered nonnegative slopes. Each such slope $(x,y)$ gives twice the sum of the log norms of the matrix and its exterior square with weights $x-y,y$, so $F_0$ is subadditive.

Take $A_0>3K+c\log4$ and form
$$
 F_a=vX+Z+A_0,\qquad G=\max(F_0,F_a),\qquad F=\min(G,MX).
$$
For a product write subscripts $1,2$ for its factors with $X_1\ge X_2$, in either order. Both ordered coordinates change from those of factor one by at most $X_2$. This follows from the singular value min-max inequality applied to multiplication on the left or right, then to multiplication by the inverse, whose norm also equals $e^{X_2/2}$. Thus
$$
 B_{12}\le B_1+\sqrt{X_2}+(1+\rho)X_2\le4B_1B_2,
$$
since $B_1 B_2\ge1+X_2$. The intercept pays for the three bounded errors and $c\log4$. This proves subadditivity of $F_a$ and therefore of $G$ without any restriction on which support wins.

The derivative bounds above give $G$ a finite Lipschitz constant in the sup norm of the two ordered coordinates, by convexity of the chamber and the maximum rule. Take $M$ larger than that constant and $3\sqrt2$. If both factors use $G$, or both use $MX$, use the corresponding triangle inequality. When only one uses the cap $MX$, compare the product with the factor using $G$. Its change in either coordinate is bounded by the capped factor's $X$ regardless of size, proving the mixed inequality. The cap is active near zero and inactive outside a compact set by the strict choice of $M$.

The resulting length is bi-invariant under compact isotropy, symmetric by reciprocal singular values, and between $F_0$ and $Mr$. It defines a group-invariant metric with stable norm $F_0$ since $F-F_0=O(\log(2+r))$. On the first axis and the characteristic ray the old axis has strict linear dominance over the other slopes. Hence
$$
 F(X,0)=vX+c\log X+O(1),\qquad F(X,\rho X)=vX+\tfrac c2\log X+O(1).
$$
In particular a positive $c$ violates the bounded transverse oscillation condition of [#7995](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/TUBES.md). See [the stress calculation](STRESS.md) for the choice of $D,\sigma$ and the drift. ∎
