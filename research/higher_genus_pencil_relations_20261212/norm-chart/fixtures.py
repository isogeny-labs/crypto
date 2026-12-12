"""Build synthetic inputs and an independent rational-subset reference."""
from collections import defaultdict
from dataclasses import asdict
from itertools import combinations
from random import Random

from norm_chart import Curve, evaluated_norm


def selected_curve(family, genus, p):
    nu = next(a for a in range(2,p) if pow(a,(p-1)//2,p)==p-1)
    for a in range(1,p):
        c = Curve(p,nu,family,genus,a*p)
        try:
            c.validate()
        except ValueError:
            continue
        if family != "quartic" or c.add(4,c.mul(27 % p,c.mul(c.shift,c.shift))):
            return c
    raise ValueError("no eligible synthetic model")


def rational_points(c):
    roots = defaultdict(list)
    for y in range(c.p**2):
        if c.family == "quartic":
            value = c.add(c.power(y,3),y)
        else:
            value = c.mul(y,y)
        roots[value].append(y)
    for x in range(c.p**2):
        for y in roots[c.neg(c.ordinate_poly(x)[0])]:
            yield x,y


def normalized_function(c, points):
    rows = [c.evaluations(point) for point in points]
    width = len(rows[0])
    pivots = []
    for column in range(width-1):
        at = len(pivots)
        found = next((i for i in range(at,len(rows)) if rows[i][column]),None)
        if found is None:
            return None
        rows[at],rows[found] = rows[found],rows[at]
        inverse = c.inv(rows[at][column])
        rows[at] = [c.mul(inverse,v) for v in rows[at]]
        for i,row in enumerate(rows):
            if i != at and row[column]:
                scale = c.neg(row[column])
                rows[i] = [c.add(a,c.mul(scale,b)) for a,b in zip(row,rows[at])]
        pivots.append(column)
    if any(row[-1] for row in rows[len(pivots):]):
        return None
    return [c.neg(row[-1]) for row in rows[:width-1]]+[1]


def unramified(c, point):
    x,y = point
    return c.eval(c.derivative(c.ordinate_poly(x)),y)!=0


def plant(c, points):
    by_x = defaultdict(list)
    for x,y in points:
        if x < c.p and unramified(c,(x,y)):
            by_x[x].append(y)
    d = 2*c.genus
    if len(by_x)<d:
        raise ValueError("insufficient distinct abscissae")
    rng = Random(814022 + 101*c.p+c.genus)
    for _ in range(5000):
        planted = tuple(sorted((x,rng.choice(by_x[x])) for x in rng.sample(list(by_x),d)))
        f = normalized_function(c,planted)
        if f is None:
            continue
        residual = evaluated_norm(c,f)
        for x,_ in planted:
            residual,remainder = c.divrem(residual,[c.neg(x),1])
            if remainder:
                raise ArithmeticError("planted incidence failed")
        if any(not c.eval(residual,x) for x,_ in planted):
            continue
        divisor = tuple(P for P in points if not c.eval(residual,P[0]) and
                        not c.total(c.mul(a,b) for a,b in zip(f,c.evaluations(P))))
        if len(divisor)==c.genus and len({x for x,_ in divisor})==c.genus and c.noncollinear(divisor):
            return divisor,planted
    raise ArithmeticError("fixed synthetic preparation budget exhausted")


def independent_target(c, points):
    outside = [point for point in points if point[0]>=c.p]
    return next(row for row in combinations(outside,c.genus)
                if len({x for x,_ in row})==c.genus and c.noncollinear(row))


def reference(c,target,points):
    fact = [point for point in points if point[0]<c.p and
            point[0] not in {x for x,_ in target} and unramified(c,point)]
    tested = 0
    solutions = set()
    for subset in combinations(fact,2*c.genus):
        if len({x for x,_ in subset})!=2*c.genus:
            continue
        tested += 1
        f = normalized_function(c,target+subset)
        if f is not None:
            assert all(not c.total(c.mul(a,b) for a,b in zip(f,c.evaluations(P))) for P in target+subset)
            solutions.add(tuple(sorted(subset)))
    return tested,sorted(solutions)


def coordinates(curve,target):
    return {"curve":asdict(curve),"auxiliary_divisor":target}


QUARTIC_SMALL = [
    (Curve(13,2,"quartic",3,13),((13,82),(14,113),(16,99))),
    (Curve(17,3,"quartic",3,34),((17,93),(18,24),(19,26))),
    (Curve(17,3,"quartic",3,34),((145,67),(227,255),(240,186))),
]


def small_hyper():
    for genus,p in ((2,11),(3,17),(4,19)):
        c = selected_curve("hyperelliptic",genus,p)
        points = list(rational_points(c))
        target,witness = plant(c,points)
        yield c,target,witness,points
        yield c,independent_target(c,points),None,points
