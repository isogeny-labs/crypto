# Evidence and limits

[MODEL.md](MODEL.md) and its digest were committed at 15413cfa767bd762dbe47a675ee3cb721d80c218 before new measurements. All examples use synthetic finite arithmetic. They check the formulas and failure cases. The estimates for prime intervals, cohomology, geometry and asymptotic counts require mathematical review. [pcc:unverified]

* [slots.rs](slots.rs) uses two fresh candidate primes at each prefix with reciprocal weights and uniform completion. It factors every product independently for its divisor table. The [three-slot example](slots.txt) has a single ordering per product, contrary to an initial expectation of a collision. The four-slot example has 19 paths giving eight products, so using just the largest single-path mass fails. Checks include normalized masses, falling factorial bounds, the diagonal, first and rounded square-root moments by pair enumeration and the divisor majorants. Two exceptional primes test the full conditional exponential moment. Counting only the first bad occurrence underestimates it.
* [cone.rs](cone.rs) enumerates reduced tilted cone frequencies for 77, 91 and 95 with masses 3, 2 and 6 in units of 1/11. It forms centered differences, checks determinant lifting, diagonal rigidity and multiplicity per triple. The [weighted off-diagonal numerator](cone.txt) is 1560, with both shared-prime and coprime examples.
* [mesh.rs](mesh.rs) uses integer negative binary logarithms of normalized dyadic scales. Both shear orderings and the unsheared branch pass the improved final-width tests. [168 nontrivial cases](mesh.txt) attain equality in both shape comparisons simultaneously.
* [ledger.rs](ledger.rs) checks both ends of the outward interval for the positive root, the strict ranks, angular, mesh and incidence exponents. The [minimum strict gap](ledger.txt) against the affine majorant exceeds 56 parts per million. Perturbing the active scale by either sign of 0.00001 fails one leading inequality. The old mesh, charging the largest modulus on every shape and extending this schedule to 39 are rejected separately.

## Reproduction

Run `sh replay.sh` here to verify the manifests, compile with warnings denied and overflow checks enabled and compare the four transcripts. The clean isolated chain with rustc 1.100.0 matched all 37 summaries through [#8006](https://github.com/isogeny-labs/crypto/blob/c44860c2c7a7e98209fa4a08d048b37c5f39e3f5/research/quartic_shortlist_20261212/CHECKS.md). For the full chain use the pinned predecessor directories side by side, including separate checkouts as needed, with a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_shortlist_20261212 ../quartic_cyclic_20261212 ../quartic_sublevels_20261212 ../quartic_dual_20261212 ../quartic_heat_20261212 ../quartic_tangents_20261212 ../quartic_contact_20261212 ../quartic_wall_20261212 ../quartic_strips_20261212 ../quartic_ranks_20261212 ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
