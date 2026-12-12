# One certificate at high confidence

[Protocol](PROTOCOL.md) · [Paper](../../papers/pencil-confidence/confidence.pdf) · [Self-review](REVIEW.md) · [Lean scope](proof/README.md) · [Leads](LEADS.md)

In each block of L=floor(p log p+yp) attempts a fresh uniform
coefficient b defines the polynomial X²−bX+u, with independent uniform
u per attempt. Two distinct roots contribute a signed incidence row.
One pair of labels is fixed before any draws.

For fixed c>0 and failure c p^(−a) the draft derives the following
caps for either a prescribed target or a full-rank requirement.

| Regime | Budget |
|---|---|
| 0<a<1 | Two blocks plus order p^a attempts |
| a=1 | A profile on the scale p after two blocks, a plateau, then transitions near the third boundary. Depending on c, a fourth block may be required. |
| 1<a<2 | Three blocks plus order p^(a−1) attempts |

The coefficients differ between the two goals. §§7–10 give tie rules
and §11 gives an exact finite test. §§12–13 price a checked direct
baseline at matched success. A saving per valid row can disappear when
counting every draw. In particular the expected order for an early
stopping fresh target is p, versus p log p under this reuse schedule
at fixed prices. The hard-cap comparison has a different threshold.

This is a synthetic mathematical draft. No experimental performance or
cryptographic advantage is claimed.
