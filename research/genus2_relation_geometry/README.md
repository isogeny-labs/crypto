# Genus-2 relation varieties

**Open question.** Which properties of additive relations on Jacobians with elliptic subcovers persist on generic, absolutely simple genus-2 Jacobians?

The long-term goal is a classical discrete-logarithm complexity bound of $\widetilde O(q^{1-\varepsilon})$ for fixed $\varepsilon>0$ over $\mathbb F_q$, in families with prime-order subgroups of size comparable to $q^2$. Square-root methods cost about $q$ group operations in this regime. The standard double-large-prime exponent $2-2/g$ also equals 1 at genus 2. No improvement is claimed here.

## Geometric baseline

Work over an algebraic closure in characteristic different from 2. Choose a Weierstrass point $W$ on a smooth genus-2 curve $C$ and write $\Theta=C-W$ inside $J=\operatorname{Jac}(C)$. For $T\in J$, define the ordered relation fiber

$$
R_m(T)=\{(P_1,\ldots,P_m)\in C^m:\ [P_1+\cdots+P_m-mW]=T\}.
$$

- **Two points.** Since $\Theta=-\Theta$ and $\Theta^2=2$, a generic translate intersects $\Theta$ in two points. They give the two orderings of a single effective divisor. At $T=0$ the hyperelliptic pencil gives a positive-dimensional fiber.
- **Three or more points.** By Riemann–Roch the unordered fiber is the complete linear system of $T+mW$, a projective space of dimension $m-2$. Ordering the points gives a finite cover ramified along collisions.
- **First comparison case.** For a general base-point-free, simply branched degree-three pencil in characteristic zero, Riemann–Hurwitz gives eight simple branch values. The connected degree-three cover has monodromy $S_3$. Its Galois closure parametrizes ordered fibers and has degree six. Each branch value contributes three to ramification, so $2g-2=-12+24=12$. The normalization of the ordered curve thus has genus 7.

## What changes under quotient and specialization?

The map given by $|2\Theta|$ realizes $K=J/\{\pm1\}$ as a quartic. The image of $\Theta$ is a conic cut out twice by a trope plane. Two Kummer points determine the unordered images of the sum and difference. Independent sign choices prevent addition from descending as a single-valued operation.

A maximal separable elliptic subcover $C\to E$ of degree $n$ prime to the characteristic yields a complementary elliptic factor and an isogeny $J\sim E\times E'$. In characteristic zero this puts the polarized Jacobian on the Humbert surface of discriminant $n^2$. Absolute simplicity rules out such factors. An elliptic fibration on the resolved Kummer surface alone does not imply an elliptic quotient of $J$.

## Research checklist

Start with the degree-three pencil. For a reduced rational fiber, compare its six geometric orderings with the orderings fixed by Frobenius. A transposition or a three-cycle fixes none of them. Use this distinction when comparing split and absolutely simple examples.

- [ ] **Ordered fibers.** Document when the degree-three pencil acquires base points or higher ramification. Record the normalization and monodromy in each case.
- [ ] **Signs.** Describe the image of $R_3(T)$ under the Kummer quotient. Identify coincidences of sign choices when a partial sum lies in the two-torsion subgroup.
- [ ] **Specialization.** Compare a degree-two elliptic subcover with a deformation off the discriminant-4 Humbert surface. List which correspondences extend and which require the extra elliptic factor.
- [ ] **Descent.** For a rational base point and target, distinguish Frobenius cycle types on reduced degree-three divisors. Record separately the counts of rational unordered divisors and completely split divisors.
- [ ] **Complexity.** Specify the finite-field family, subgroup size, cost model and success probability for any proposed bound. Account for all stages, including preprocessing and linear algebra. Track constant-factor improvements separately from exponent changes.

## Reading

- Cassels and Flynn, *Prolegomena to a Middlebrow Arithmetic of Curves of Genus 2* (1996), for theta and Kummer geometry.
- Shaska, [Curves of genus 2 with (n, n)-decomposable jacobians](https://arxiv.org/abs/math/0312285), for maximal elliptic subcovers over the complex numbers.
- Chung, Costello and Smith, [Fast, uniform, and compact scalar multiplication](https://arxiv.org/abs/1510.03174), for signed recovery from Kummer arithmetic.
- Gaudry, Thomé, Thériault and Diem, *A Double Large Prime Variation for Small Genus Hyperelliptic Index Calculus* (2007), for the complexity benchmark.
