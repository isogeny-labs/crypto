"""Check the formal trace limits for the order-five Tate family."""

from sympy import diff, simplify, symbols


def main():
    t, x = symbols("t x", nonzero=True)
    g = 4*x**3 + (t*t - 6*t + 1)*x*x + 2*(t*t - t)*x + t*t
    y_alpha = t*t
    y_double = t
    assert simplify(g.subs(x, t) - y_alpha**2) == 0 and g.subs(x, 0) == y_double**2
    curvature = diff(g, x).subs(x, t) / 2
    # Residue 1, coefficients of q1 and q2 in orders two and minus two.
    first = -2*y_alpha*y_double/t**2
    second = t**2/(2*y_alpha*y_double)
    assert first**2*second**2 == 1
    assert simplify(-6*t*second - 2*first*second) == -1
    print("residue 1: trace -1 and determinant 1 at the formal limit")
    # Residue 2, first and pole coefficients, and constant term of q2.
    first = y_alpha/t
    second = -t/(2*y_alpha)
    constant = -y_double/(2*y_alpha) + t*curvature/(2*y_alpha**2)
    assert 4*first**2*second**2 == 1
    assert simplify(3 - 6*constant + 2*first*second) == -1
    print("residue 2: trace -1 and determinant 1 at the formal limit")


if __name__ == "__main__":
    main()
