"""Certify the near-center origin poles for even half-periods."""

from argparse import ArgumentParser

from doubled_thirty_six import B, ONE, ZERO, constant, divide, fraction, multiple, path, subtract, weight
from first_square import prime_to_six


def pole_factors(distance):
    half_width = (distance-1)//2
    center = divide(constant(B), multiple(distance)[0])
    weights = (
        weight(divide(constant(B), multiple(offset)[0]), multiple(2*offset)[0], center)
        for offset in range(distance-1, 0, -1)
    )
    first, second = path(weights, ONE, ZERO)
    numerator, denominator = weight(constant(0), None, center)
    pole = denominator*first**2-numerator*second**2

    # Roots of these factors force an equality among small multiples of alpha.
    excluded = []
    for step in range(1, half_width+1):
        x, den = multiple(3*step)[0]
        predicate, _ = fraction(x*x-B*den*den, den*den)
        excluded.append(predicate)
    if half_width:
        predicate, _ = subtract(multiple(half_width+1)[0], multiple(half_width)[0])
        excluded.append(predicate)
    if distance in (3, 9):
        predicate, _ = subtract(multiple(2)[0], constant(B))
        excluded.append(predicate)

    content, factors = pole.factor()
    assert prime_to_six(content) == 1
    return factors, excluded


def verify_distance(distance):
    if distance not in (1, 3, 5, 7):
        raise ValueError("the replay covers distances 1, 3, 5 and 7")
    factors, excluded = pole_factors(distance)
    for factor, _ in factors:
        assert factor in (B, -B) or any(not predicate % factor for predicate in excluded), factor
    print(f"Verified the near-center pole at distance {distance}.", flush=True)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("distance", nargs="*", type=int, choices=(1, 3, 5, 7))
    for distance in parser.parse_args().distance or (1, 3, 5, 7):
        verify_distance(distance)
