# Claim map and self-review

[Paper](../../papers/pencil-commitment/commitment.pdf) · [Frozen comparison](PROTOCOL.md) · [Replay](proof/checks.txt)

## Where each claim is proved

| Claim | Written argument | Lean coverage |
|---|---|---|
| One checked output, access and rare early wins | §2, affine path and fixed long prefixes | None |
| A trapped component forces costly fourth purchases | §3, variance over translates on extended tapes | None |
| Deficits at B and compensation by long histories | §4, integrated fixed-prefix bounds | None |
| Simultaneous gaps for many second sums | §5, first and second moments and disjoint-list covariance | `gapSupport` checks the support step |
| Ordinary access costs extra and both block lengths localize | §6, integrate (3) and absorb exceptional savings | None |
| Two choices per endpoint suffice | §7, disjoint missing pairs and reciprocal summation | `totalCost` checks the finite sum |
| Preview and retry costs | §§8–9, lift, separating circuits, finite prefixes and geometric retries | None |
| Total optimal means in §1 | §§2–10, including computation and verification | No end-to-end formalization |
| Precommitment, full rank, iterated limits | §11, isolated pair, coupon potential and diagonal argument | None |

[Formal scope](proof/README.md) specifies the map from integer
multiplicities to both finite inequalities. Neither result imports
a probability law into Lean.

## Falsifier checks

* The second sum remains uniform at the first switch in ordinary
  access. One cannot condition on the stopped length and reuse a
  fixed-length coupon law. Section 4 gives a first-hit example.
  In §5 remove the index-zero coupon. It is shared by all candidate
  sums and would invalidate the bounded-overlap count.
* Charging a common lower floor for every block would be wrong.
  Section 7 permits leaving at B instead of F with almost sure
  completion. Section 6 then forces order A expected excess in
  the second block. Only policies close to optimal have both
  claimed centers. The deficit inequalities retain long histories,
  and the positive surplus pays even for savings on very late
  two-block successes.
* Preview changes the first decision. The lower bound (3) cannot
  survive this change since the first length can now depend on
  the second sum. The common deficit bound still applies.
* Walk availability is checked at both endpoints. Following just
  one side would give a single-gap tail in §7. In the lift a coupon
  can appear twice, so the exponent in §8 has a factor of one half.
  The sharper estimate for bounded circuits in §11 explicitly
  pays for collisions. The contour bound unions over possible
  lengths before any conditioning on a selected walk.
* Every retry after the first group uses ordinary access. The
  fourth-purchase lower bound counts additional purchases even
  if the policy discards all previous rows. Each rejection costs
  a draw. Setup, graph checks, independent verification and the
  storage convention enter §10. A single observed edge can suffice
  at rank one, so a rank-first lower bound cannot price this output.
* The common 3h dominates both expansions. Improving a diverging
  correction alone gives no fixed fractional saving in this limit.

## Review status

The predictions in [the protocol](PROTOCOL.md) match the written
bounds within their stated precision. [pcc:unverified] Priority,
uniformity of the stochastic reductions, the torus argument and
the implementation model warrant independent review. No finite
price guarantee follows from the asymptotic remainder. The replay
uses no experimental inputs. No model of discrete logarithms is
assumed or evaluated.
