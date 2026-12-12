# The sharp first-axis logarithmic supremum

[Moving stress](DUAL.md) · [Heat propagation](KERNEL.md) · [Nonattainment](GAP.md) · [Exact controls](CHECKS.md)

**Proposed theorem for review.** Under the hypotheses below, for every fixed admissible metric and field there is a number $\eta>0$ such that
$$
 F(T,0)\le CzT+C(\sigma_*-2\eta)\log T+O(1).
$$
Over all such examples the supremum of the upper limiting ratio $(F(T,0)-CzT)/(C\log T)$ as $T\to\infty$ is exactly $\sigma_*=0.1541261027\ldots$. No fixed example attains it. At the value $C=1+\sqrt{(13+5\sqrt{17})/8}$ in [#7997](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/README.md), the supremal coefficient of $\log T$ is $0.470063599\ldots$. [pcc:unverified]

Here $z$ is the positive root of $z^4+4z=4$, $\rho=(4-2z-z^2)/(2+2z^3)$ and the exact formula for $\sigma_*$ is in [DUAL.md](DUAL.md). The result sharpens the coefficient one in [#7995's normalized bound](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/TUBES.md). It does not require the additional small drift or transverse oscillation conditions.

## Hypotheses

As in [#7995](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/TANGENTS.md), work in $\mathrm{Sp}_4(\mathbf R)/U(2)$ with disk distances $X\ge Y\ge0$ equal to twice the logarithms of the two largest singular values, $r=|(X,Y)|$. Let $F$ be distance from the origin for a group-invariant metric comparable above and below to Riemannian distance. For a smooth exterior field and some $C,m>0$ require almost everywhere
$$
 S:\nabla V\ge m,\qquad S(\nabla F,V)\le(C+\epsilon(r))S:\nabla V
$$
for every realification of $S=I-2A^2$ with $A$ Hermitian traceless, $\operatorname{tr}A^2=1$. Assume bounded speed or uniformly bounded bulk. The error is nonnegative, tends to zero and satisfies
$$
 \int_{X_0}^{\infty}\sup_{X\le r\le2X}\epsilon(r)\,dX<\infty.
$$

## Proof and audit of the lower examples

A perturbation of **both** diagonal entries of the primitive witness supplies a free diffusion coefficient. The optimal dual quadratic has its mixed sign reversed from the forward calculation. The exact product identity in [DUAL.md](DUAL.md) matches the two optima. The second-order correction cancels the full row against an arbitrary averaged field. [KERNEL.md](KERNEL.md) gives the upper coefficient with a single heat profile. [GAP.md](GAP.md) starts many profiles at different scales and uses the second disk rotations to exclude equality. The constants in the resulting deficit depend on the example.

For the converse, fix $0<\beta<\sigma_*$. Here are the inputs checked in [#7997](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/README.md).

1. The [time-shifted evolution](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/HEAT.md) uses tail exponent $a=\beta/\sigma_*<1$. Scaling gives a correction within a bounded constant of $C\beta\log(\sqrt{1+X}+|Y-\rho X|)$. The singular value perturbation works in either multiplication order. For $X_1\ge X_2$ the product of the two scale factors is at least $1+X_2$, paying for the additive change of the transverse coordinate. The fixed intercept and the Lipschitz cap cover the mixed product cases. Along the first axis the heat branch dominates at large radius.
2. In the [compressed determinant](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/STRESS.md) put $h=P_t/P$, $j=P_{tt}/P$ in that paper's notation. The velocity derivatives are $-k(j-h^2)$ in $Y$ and $k\rho(j-h^2)+O((1+X)^{-3/2})$ in $X$. They cancel the explicit mixed and diagonal $h^2$ terms. The remaining coefficient is $kV_0(1-\sigma_*)/\sigma_*-(i+2b_0 k+nk^2)$, zero at $k_*$. The complementary compressed eigenvalue stays positive, so the determinant error costs only its own order. The fourth-power relation for $z$ and the independent product check in [dual.rs](dual.rs) verify the matching parameters.
3. Near the [wall](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/FIELD.md) the transverse heat argument has order $X$, so smoothing the second velocity multiplier at zero costs $O(X^{-2})$. The positive determinant gain proportional to $1-\tanh^2(Y/2)$ absorbs the first-order wall difference. The middle transition has a strict linear support gap over the axial term, larger than the logarithmic correction eventually. The angular derivative there is absorbed by strict stress slack. The integral error and positive bulk required here therefore persist. No uniform control as $a$ increases to one is needed.

This gives $F(T,0)=CzT+C\beta\log T+O(1)$ for every such $\beta$. Multiplying the whole metric and boundary constant by the same positive scalar covers other $C$. Together with the fixed-metric gap this establishes the proposed supremum.

## Counting scope

We keep [#7997's separate transfer](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/TRANSFER.md) for fixed $\beta<\sigma_*$. With $b=(3/2)/(11-z)$ and $\kappa=(1+\beta/2)/(11-z)$ the proposed effective bounds on either list of all odd primes through $p^{1/100}$ or $p^{1/22}$ remain

* $O(p^{2-b}(\log p)^{1-\kappa}(\log\log p)^3)$ uncertified ordinary absolutely simple genus-three Frobenius sign orbits,
* $O(p^{5-b}(\log p)^{1-\kappa})$ ground-field genus-three hyperelliptic curve classes with separable sextic and no hit.

The [same certification test](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/README.md) gives a smooth plane-quartic Jacobian for some sign with geometric order $\mathbf Z[\pi,p/\pi]$. It allows arbitrary conductors, all coefficient parities and trace zero. The restriction to paired primes remains absolute, with no prescribed sign. The upper bound here concerns a metric and pointwise comparison. It implies no optimality of either counting estimate.
