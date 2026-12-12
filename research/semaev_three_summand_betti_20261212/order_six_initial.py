"""Verify a primitive integral linear syzygy on the order-twelve family."""

import json
from functools import reduce
from math import gcd
from pathlib import Path

from sympy.polys.domains import ZZ
from sympy.polys.rings import ring

from endpoint import exponent_sum, terms


def main():
    polynomials, h = ring("h", ZZ)
    witness = json.loads(Path(__file__).with_name("order_six_witness.json").read_text())
    factors = [polynomials.from_dict({(i,): a for i, a in enumerate(row) if a}) for row in witness["factors"]]
    vector = []
    for row in witness["rows"]:
        if row is None:
            vector.append(polynomials.zero)
            continue
        scalar, entries = row
        entry = polynomials(scalar)
        for index, exponent in entries:
            entry *= factors[index]**exponent
        vector.append(entry)
    assert len(vector) == 270
    assert reduce(gcd, (a for entry in vector for a in entry.values())) == 1

    # Tate coefficients b_R and c_R with common denominator den.
    den = 16*h*h
    b = h**6 - 16*h**5 + 112*h**4 - 440*h**3 + 1024*h*h - 1344*h + 768
    c = 2*h*(h**4 - 12*h**3 + 56*h*h - 120*h + 96)
    # Coefficients of the target-conditioned norm after clearing den².
    forms = (
        {(0, 0, 2): b*(den-c), (0, 1, 1): -b*den},
        {(1, 0, 1): -b*den, (0, 0, 2): b*den, (0, 1, 1): (c-den)*den, (0, 2, 0): den**2},
        {(1, 0, 1): (c-den)*den, (1, 1, 0): 2*den**2, (0, 0, 2): -den**2},
        {(2, 0, 0): den**2},
    )
    monomials = terms(4)
    for variable in range(3):
        row = vector[90*variable:90*(variable+1)]
        for slot in range(3):
            image = {term: polynomials.zero for term in terms(6)}
            for component, form in enumerate(forms):
                for i, term in enumerate(monomials):
                    for exponent, value in form.items():
                        image[exponent_sum(term, exponent)] += row[15*(slot+component)+i]*value
            assert not any(image.values())
    for slot in range(6):
        image = {term: polynomials.zero for term in terms(5)}
        for variable, axis in enumerate(((1, 0, 0), (0, 1, 0), (0, 0, 1))):
            for i, term in enumerate(monomials):
                image[exponent_sum(term, axis)] += vector[90*variable+15*slot+i]
        assert not any(image.values())
    print("Verified 378 integral polynomial identities and primitive coefficient content")


if __name__ == "__main__":
    main()
