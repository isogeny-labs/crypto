# Stable axis growth for distances that change with scale

[Weighted tangent proof](TANGENTS.md) · [Exact gradient criterion](FEASIBLE.md) · [Finite-scale estimates](TUBES.md) · [Checks and replay](CHECKS.md)

**Proposed results for review.** In the pointwise primitive stress method of [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/LIMIT.md) allow a group-invariant metric comparable to disk distance, without requiring homogeneity in flat coordinates. Write $F$ for distance from the origin and $C$ for the asymptotic boundary constant. The field may be nonradial. Require uniform positive bulk for all primitive stresses and either bounded field speed or uniformly bounded bulk, as specified in [TANGENTS.md](TANGENTS.md). [pcc:unverified]

The stable norm $f(H)=\lim_{R\to\infty} F(RH)/R$ satisfies
$$
 f(1,0)/C\le z,\qquad z^4+4z=4,\qquad z>0 .
$$
The homogeneous example in [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/FIELD.md) attains this bound. At a differentiability point inside the chamber, $(x,y)=\nabla f/C$ must pass
$$
 x+2y+\sqrt{(x^2+y^2)(x^2+(1-y)^2)}\le2.
$$
This condition exactly characterizes the constant velocity comparisons at one ordered gradient. The proof uses one weight for the full family of stress tests. It accounts for correlations between the velocity and the distance gradient. At stable equality the entire sector $0\le Y\le\rho X$ has $f(X,Y)=CzX$, where $0.467<\rho<0.468$.

With the [integrable error hypothesis](TUBES.md), the finite-scale bound is
$$
 F(T,0)\le CzT+C\log T+O(1).
$$
Either bounded transverse variation in the specified cone and central strip, or a directional drift of order $1/T$, reduces the remainder to $O(\log\log T)$. Integrable drift gives $O(1)$. Whether a positive logarithmic correction is possible in general with integrable error remains open here.

## Class-count scope

This is an obstruction to improving the first-axis coefficient by changing the distance within the stated pointwise method. It gives no lower bound on the exceptional class count. Retain the [test and class estimate of #7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/README.md) and [its mass and sieve calculation](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/COUNT.md) unchanged. For sufficiently large $p$ use either list of all odd primes through $p^{1/100}$ or $p^{1/22}$. Put $\kappa=1/(11-z)$ and $b=3\kappa/2$, so $0.14795792<b<0.14795793$.

* The proposed effective exceptional count among ordinary absolutely simple genus-three Frobenius sign orbits is $O(p^{2-b}(\log p)^{1-\kappa}(\log\log p)^3)$.
* The proposed unrestricted count of ground-field genus-three hyperelliptic curve classes with separable sextic and no hit is $O(p^{5-b}(\log p)^{1-\kappa})$.

Certification gives a smooth plane-quartic Jacobian for some sign over the ground field with geometric endomorphism ring exactly $\mathbf Z[\pi,p/\pi]$. The statement allows arbitrary conductors and parities, including trace zero. The paired-prime restriction retains the absolute exceptional bound. There is no prescribed sign or relative paired-prime estimate.
