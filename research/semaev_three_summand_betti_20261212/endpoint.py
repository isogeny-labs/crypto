"""Certify symbolic multiplication ranks for the order-three and order-four families."""

from sympy import GF, QQ, Matrix, Poly, factor, gcd, lcm, resultant, symbols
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


def norm_matrix(base, degree, forms=quadrics):
    source = terms(degree)
    target = {term: i for i, term in enumerate(terms(degree + 2))}
    matrix = Matrix.zeros((base - 2) * len(target), (base + 1) * len(source))
    for slot in range(base - 2):
        for j, form in enumerate(forms):
            for i, term in enumerate(source):
                for exponent, coefficient in form.items():
                    row = slot * len(target) + target[exponent_sum(term, exponent)]
                    matrix[row, (slot + j) * len(source) + i] = coefficient
    return matrix


def products(basis, base, degree):
    source = terms(degree)
    target = {term: i for i, term in enumerate(terms(degree + 1))}
    matrix = Matrix.zeros(3 * basis.rows, (base + 1) * len(target))
    for j, variable in enumerate(((1, 0, 0), (0, 1, 0), (0, 0, 1))):
        for slot in range(base + 1):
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
    assert all(Poly(entry, s).get_domain().is_ZZ for entry in basis)
    assert (matrix * basis.transpose()).applyfunc(factor).is_zero_matrix
    return basis


def transition_endpoint():
    matrix = norm_matrix(4, 3)
    basis = integral_kernel(matrix)
    assert basis.rows == 8
    image = products(basis, 4, 3)
    rows = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 18, 21)
    cols = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 24, 29, 44)
    determinant = factor(image.extract(rows, cols).det(method="domain-ge"))
    assert factor(determinant + 131072000 * s**24 * (4 * s - 1)) == 0
    print(f"integral minor: {determinant}")
    for parameter in (1, 2, 3):
        basis = DomainMatrix.from_Matrix(matrix.subs(s, parameter)).convert_to(GF(5)).nullspace()
        assert basis.shape[0] == 8
        rank = DomainMatrix.from_Matrix(products(basis.to_Matrix(), 4, 3)).convert_to(GF(5)).rank()
        assert rank == 19
        print(f"p=5, s={parameter}: multiplication rank {rank}")


def square_order_two():
    matrix = norm_matrix(5, 4)
    basis = integral_kernel(matrix)
    assert basis.rows == 6
    image = products(basis, 5, 4)
    first = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 17, 18, 19)
    second = (0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15, 16, 18, 19)
    common = 2 * 6**10 * s**19 * (4*s - 1)
    factors = (s*s + 24*s + 16, (s + 4) * (3*s + 4))
    for columns, remaining in zip((first, second), factors):
        determinant = factor(image[:, list(columns)].det(method="domain-ge"))
        assert factor(determinant - common * remaining) == 0
        print(f"base-five integral minor: {determinant}")
    assert resultant(*factors, s) == 2**13


def square_order_three():
    flex_quadrics = list(quadrics)
    flex_quadrics[1] = {term: coefficient for term, coefficient in quadrics[1].items() if term != (0, 0, 2)}
    basis = integral_kernel(norm_matrix(5, 4, flex_quadrics))
    assert basis.rows == 6
    image = products(basis, 5, 4)
    first = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16, 18, 19)
    second = (0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15, 16, 18, 19)
    common = 2**16 * 3**12 * s**26 * (27*s - 4)
    for columns, remaining in ((first, 2 * (3*s + 4)), (second, s + 4)):
        determinant = factor(image[:, list(columns)].det(method="domain-ge"))
        assert factor(determinant - common * remaining) == 0
        print(f"order-three integral minor: {determinant}")
    assert resultant(3*s + 4, s + 4, s) == 8

    horizontal_quadrics = (
        {(0, 1, 1): 2},
        {(0, 2, 0): 1, (1, 0, 1): 2},
        {(1, 1, 0): 2, (0, 0, 2): -1},
        {(2, 0, 0): 1},
    )
    basis = integral_kernel(norm_matrix(5, 4, horizontal_quadrics))
    assert basis.rows == 6
    image = products(basis, 5, 4)
    columns = (0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 13, 14, 16, 17, 18, 19)
    determinant = image[:, list(columns)].det(method="domain-ge")
    assert determinant == 2**14 * 3**6
    print(f"horizontal-flex integral minor: {determinant}")


if __name__ == "__main__":
    transition_endpoint()
    square_order_two()
    square_order_three()
