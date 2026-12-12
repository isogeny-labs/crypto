"""Check low-residue transport pole coefficients at rational Tate targets."""

from argparse import ArgumentParser

from flint import fq_default_ctx
from sympy import isprime

from initial_row_replay import marked_tate_parameters
from quadratic_sweep import short_tate_model
from transport import curve_add


def continuant(weights, first, second):
    for weight in weights:
        first, second = -first-weight*second, first
    return first, second


def verify(field, b, d, order):
    curve_a, curve_b, marked = short_tate_model(field(b), field(d))
    alpha = curve_add(marked, marked, curve_a)
    multiples = [None]
    for _ in range(1, order):
        multiples.append(curve_add(multiples[-1], alpha, curve_a))
    assert curve_add(multiples[-1], alpha, curve_a) is None
    x_alpha = alpha[0]
    half_period = order//2
    torsion = multiples[half_period]
    t, ordinate = torsion
    assert ordinate == 0

    # Translate the rational half of alpha by the four two-torsion points.
    # The other abscissae solve x²+tx+(t²+A)=0.
    root = (-3*t*t-4*curve_a).sqrt()
    assert root != 0
    two_torsion = (torsion, ((-t+root)/2, field(0)), ((-t-root)/2, field(0)))
    assert all(x**3+curve_a*x+curve_b == 0 for x, _ in two_torsion)
    halves = [marked]+[curve_add(marked, point, curve_a) for point in two_torsion]
    assert all(curve_add(half, half, curve_a) == alpha for half in halves)

    for residue in range(4, order//6):
        center = multiples[2*residue+1][0]

        def weight(point, doubled):
            x, doubled_x = point[0], doubled[0]
            return (x-x_alpha)*(doubled_x-center)/((x-center)*(doubled_x-x_alpha))

        origin_weights = (weight(multiples[i], multiples[2*i])
                          for i in range(2*residue+2, half_period))
        first, second = continuant(origin_weights, field(1), field(0))
        assert (t-center)*first**2 == (t-x_alpha)*second**2, (b, d, residue, "origin")

        for half in halves:
            points = (curve_add(half, multiples[-i % order], curve_a)
                      for i in range(residue+2, half_period-residue))
            odd_weights = (weight(point, curve_add(point, point, curve_a)) for point in points)
            first, _ = continuant(odd_weights, field(-1), field(1))
            assert first == 0, (b, d, residue, "odd half")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("prime", type=int)
    parser.add_argument("--order", type=int, choices=(54, 60), default=54, help="order of the doubled target")
    args = parser.parse_args()
    prime = args.prime
    if prime <= 3 or not isprime(prime):
        parser.error("require a prime above three")
    order = args.order
    field = fq_default_ctx(prime, 2, "z")
    targets = marked_tate_parameters(prime, 2*order)
    for b, d in targets:
        verify(field, b, d, order)
    print(f"F{prime}: verified both pole cancellations in residues 4–{order//6-1} at all "
          f"{len(targets)} marked order-{2*order} Tate points.")
