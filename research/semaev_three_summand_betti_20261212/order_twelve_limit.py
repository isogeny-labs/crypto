"""Verify the nonscalar formal limit in residue two at doubled order twelve."""

from sympy import Matrix, eye, factor, symbols


def main():
    h = symbols("h")
    ab = (h-4)*(h-2)
    smaller = h*h-6*h+12
    larger = h*h-4*h+8
    abscissae = (None, 0, 4*ab*smaller*larger, 8*h*ab*smaller, 16*ab*larger,
                 2*h*ab*smaller*larger, -32*(h-2)*smaller)

    def x(i):
        return abscissae[min(i % 12, -i % 12)]

    center = x(5)
    matrix = eye(2)
    for i in range(12):
        if i in (5, 7):
            # Divide by the simple pole so that the upper right entry is -1.
            step = Matrix([[0, -1], [0, 0]])
        else:
            if i == 0:
                q = 1
            elif i in (1, 11):
                q = 0
            elif x(2*i) is None:
                q = x(i)/(x(i)-center)
            else:
                q = x(i)*(x(2*i)-center)/(x(2*i)*(x(i)-center))
            step = Matrix([[-1, -q], [1, 0]])
        matrix = (step * matrix).applyfunc(factor)
    assert matrix == Matrix([[1, 1], [-1, -1]])
    print("order 12, residue 2: normalized leading product [[1, 1], [-1, -1]]")


if __name__ == "__main__":
    main()
