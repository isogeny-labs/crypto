# Evidence and limitations

[The initial protocol](MODEL.md) was frozen at e25de4425d6a5642df09d062329b83722b8591f3 before measurement. The preliminary balance at 22 led to [additional endpoint controls](EXTEND.md), frozen at b556e1880e00d36e5914d7402a89e98d86e5d321 before testing the added kernel and full split ledger. All cases use synthetic inputs. The analytic and geometric estimates remain for independent review. [pcc:unverified]

## Arithmetic

* [local.rs](local.rs) compares subtraction of every ordered cone pair with the slope equation for every residue difference at nine odd primes. The [maximum off the origin](local.txt) was one less than the prime, while the origin had multiplicity $q(q-1)$.
* [pairs.rs](pairs.rs) reconstructs every histogram bin from prime factors independently of a direct subtraction of composite frequency numerators. The close-window example uses widths 9, 4, 4 and geometric scale 2. The finite moduli exercise the lift inequalities independently of the asymptotic choice of sampling scale. [The seven histograms](pairs.txt) include 54 nonprimitive close bins with nonzero determinant layer and nonzero last difference. In 100 close bins with nonzero last difference the lift count exceeds the common divisor. The exact horizontal, zero product and signed cases are included.
* [kernel.rs](kernel.rs) compares the full signed Weyl alternant average with the three-by-three Gram determinant of Fourier differences for [eight bandwidths](kernel.txt). The single-center Haar numerator is unchanged on averaging with its central translate since the denominator differences have even total coordinate sum. The last column counts possible dominant indices after the parity restriction. The tenth chord moment numerator is the coefficient norm squared of the fifth difference of the sixth power of the Dirichlet sum. It is 252 times the bandwidth parameter, giving order eleven in the reciprocal parameter after normalization. The fifth power gives numerator 252 and only order ten after normalization.
* [shape.rs](shape.rs) uses integer negative binary logarithms at two illustrative mesh depths. [All nine combinations](shape.txt) of regions and center orderings occur. It checks both width comparisons, the enlarged-modulus condition and the cost identities including 14,954 cluster threshold equalities.
* [ledger.rs](ledger.rs) uses reduced rational arithmetic at both ends of the earlier root enclosure. The [interval results](ledger.txt) include both schedules, the radical prefix change, the rejected cluster scale, the failed single-cover endpoint 21, and failure of the current strict high-rank majorant at 14. The first combined ledger applied the .23 mesh floor to the extended schedule as well. The extended proof only needs .15, and the corrected check retains .23 for the original range. The failures concern these choices only.

## Reproduction

Run `sh replay.sh` here to check both manifests, compile all five programs with warnings denied and overflow checks enabled and compare transcripts. The isolated chain with rustc 1.100.0 matched 38 summaries through [#8007](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/CHECKS.md). For that chain put the pinned predecessor directories side by side using separate checkouts as needed. Use a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_slots_20261212 ../quartic_shortlist_20261212 ../quartic_cyclic_20261212 ../quartic_sublevels_20261212 ../quartic_dual_20261212 ../quartic_heat_20261212 ../quartic_tangents_20261212 ../quartic_contact_20261212 ../quartic_wall_20261212 ../quartic_strips_20261212 ../quartic_ranks_20261212 ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
