"""Check the initial ranks and simple scalar fibers at doubled order sixty."""

from argparse import ArgumentParser

from flint import fmpz_mod_poly_ctx, fq_default_ctx, nmod

from initial_row_replay import verify
from transport import curve_add, regular_scalar_derivative


def verify_scalar_jumps():
    modulus = fmpz_mod_poly_ctx(239)([-7, 0, 1])
    field = fq_default_ctx(modulus=modulus, var="z")
    target = field(3), field(204)
    difference = field(18), field([0, 172])
    for residue in range(10, 15):
        derivative = regular_scalar_derivative(field, (1, 0), target, difference, 60, residue)
        assert any(entry for row in derivative for entry in row)
    print("Verified five simple scalar fibers at doubled order sixty.", flush=True)


def verify_initial_ranks():
    prime, curve_a, curve_b, x, y = 113, 1, 16, 14, 66
    target = nmod(x, prime), nmod(y, prime)
    multiple = target
    for _ in range(119):
        assert multiple is not None
        multiple = curve_add(multiple, target, nmod(curve_a, prime))
    assert multiple is None
    for base in (14, 17, 20, 23, 26, 29):
        verify(prime, curve_a, curve_b, x, y, base, 0)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--initial", action="store_true", help="check the six initial square-map fixtures")
    if parser.parse_args().initial:
        verify_initial_ranks()
    else:
        verify_scalar_jumps()
