"""Synthetic checks of descended factor-curve tangent rank and quartic norms."""
from collections import defaultdict
from itertools import combinations

from sympy import Poly, resultant, symbols

from verify_closed_places import QuadraticField, rref


def rank_over_quadratic(rows, k):
    reduced = [list(row) for row in rows]
    pivots = []
    for j in range(len(reduced[0])):
        pivot = next((i for i in range(len(pivots),len(reduced)) if reduced[i][j]),None)
        if pivot is None:
            continue
        i = len(pivots)
        reduced[i],reduced[pivot] = reduced[pivot],reduced[i]
        inverse = k.inv(reduced[i][j])
        reduced[i] = [k.mul[inverse][a] for a in reduced[i]]
        for r,row in enumerate(reduced):
            if r != i and row[j]:
                scale = k.neg[row[j]]
                reduced[r] = [k.add(a,k.mul[scale][b]) for a,b in zip(row,reduced[i])]
        pivots.append(j)
    return reduced,pivots


def panel(p):
    k = QuadraticField(p)
    x,u = symbols("x u")
    cubic_image = x**4+x+u
    condition = Poly(resultant(4*x**3+1,4+27*cubic_image**2,x),u)
    coeffs = [int(condition.nth(i)) % p for i in range(condition.degree()+1)]
    s = next(a*p for a in range(1,p)
             if k.eval(coeffs,a*p) and k.add(4 % p,k.mul[27 % p][k.squares[a*p]]))
    assert k.conjugate[s] == k.neg[s]
    cubic_roots = defaultdict(list)
    for y in range(p*p):
        cubic_roots[k.add(k.mul[y][k.squares[y]],y)].append(y)

    quartic_open = []
    tangent_rows = []
    all_points = []
    for a in range(p*p):
        rhs = k.neg[k.add(k.add(k.squares[k.squares[a]],a),s)]
        for y in cubic_roots[rhs]:
            all_points.append((a,y))
            if a >= p:
                continue
            denominator = k.add(k.mul[3][k.squares[y]],1)
            assert denominator
            quartic_open.append((a,y))
            coeff = [k.mul[k.inv(denominator)][v] for v in (1,a,y)]
            tangent_rows.append([value for v in coeff for value in (v % p,v//p)])
    quartic_rank = len(rref(tangent_rows,p,6)[1])
    print(f"F{p} quartic: {len(quartic_open)} factor points, tangent rank {quartic_rank}/6")

    hypo_ranks = []
    for g in (2,3,4):
        f = x**(2*g+1)+x+u
        condition = Poly(resultant(f,f.diff(x),x),u)
        coeffs = [int(condition.nth(i)) % p for i in range(condition.degree()+1)]
        shift = next(a*p for a in range(1,p) if k.eval(coeffs,a*p))
        rows = []
        for a in range(p):
            value = k.add((pow(a,2*g+1,p)+a) % p,shift)
            assert value
            for y in k.roots[value]:
                values = [k.mul[pow(a,i,p)][k.inv(y)] for i in range(g)]
                rows.append([value for v in values for value in (v % p,v//p)])
        current = len(rref(rows,p,2*g)[1])
        hypo_ranks.append(current)
        print(f"F{p} hyperelliptic genus {g}: {len(rows)} factor points, tangent rank {current}/{2*g}")
    return k,s,quartic_open,all_points,[quartic_rank,*hypo_ranks]


def function_terms(k, point):
    x,y = point
    x2 = k.squares[x]
    return [1,x,y,x2,k.mul[x][y],k.squares[y],k.mul[x][x2]]


def det3(k,matrix):
    a,b,c = matrix[0]
    d,e,f = matrix[1]
    g,h,i = matrix[2]
    positives = [k.mul[k.mul[a][e]][i],k.mul[k.mul[b][f]][g],k.mul[k.mul[c][d]][h]]
    negatives = [k.mul[k.mul[c][e]][g],k.mul[k.mul[b][d]][i],k.mul[k.mul[a][f]][h]]
    value = 0
    for z in positives+[k.neg[t] for t in negatives]:
        value = k.add(value,z)
    return value


def norm_value(k, shift, h, x):
    x2 = k.squares[x]
    a = k.dot((h[0],h[1],h[3],h[6]),(1,x,x2,k.mul[x][x2]))
    b = k.add(h[2],k.mul[h[4]][x])
    c = h[5]
    f = k.add(k.add(k.squares[x2],x),shift)
    return det3(k,((a,k.neg[k.mul[c][f]],k.neg[k.mul[b][f]]),
                   (b,k.add(a,k.neg[c]),k.add(k.neg[b],k.neg[k.mul[c][f]])),
                   (c,b,k.add(a,k.neg[c]))))


def interpolate(k, points):
    matrix = []
    for x,value in points:
        powers = [1]
        for _ in points[1:]:
            powers.append(k.mul[powers[-1]][x])
        matrix.append(powers+[value])
    reduced,pivots = rank_over_quadratic(matrix,k)
    assert pivots == list(range(len(points)))
    return [row[-1] for row in reduced]


def remove_roots(k, polynomial, roots):
    residual = polynomial[:]
    for root in roots:
        quotient = [0]*(len(residual)-1)
        for j in range(len(quotient)-1,-1,-1):
            top = k.mul[root][quotient[j+1]] if j+1 < len(quotient) else 0
            quotient[j] = k.add(residual[j+1],top)
        assert k.add(residual[0],k.mul[root][quotient[0]]) == 0
        residual = quotient
    return residual


def inversion_jacobian_rank(k, shift, h, target_places):
    rows,pivots = rank_over_quadratic([function_terms(k,P)[:6] for P in target_places],k)
    assert len(pivots) == 3
    columns = []
    for free in range(6):
        if free in pivots:
            continue
        direction = [0]*7
        direction[free] = 1
        for row,pivot in zip(rows,pivots):
            direction[pivot] = k.neg[row[free]]
        for scalar in (1,k.p):
            evaluations = []
            for t in (1,-1,2,-2):
                step = k.mul[t % k.p][scalar]
                trial = [k.add(a,k.mul[step][b]) for a,b in zip(h,direction)]
                norm = interpolate(k,[(a,norm_value(k,shift,trial,a)) for a in range(10)])
                quotient = remove_roots(k,norm,[a for a,_ in target_places])
                evaluations.append([c//k.p for c in quotient[:-1]])
            # Along a line each equation is cubic, so this is exactly its
            # coefficient of t, with no finite-difference approximation.
            columns.append([(8*(a-b)-(c-d))*pow(12,-1,k.p) % k.p
                            for a,b,c,d in zip(*evaluations)])
    return len(rref(columns,k.p,6)[1])


def quartic_norm_witness(k, shift, factor_points, all_points):
    one_per_x = dict(factor_points)
    for selected in combinations(sorted(one_per_x.items()),6):
        reduced,pivots = rank_over_quadratic([function_terms(k,P) for P in selected],k)
        if pivots != list(range(6)):
            continue
        h = [k.neg[row[6]] for row in reduced]+[1]
        assert all(k.dot(h,function_terms(k,P)) == 0 for P in selected)
        values = [(a,norm_value(k,shift,h,a)) for a in range(10)]
        norm = interpolate(k,values)
        assert norm[-1] == 1
        assert k.eval(norm,10) == norm_value(k,shift,h,10)
        residual = remove_roots(k,norm,[a for a,_ in selected])
        chosen = {a for a,_ in selected}
        if any(not k.eval(residual,a) for a in chosen):
            continue
        leftover = [(a,y) for a,y in all_points
                    if not k.eval(residual,a) and not k.dot(h,function_terms(k,(a,y)))]
        if len(leftover) != 3 or len({a for a,_ in leftover}) != 3:
            continue
        assert remove_roots(k,residual,[a for a,_ in leftover]) == [1]
        a,b,c = leftover
        left = k.mul[k.add(b[0],k.neg[a[0]])][k.add(c[1],k.neg[a[1]])]
        right = k.mul[k.add(c[0],k.neg[a[0]])][k.add(b[1],k.neg[a[1]])]
        if left == right:
            continue
        W = remove_roots(k,norm,[a for a,_ in leftover])
        assert len(W) == 7 and W[-1] == 1 and all(v < k.p for v in W)
        assert remove_roots(k,W,chosen) == [1]
        rank = inversion_jacobian_rank(k,shift,h,leftover)
        if rank != 6:
            continue
        perturbed = h[:]
        perturbed[0] = k.add(perturbed[0],1)
        assert all(k.dot(perturbed,function_terms(k,P)) != 0 for P in leftover)
        print(f"F{k.p}: six distinct factor points, monic residual norm {W}, "
              f"three checked noncollinear target places and inversion Jacobian rank {rank}/6")
        return tuple(leftover), tuple(selected)
    raise AssertionError("No split-residual chart witness found")


if __name__ == "__main__":
    maxima = [0]*4
    witness = None
    for p in (11,13,17,19):
        k,s,factors,points,ranks = panel(p)
        maxima = [max(a,b) for a,b in zip(maxima,ranks)]
        if p == 17:
            witness = (k,s,factors,points)
    assert maxima == [6,4,6,8]
    quartic_norm_witness(*witness)
