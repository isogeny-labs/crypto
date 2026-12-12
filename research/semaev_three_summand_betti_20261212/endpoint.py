"""Certify the degree-four multiplication rank for every order-four target."""

from sympy import GF, QQ, Matrix, Poly, factor, gcd, lcm, symbols
from sympy.polys.matrices import DomainMatrix

s = symbols("s")
quadrics = (
    {(0, 1, 1): 2 * s},
    {(0, 2, 0): 1, (0, 1, 1): 2, (1, 0, 1): 2 * s, (0, 0, 2): -s},
    {(1, 1, 0): 2, (1, 0, 1): 2, (0, 0, 2): -1},
    {(2, 0, 0): 1},
)


def terms(degree):
    return [(i, j, degree - i - j) for i in range(degree + 1) for j in range(degree - i + 1)]


def exponent_sum(left, right):
    return tuple(a + b for a, b in zip(left, right))


def norm_matrix():
    source = terms(3)
    target = {term: i for i, term in enumerate(terms(5))}
    matrix = Matrix.zeros(2 * len(target), 5 * len(source))
    for slot in range(2):
        for j, form in enumerate(quadrics):
            for i, term in enumerate(source):
                for exponent, coefficient in form.items():
                    row = slot * len(target) + target[exponent_sum(term, exponent)]
                    matrix[row, (slot + j) * len(source) + i] = coefficient
    return matrix


def products(basis):
    source = terms(3)
    target = {term: i for i, term in enumerate(terms(4))}
    matrix = Matrix.zeros(3 * basis.rows, 5 * len(target))
    for j, variable in enumerate(((1, 0, 0), (0, 1, 0), (0, 0, 1))):
        for slot in range(5):
            for i, term in enumerate(source):
                col = slot * len(target) + target[exponent_sum(term, variable)]
                matrix[j * basis.rows:(j + 1) * basis.rows, col] = basis[:, slot * len(source) + i]
    return matrix


def integral_kernel(matrix):
    basis = DomainMatrix.from_Matrix(matrix).convert_to(QQ.frac_field(s)).nullspace().to_Matrix()
    for i in range(basis.rows):
        row = list(basis[i, :])
        denominator = lcm([entry.as_numer_denom()[1] for entry in row])
        row = [factor(entry * denominator) for entry in row]
        divisor = gcd(row)
        basis[i, :] = Matrix([[factor(entry / divisor) for entry in row]])
    assert basis.rows == 8
    assert all(Poly(entry, s).get_domain().is_ZZ for entry in basis)
    assert (matrix * basis.transpose()).applyfunc(factor).is_zero_matrix
    return basis


def main():
    matrix = norm_matrix()
    image = products(integral_kernel(matrix))
    rows = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 18, 21)
    cols = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 24, 29, 44)
    determinant = factor(image.extract(rows, cols).det(method="domain-ge"))
    assert factor(determinant + 131072000 * s**24 * (4 * s - 1)) == 0
    print(f"integral minor: {determinant}")
    for parameter in (1, 2, 3):
        basis = DomainMatrix.from_Matrix(matrix.subs(s, parameter)).convert_to(GF(5)).nullspace()
        assert basis.shape[0] == 8
        rank = DomainMatrix.from_Matrix(products(basis.to_Matrix())).convert_to(GF(5)).rank()
        assert rank == 19
        print(f"p=5, s={parameter}: multiplication rank {rank}")


if __name__ == "__main__":
    main()
