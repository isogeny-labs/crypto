"""Exact equations and witness checks for synthetic quadratic-extension charts."""
from dataclasses import dataclass

from sympy import Poly, isprime, symbols
from sympy.polys.domains import GF
from sympy.polys.rings import ring


@dataclass(frozen=True)
class Curve:
    p: int
    nu: int
    family: str
    genus: int
    shift: int

    def add(self, a, b):
        p = self.p
        return (a+b) % p + p*((a//p+b//p) % p)

    def neg(self, a):
        p = self.p
        return (-a) % p + p*(-(a//p) % p)

    def mul(self, a, b):
        p = self.p
        au, ar = divmod(a,p)
        bu, br = divmod(b,p)
        return (ar*br+self.nu*au*bu) % p + p*((ar*bu+au*br) % p)

    def power(self, a, n):
        value = 1
        for bit in bin(n)[2:]:
            value = self.mul(value,value)
            if bit == '1':
                value = self.mul(value,a)
        return value

    def inv(self, a):
        if not a:
            raise ValueError("zero has no inverse")
        return self.power(a,self.p*self.p-2)

    def total(self, terms):
        result = 0
        for term in terms:
            result = self.add(result,term)
        return result

    def curve_poly(self):
        if self.family == "quartic":
            return [self.shift,1,0,0,1]
        return [self.shift,1]+[0]*(2*self.genus-1)+[1]

    def ordinate_poly(self, x):
        value = self.eval(self.curve_poly(),x)
        if self.family == "quartic":
            return [value,1,0,1]
        return [self.neg(value),0,1]

    def eval(self, coefficients, x):
        value = 0
        for coefficient in reversed(coefficients):
            value = self.add(self.mul(value,x),coefficient)
        return value

    def polynomial_product(self, a, b):
        product = [0]*(len(a)+len(b)-1)
        for i,x in enumerate(a):
            for j,y in enumerate(b):
                product[i+j] = self.add(product[i+j],self.mul(x,y))
        return product

    def divrem(self, dividend, divisor):
        remainder = dividend[:]
        while remainder and not remainder[-1]:
            remainder.pop()
        divisor = divisor[:]
        while divisor and not divisor[-1]:
            divisor.pop()
        if not divisor:
            raise ZeroDivisionError
        quotient = [0]*max(0,len(remainder)-len(divisor)+1)
        inv = self.inv(divisor[-1])
        while len(remainder) >= len(divisor):
            offset = len(remainder)-len(divisor)
            scale = self.mul(remainder[-1],inv)
            quotient[offset] = scale
            for i,b in enumerate(divisor):
                remainder[i+offset] = self.add(remainder[i+offset],self.neg(self.mul(scale,b)))
            while remainder and not remainder[-1]:
                remainder.pop()
        return quotient,remainder

    def gcd(self, a, b):
        while any(b):
            _,r = self.divrem(a,b)
            a,b = b,r
        while a and not a[-1]:
            a.pop()
        if not a:
            return []
        inv = self.inv(a[-1])
        return [self.mul(inv,x) for x in a]

    def derivative(self, f):
        return [self.mul(i % self.p,v) for i,v in enumerate(f) if i]

    def validate(self):
        if not 5 <= self.p <= 65521 or not isprime(self.p) or not 0 < self.nu < self.p or pow(self.nu,(self.p-1)//2,self.p) != self.p-1:
            raise ValueError("expected prime in range 5–65521 and quadratic nonsquare")
        if self.genus not in (2,3,4) or self.family not in ("quartic","hyperelliptic"):
            raise ValueError("unsupported curve")
        if self.family == "quartic" and self.genus != 3:
            raise ValueError("a plane quartic has genus three")
        if not 0 <= self.shift < self.p*self.p:
            raise ValueError("shift outside the field")
        f = self.curve_poly()
        if self.family == "quartic":
            f = [self.mul(27 % self.p,c) for c in self.polynomial_product(f,f)]
            f[0] = self.add(f[0],4)
        if self.gcd(f,self.derivative(f)) != [1]:
            raise ValueError("singular model")

    def basis(self):
        if self.family == "quartic":
            return [(0,0),(1,0),(0,1),(2,0),(1,1),(0,2),(3,0)]
        g = self.genus
        return sorted([(i,j) for j in (0,1) for i in range(3*g//2+1)
                       if 2*i+(2*g+1)*j <= 3*g],
                      key=lambda term: 2*term[0]+(2*g+1)*term[1])

    def evaluations(self, point):
        x,y = point
        return [self.mul(self.power(x,i),self.power(y,j)) for i,j in self.basis()]

    def noncollinear(self, target):
        if self.family != "quartic":
            return True
        a,b,c = target
        x,y = (self.add(b[i],self.neg(a[i])) for i in (0,1))
        z,w = (self.add(c[i],self.neg(a[i])) for i in (0,1))
        return self.mul(x,w) != self.mul(y,z)


def affine_chart(curve,target):
    curve.validate()
    if len(target) != curve.genus or len({x for x,_ in target}) != curve.genus:
        raise ValueError("auxiliary support needs distinct abscissae")
    for x,y in target:
        if not (0 <= x < curve.p**2 and 0 <= y < curve.p**2) or curve.eval(curve.ordinate_poly(x),y):
            raise ValueError("auxiliary point off curve")
    if not curve.noncollinear(target):
        raise ValueError("special auxiliary divisor")
    k = curve
    rows = [k.evaluations(P) for P in target]
    width = len(rows[0])
    pivots = []
    for column in range(width-1):
        offset = len(pivots)
        candidate = next((r for r in range(offset,len(rows)) if rows[r][column]),None)
        if candidate is None:
            continue
        rows[offset],rows[candidate] = rows[candidate],rows[offset]
        inverse = k.inv(rows[offset][column])
        rows[offset] = [k.mul(inverse,c) for c in rows[offset]]
        for i,row in enumerate(rows):
            if i != offset:
                scale = k.neg(row[column])
                rows[i] = [k.add(a,k.mul(scale,b)) for a,b in zip(row,rows[offset])]
        pivots.append(column)
    if len(pivots) != k.genus:
        raise ValueError("degenerate auxiliary evaluation")
    origin = [0]*(width-1)+[1]
    for row,pivot in zip(rows,pivots):
        origin[pivot] = k.neg(row[-1])
    directions = []
    for free in range(width-1):
        if free in pivots:
            continue
        direction = [0]*width
        direction[free] = 1
        for row,pivot in zip(rows,pivots):
            direction[pivot] = k.neg(row[free])
        directions.append(direction)
    return origin,directions


def symbolic_equations(k,target,chart):
    origin,directions = chart
    R = ring([f't{i}' for i in range(2*k.genus)]+['X'], GF(k.p), order='grevlex')[0]
    *variables,X = R.gens
    zero = (R.zero,R.zero)
    one = (R.one,R.zero)
    nu = k.nu
    p = k.p

    def add(a,b):
        return a[0]+b[0],a[1]+b[1]

    def neg(a):
        return -a[0],-a[1]

    def mul(a,b):
        return a[0]*b[0]+nu*a[1]*b[1], a[0]*b[1]+a[1]*b[0]

    def literal(a):
        return R(a%p),R(a//p)

    def total(seq):
        out = zero
        for term in seq:
            out = add(out,term)
        return out

    coords = list(zip(variables[::2],variables[1::2]))
    ordinates = [zero]*3
    for j,(i,d) in enumerate(k.basis()):
        coefficient = add(literal(origin[j]),total(mul(literal(v[j]),z) for v,z in zip(directions,coords)))
        ordinates[d] = add(ordinates[d],(coefficient[0]*X**i,coefficient[1]*X**i))
    a,b,c = ordinates
    f = total(mul(literal(v),(X**i,R.zero)) for i,v in enumerate(k.curve_poly()))
    if k.family == 'quartic':
        cf,bf = mul(c,f),mul(b,f)
        a_c = add(a,neg(c))
        b_cf = add(b,cf)
        norm = total((mul(a,mul(a_c,a_c)),mul(cf,mul(b_cf,c)),neg(mul(bf,mul(b,b))),
                      mul(bf,mul(a_c,c)),mul(cf,mul(b,a_c)),mul(a,mul(b_cf,b))))
    else:
        norm = add(mul(a,a),neg(mul(f,mul(b,b))))

    W = []
    for degree in range(3*k.genus+1):
        W.append(tuple(R.from_dict({exps[:-1]+(0,):coeff for exps,coeff in side.items()
                                   if exps[-1] == degree}) for side in norm))
    for x,_ in target:
        quotient = [zero]*(len(W)-1)
        for i in range(len(quotient)-1,-1,-1):
            step = mul(literal(x),quotient[i+1]) if i+1<len(quotient) else zero
            quotient[i] = add(W[i+1],step)
        if add(W[0],mul(literal(x),quotient[0])) != zero:
            raise ArithmeticError("auxiliary divisor does not divide symbolic norm")
        W = quotient
    if W[-1] not in (one,neg(one)):
        raise ArithmeticError("unexpected leading coefficient")
    return R,variables,[imag for _,imag in W[:-1]]


def numeric_function(k,chart,parameters):
    origin,directions = chart
    coords = [a+k.p*b for a,b in zip(parameters[::2],parameters[1::2])]
    return [k.total([a]+[k.mul(direction[i],c) for direction,c in zip(directions,coords)])
            for i,a in enumerate(origin)]


def section_ordinates(k,h,x):
    ordinates = [0,0,0]
    for (i,j),c in zip(k.basis(),h):
        ordinates[j] = k.add(ordinates[j],k.mul(c,k.power(x,i)))
    return ordinates


def fibre_norm(k,h,x):
    """Compute the determinant of multiplication by the section in the fibre."""
    fibre = k.ordinate_poly(x)
    size = len(fibre)-1
    column = section_ordinates(k,h,x)[:size]
    columns = [column]
    for _ in range(1,size):
        # Multiply by Y and replace Y**size using the monic fibre equation.
        top = k.neg(column[-1])
        column = [k.add(a,k.mul(top,b)) for a,b in zip([0]+column[:-1],fibre)]
        columns.append(column)

    determinant = 1
    for i in range(size):
        pivot = next((j for j in range(i,size) if columns[j][i]),None)
        if pivot is None:
            return 0
        if pivot != i:
            columns[i],columns[pivot] = columns[pivot],columns[i]
            determinant = k.neg(determinant)
        diagonal = columns[i][i]
        determinant = k.mul(determinant,diagonal)
        if i == size-1:
            break
        inverse = k.inv(diagonal)
        for j in range(i+1,size):
            scale = k.mul(k.neg(columns[j][i]),inverse)
            for row in range(i+1,size):
                columns[j][row] = k.add(columns[j][row],k.mul(scale,columns[i][row]))
    return determinant


def evaluated_norm(k,h):
    length = 3*k.genus+1
    rows = [[k.power(a,j) for j in range(length)]+[fibre_norm(k,h,a)]
            for a in range(length)]
    for i in range(length):
        pivot = next(j for j in range(i,length) if rows[j][i])
        rows[i],rows[pivot] = rows[pivot],rows[i]
        scale = k.inv(rows[i][i])
        rows[i] = [k.mul(v,scale) for v in rows[i]]
        for j,row in enumerate(rows):
            if j != i and row[i]:
                c = k.neg(row[i])
                rows[j] = [k.add(a,k.mul(c,b)) for a,b in zip(row,rows[i])]
    return [row[-1] for row in rows]


def verified_places(k,target,chart,parameters):
    h = numeric_function(k,chart,parameters)
    if any(k.total(k.mul(a,b) for a,b in zip(h,k.evaluations(P))) for P in target):
        raise ArithmeticError("auxiliary incidence failed")
    W = evaluated_norm(k,h)
    for x,_ in target:
        W,remainder = k.divrem(W,[k.neg(x),1])
        if remainder:
            raise ArithmeticError("target projection failed to divide numerical norm")
    if len(W) != 2*k.genus+1 or any(c >= k.p for c in W):
        raise ArithmeticError("candidate did not solve the chart")
    t = symbols("t")
    factors = Poly.from_list(list(reversed(W)),t,modulus=k.p).factor_list()[1]
    if len(factors) != 2*k.genus or any(poly.degree()!=1 or exponent!=1 for poly,exponent in factors):
        return None
    roots = sorted(int(-poly.nth(0)) % k.p for poly,_ in factors)
    if set(roots) & {x for x,_ in target}:
        return None
    points = []
    for x in roots:
        coeffs = section_ordinates(k,h,x)
        gcd = k.gcd(k.ordinate_poly(x),coeffs)
        if len(gcd)!=2:
            return None
        y = k.neg(gcd[0])
        if k.eval(k.ordinate_poly(x),y) or k.total(k.mul(a,b) for a,b in zip(h,k.evaluations((x,y)))):
            raise ArithmeticError("recovered place failed the original incidence checks")
        if not k.eval(k.derivative(k.ordinate_poly(x)),y):
            return None
        points.append((x,y))
    # There are g + 2g distinct verified zeros and exactly one pole of order 3g.
    return tuple(points)
