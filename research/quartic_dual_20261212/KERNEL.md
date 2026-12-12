# Heat estimates and propagation

Use [DUAL.md](DUAL.md) at its optimal tuning. Write $\sigma=1-\alpha=\sigma_*$. We allow positive sums of heat profiles to prepare for the [attainment argument](GAP.md). [pcc:unverified]

## Profiles at different starting sections

For $X\ge A\ge 2$ let $G_A(X,t)$ be the heat evolution for time $\tau=X-A$ at diffusivity $D$ of
$$
 f_A(t)=A^{-1}(1+(t/A)^2)^{-2}.
$$
All profiles have the same finite integral. With $R=A+\sqrt{\tau}$ we have uniformly
$$
 G_A(X,t)\ll R^{-1}(1+|t|/R)^{-4}. \tag{1}
$$
Indeed the supremum is bounded by a constant times the smaller of $1/A$ and $1/\sqrt{\tau}$ by convolving in either order. For $|t|\ge R$, one of the convolution arguments has modulus at least $|t|/2$. The power profile there is bounded by $O(A^3/|t|^4)$, the Gaussian by $O(\tau^{3/2}/|t|^4)$. Integrate the other factor in each case. At $\tau=0$ use the initial function.

Let $s(X)=(\log X/X)^{1/2}$. For $1\le j\le3$ we claim
$$
 |\partial_t^j G_A|\ll s(X)^j G_A. \tag{2}
$$
If $\tau\le A^2$ differentiate the initial data, using $|f_A^{(j)}|\ll A^{-j} f_A$ and $X\le2A^2$. Otherwise $\tau\asymp X$. Write the convolution with Gaussian argument $u$ and profile argument $t-u$. For $|u|\le M\sqrt{\tau\log X}$ the differentiated Gaussian is bounded by $O_M(s^j)$ times itself, by its Hermite polynomial formula. On the complement use
$$
 f_A(t-u)\ll (1+|u|/A)^4 f_A(t),\qquad
 G_A(X,t)\gg \tau^{-1/2} f_A(t).
$$
The second estimate follows by integration on $|u|\le1$. Rescale $u$ by $\sqrt{\tau}$ in the tail. The relative error there is bounded by a constant times
$$
 \tau^{(1-j)/2}(1+\sqrt{\tau})^4
 \int_{|v|>M\sqrt{\log X}}(1+|v|)^{4+j}e^{-v^2/(4D)}\,dv.
$$
Extract $X^{-M^2/(8D)}$ and integrate the remaining Gaussian. This proves (2) for a sufficiently large fixed $M$, uniformly even far outside the sector.

On any interval with a fixed nonempty finite sum $G$ of already started profiles, (2) holds for $G$ by positivity with the same constants. The equation gives $G_X/G=O(s^2)$ and $G_{Xt}/G=O(s^3)$. For $K=G^\alpha$ the quotient rule gives precisely the derivative bounds on $\theta,g$ in [DUAL.md](DUAL.md). They extend one-sidedly at a new start. We have $\int_2^\infty s(X)^3\,dX<\infty$.

## Propagation between jumps

Let $I(X)$ denote
$$
 \int_{0.30X}^{0.90X} KP R_1U\,dY
$$
using the moving witness and $t=Y-\rho X$. For all sufficiently large starting sections $R_1U\asymp1$ by positivity and $q=q_0+O(s)$. Both ratios of the entries of $R_2$ to those of $R_1$ at contact, $1/q_0$ and $z$, are strictly between $0.30$ and $0.90$. This persists uniformly by (2). When differentiating with moving endpoints in the $t$ coordinate, the upper contribution is $KP(0.90R_1-R_2)U$ and the lower is $KP(R_2-0.30R_1)U$. They are nonnegative. Integrating the divergence inequality gives
$$
 I'(X)\ge -M_0(\delta(X)+s(X)^3) I(X) . \tag{3}
$$
The section integral is locally absolutely continuous between jumps since the flat distance is Lipschitz and all other factors are smooth there. A single uniform constant $M_0$ works for every choice of starting times and every finite number of profiles. Thus the product of the propagation factors over disjoint consecutive intervals stays bounded below by a fixed positive constant.

## Terminal mass and reflection

At terminal section $X=T$ suppose all $n$ starting times are at most $\sqrt T$. Then $R\asymp\sqrt T$ for each profile, so (1) gives
$$
 \int_{\mathbf R}K\,dt\ll n^\alpha T^{\sigma/2},\qquad
 \int_{|t|\ge T/50}K\,dt\ll n^\alpha T^{1-5\alpha/2}. \tag{4}
$$
Indeed integrate $(1+|t|/\sqrt T)^{-4\alpha}$ with prefactor $(n/\sqrt T)^\alpha$. In particular $4\alpha>1$ and $1-5\alpha/2<0$. The decay in (1) avoids any logarithmic factor from the derivative localization in (2).

Start a single profile at a fixed large section. There $I>0$ by positivity. From (3) and (4) some $Y$ in the sector satisfies $P(T,Y)\gg T^{-\sigma/2}$. Reflection in the second disk and the triangle inequality on the flat yield
$$
 F(2T,0)\le 2F(T,Y)\le 2CzT+C\sigma\log T+O(1).
$$
This already establishes the proposed upper coefficient under the general hypotheses. For strictness at a fixed metric see [GAP.md](GAP.md). ∎
