# Protocol: forced small recursion of `hashed-ecdl-tensor`, counted cost

Frozen 2026-12-15T06:10Z, before any run. Scope: a correctness and cost
observation on forced cells only. It is not a measurement of the hashed
factor-base method at any size where the recursive step could be admitted.

## Question

When the Appendix D.4 recursive step is forced on the smallest cells (size and
shrink admission bypassed, kernel, modes, packet entries, children and
reconstruction unchanged), does it return the same count as independent direct
contraction, and what does it cost relative to direct contraction?

## Cells

All cells are public fixed truth tables; nothing is random.

- Family A (the eight cells of the existing test
  `forced_small_packet_recursion_matches_independent_direct_contraction`):
  one edge, one unary tensor on each side, tables `(3,3) (2,2) (1,2) (0,3)`,
  row/column labels `(0,3)` and `(3,0)`. Table 1 is the built-in
  unary-integer-add program, table 2 the unary-less-than program, tables 0 and
  3 are literal truth tables. One forced layer; children contracted directly.
- Family B (the cell of `coupled_nested_contraction_preserves_old_packet_creation_precision`):
  one edge, `predicate(1,2)` against `predicate(1,3)`, labels `(0,3)`, one and
  two forced layers.
- Family C (the parallel-port cell of
  `coupled_packets_match_direct_counts_with_parallel_ports_and_quadratic_modes`):
  two edges, `predicate(2,6)` on both sides, labels `(0,3)`, one forced layer.
  A second layer is attempted and reported; an error there is recorded as
  "not available", not as a failure of the kernel, because no existing test
  forces two layers on this cell.

Ring `Ring::new(4, 3)` and precision 3 throughout, as in those tests.

## Unit and measurement

The crate's counted unit is `Meter::used`, the primitive steps the meter
charges. For every cell and layer count the direct path (`brute_tensor`) and
the forced path (`forced`: packing, mode generation, children and Hermite
reconstruction) each run on a fresh meter with the default vector and bit
limits and a 5,000,000,000 step limit; the ring and graph are built before
both measurements and are not charged to either. Reported: both counts (which
must be equal), direct steps, forced steps and the ratio forced/direct. The
meter is a diagnostic inventory, not a calibrated cost: a step is not the same
work in both paths, so the ratio is a counted-step ratio and nothing more.

## Limits

One thread, four build jobs, through `exp build`. A whole run is bounded by
the step limit above; no run is expected near one minute.

## Outcomes

- Counts equal on every cell, layers 1 and 2: the forced kernel agrees with
  direct contraction on these cells.
- Any unequal count: correctness failure of the forced kernel on that cell;
  recorded as such, with the raw output.
- Ratio below, at or above 1: the forced path costs fewer, the same or more
  counted steps than direct contraction on that cell. Any of the three is
  recorded; none is evidence about real sizes, where the source admission
  threshold (`root_u > 0`, never reached for `usize` edge counts) excludes the
  recursion.

## Seeds

No new seed is needed: every cell is a fixed public fixture and the test is
not randomized (`docs/experiment-seeds.md` applies to randomized runs only).
