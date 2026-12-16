# Recovering the sign of the scale term

The cost relaxation already has the slots required for the
complementary output. Let h,l be the normalized masses and F
the usual boundary outputs. For a horizontal label replace the
heavy root sum by the light root sum, leaving all individual
cell roots intact. Credit each upward cell to the heavy row
instead of the light row. Call this vector G.

Writing r=(h,l), the full normalized row equation is

    (1−U)F+UG=r.

Indeed the horizontal label root is (1−U) times the heavy
root sum plus U times the light one. An upward cell is
U(1−U) times its reduced value before dividing by the
total of the receiving layer.

Put a=U/(1−U) and let F',G' use costs rescaled by c=H/M.
The exact residual identity is

    r−F' = a(G'−r) − (1+a)(c−1)r.

At any a≥0 the right side is bounded above by
aG'−(a+1.9·10⁻⁸)r. This is affine for a fixed table and
prices. Check both endpoints, allowing different cost prices
but keeping the seven equation prices fixed within each box.
The lower endpoint 3.2·10⁻⁸ is available from #8459.
