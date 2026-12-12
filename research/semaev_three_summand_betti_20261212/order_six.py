"""Certify the nonscalar repeated-eigenvalue product for doubled order six."""

from sympy.polys.rings import ring
from sympy.polys.domains import ZZ

R, c, u = ring("c,u", ZZ)
zero, one = R.zero, R.one
b = c * (c + 1)
b2, b4, b6 = (1-c)**2 - 4*b, -(1-c)*b, b*b
G = 4*u**3 + b2*u*u + 2*b4*u + b6
K = -c**3

# Pairs represent a + bY with Y² = G(u).
def pair(a,b=zero): return a,b

def add(a,b): return a[0]+b[0],a[1]+b[1]
def neg(a): return -a[0],-a[1]
def sub(a,b): return add(a,neg(b))
def sc(a,b): return a[0]*b,a[1]*b
def mul(a,b): return a[0]*b[0]+a[1]*b[1]*G,a[0]*b[1]+a[1]*b[0]
def pow2(a):return mul(a,a)
def pow3(a):return mul(pow2(a),a)
def pow4(a):return pow2(pow2(a))

def shifted(by):
    """The abscissa numerator and denominator after translation by by*[2]alpha."""
    if not by:return pair(u),pair(one)
    yp=by * b*c
    dx=u-b
    # x(B+/-2alpha)=(Y_B∓Y_{2alpha})²/(4 dx²)-b2/4-u-b.
    return pair(G+yp*yp-(b2+4*u+4*b)*dx*dx,-2*yp), pair(4*dx*dx)

def torsion_translate(xn,xd):
    d=sub(xn,sc(xd,c));return add(sc(d,c),sc(xd,K)),d

def simple_q(xn,xd):
    """Return the numerator and denominator of q1 in the Tate coordinate."""
    x2=pow2(xn); d2=pow2(xd); d3=mul(d2,xd); d4=pow2(d2)
    f=add(sub(sub(pow4(xn),sc(mul(x2,d2),b4)),sc(mul(xn,d3),2*b6)),sc(d4,b**3))
    fc=pow2(add(sub(x2,sc(mul(xn,xd),2*c)),sc(d2,b*c)))
    return mul(fc,xn),mul(f,sub(xn,sc(xd,c)))



def compose(left, right):
    return tuple(tuple(add(mul(left[i][0], right[0][j]), mul(left[i][1], right[1][j])) for j in range(2)) for i in range(2))


def main():
    original, plus, minus = [shifted(k) for k in (0, 1, -1)]
    cycle = (original, torsion_translate(*plus), minus, torsion_translate(*original), plus, torsion_translate(*minus))
    product = ((pair(one), pair(zero)), (pair(zero), pair(one)))
    for abscissa in cycle:
        numerator, denominator = simple_q(*abscissa)
        matrix = ((neg(denominator), neg(numerator)), (denominator, pair(zero)))
        product = compose(matrix, product)
    (a00, a01), (a10, a11) = product
    discriminant = add(pow2(sub(a00, a11)), sc(mul(a01, a10), 4))
    assert not any(discriminant)
    even_off_diagonal = a01[0]
    assert even_off_diagonal.degree(u) == 50
    leading = sum(coefficient*c**i for (i, j), coefficient in even_off_diagonal.items() if j == 50)
    assert leading == -2**40*c**49*(c + 1)**12
    print("discriminant zero; off-diagonal leading coefficient", leading)


if __name__ == "__main__":
    main()
