# Finite F101 conic protocol

Use the synthetic affine quartic $w^4=x^3-3x+1$ and elliptic map
$(x,w)\mapsto(x,w^2)$. The fixed closed place has $x^2+79x+46=0$
and $w=x^2+3$. Its trace is $T=(30,34)$. Keep the rational anchor
$B=(0,1)$ on the quartic throughout.

Use the first 32 affine rational points with nonzero $x$ in lexicographic
order on $(x,w)$. Test all 496 unordered pairs from this list in increasing
index order. Each trial fits a projective conic through the two geometric
points of the fixed place, $B$, and the two points of the pair.

Require a unique fit, smoothness and a finite slope chart that accounts
for the entire simple degree-eight section. Deduplicate projectively
and retain the first accepted presentation. Remove the fixed place and
the three rational anchors used in the fit to define the residual
divisor. Factor the residual cubic over F101. Count an overlap when two
distinct conics both record the same quartic place as residual.

Use signed elliptic columns and reserve $T$ and the image of $B$,
$G=(0,1)$. Check whether elimination keeps a nonzero coefficient on $T$.
Use the full group order 99. Verify any witness against the recorded
traces and as an elliptic group identity. Include the control that
reserves only $T$.

After the scan exposed a graph of residual overlaps, test each family
defined by one shared place, then each connected component of the
graph. In a component with a witness, try deleting contributing rows
while preserving its target coefficient.
