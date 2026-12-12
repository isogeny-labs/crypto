"""Check the order-54 transport pole coefficients at rational Tate targets."""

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


def verify(field, b, d):
    curve_a, curve_b, marked = short_tate_model(field(b), field(d))
    alpha = curve_add(marked, marked, curve_a)
    multiples = [None]
    for _ in range(1, 54):
        multiples.append(curve_add(multiples[-1], alpha, curve_a))
    assert curve_add(multiples[-1], alpha, curve_a) is None
    x_alpha = alpha[0]
    torsion = multiples[27]
    t, ordinate = torsion
    assert ordinate == 0

    # The abscissae of the four halves of (t,0) are t ± sqrt(3t²+A).
    root = (3*t*t+curve_a).sqrt()
    assert root != 0
    halves = []
    for x in (t+root, t-root):
        y = (x**3+curve_a*x+curve_b).sqrt()
        assert y != 0
        for ordinate in (y, -y):
            half = x, ordinate
            assert curve_add(half, half, curve_a) == torsion
            halves.append(half)

    for residue in range(4, 9):
        center = multiples[2*residue+1][0]

        def weight(point, doubled):
            x, doubled_x = point[0], doubled[0]
            return (x-x_alpha)*(doubled_x-center)/((x-center)*(doubled_x-x_alpha))

        origin_weights = (weight(multiples[i], multiples[2*i])
                          for i in range(2*residue+2, 27))
        first, second = continuant(origin_weights, field(1), field(0))
        assert (t-center)*first**2 == (t-x_alpha)*second**2, (b, d, residue, "origin")

        for half in halves:
            points = (curve_add(half, multiples[(14-i) % 54], curve_a)
                      for i in range(residue+2, 27-residue))
            odd_weights = (weight(point, curve_add(point, point, curve_a)) for point in points)
            first, _ = continuant(odd_weights, field(-1), field(1))
            assert first == 0, (b, d, residue, "odd half")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("prime", type=int)
    args = parser.parse_args()
    prime = args.prime
    if prime <= 3 or not isprime(prime):
        parser.error("require a prime above three")
    field = fq_default_ctx(prime, 4, "z")
    targets = marked_tate_parameters(prime, 108)
    for b, d in targets:
        verify(field, b, d)
    print(f"F{prime}: verified both pole cancellations in residues 4–8 at all "
          f"{len(targets)} marked order-108 Tate points.")
