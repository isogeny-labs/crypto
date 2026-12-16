"""Complete coefficient-space inversion on two synthetic quadratic fields."""
from itertools import combinations, product

import numpy as np

from verify_extension_factor_curve import (
    function_terms,
    interpolate,
    inversion_jacobian_rank,
    norm_value,
    panel,
    quartic_norm_witness,
    rank_over_quadratic,
    remove_roots,
)


def chart(target, k):
    matrix,pivots = rank_over_quadratic([function_terms(k,P) for P in target],k)
    assert len(pivots) == 3 and all(j < 6 for j in pivots)
    origin = [0]*6+[1]
    for row,pivot in zip(matrix,pivots):
        origin[pivot] = k.neg[row[6]]
    basis = []
    for free in range(6):
        if free in pivots:
            continue
        direction = [0]*7
        direction[free] = 1
        for row,pivot in zip(matrix,pivots):
            direction[pivot] = k.neg[row[free]]
        basis.append(direction)
    return origin,basis


def noncollinear(target, k):
    a,b,c = target
    left = k.mul[k.add(b[0],k.neg[a[0]])][k.add(c[1],k.neg[a[1]])]
    right = k.mul[k.add(c[0],k.neg[a[0]])][k.add(b[1],k.neg[a[1]])]
    return left != right


def chart_probe(k, shift, x, f):
    x2 = k.squares[x]
    a = k.dot((f[0],f[1],f[3],f[6]),(1,x,x2,k.mul[x][x2]))
    b = k.add(f[2],k.mul[f[4]][x])
    c = f[5]
    return a,b,c


def collect_coefficients(k, shift, target, origin, basis):
    p = k.p
    size = p*p
    multiplication = np.array(k.mul,dtype=np.int16)
    addition = np.array([[k.add(i,j) for j in range(size)] for i in range(size)],dtype=np.int16)
    negation = np.array(k.neg,dtype=np.int16)
    grid_b,grid_c = np.indices((size,size),dtype=np.int16).reshape(2,-1)
    target_x = [x for x,_ in target]
    probes = [a for a in range(p) if a not in target_x][:6]
    assert len(probes) == 6
    precomputed = []
    for x in probes:
        u_value = 1
        for root in target_x:
            u_value = k.mul[u_value][k.add(x,k.neg[root])]
        assert u_value
        x2 = x*x % p
        cubic_const = k.add((x2*x2+x) % p,shift)
        coeff = np.array([chart_probe(k,shift,x,direction) for direction in basis])
        contributions = multiplication[np.arange(size)[:,None,None],coeff[None,:,:]]
        precomputed.append((np.array(chart_probe(k,shift,x,origin)),
                            contributions,cubic_const,k.inv(u_value)))

    def eval_norm(a,b,c,f):
        fc = multiplication[c,f]
        fb = multiplication[b,f]
        a_minus_c = addition[a,negation[c]]
        b_plus_fc = addition[b,fc]
        # Determinant of multiplication by a+b*y+c*y^2.
        pos1 = multiplication[multiplication[a,a_minus_c],a_minus_c]
        pos2 = multiplication[multiplication[fc,b_plus_fc],c]
        pos3 = negation[multiplication[fb,multiplication[b,b]]]
        neg1 = multiplication[multiplication[fb,a_minus_c],c]
        pos4 = multiplication[multiplication[fc,b],a_minus_c]
        pos5 = multiplication[multiplication[a,b_plus_fc],b]
        plus = addition[addition[pos1,pos2],addition[pos3,pos4]]
        return addition[plus,addition[neg1,pos5]]

    matches = []
    counts = [0]*len(precomputed)
    for first in range(size):
        b,c = grid_b,grid_c
        for i,(constant,contributions,f,divisor) in enumerate(precomputed):
            abc = addition[addition[constant,contributions[first,0]],
                           addition[contributions[b,1],contributions[c,2]]]
            value = multiplication[eval_norm(*abc.T,f),divisor]
            keep = value < p
            b,c = b[keep],c[keep]
            counts[i] += len(b)
            if not len(b):
                break
        matches.extend((first,int(j),int(l)) for j,l in zip(b,c))
    return matches,counts


def function_from_coordinates(k, origin, basis, parameters):
    coeffs = origin[:]
    for direction,u in zip(basis,parameters):
        coeffs = [k.add(a,k.mul[u][b]) for a,b in zip(coeffs,direction)]
    return coeffs


def accepted_places(k, shift, target, function, factor_points):
    norm = interpolate(k,[(x,norm_value(k,shift,function,x)) for x in range(10)])
    assert norm[-1] == 1 and k.eval(norm,10) == norm_value(k,shift,function,10)
    assert all(not k.dot(function,function_terms(k,P)) for P in target)
    W = remove_roots(k,norm,[x for x,_ in target])
    assert all(c < k.p for c in W) and len(W) == 7 and W[-1] == 1
    roots = {a for a in range(k.p) if k.eval(W,a) == 0}
    if len(roots) != 6:
        return "residual not distinctly split",None
    if roots & {x for x,_ in target}:
        return "overlaps auxiliary support",None
    points = tuple(sorted(P for P in factor_points if P[0] in roots
                          and not k.dot(function,function_terms(k,P))))
    assert len(points) == 6 and len({x for x,_ in points}) == 6
    return "accepted",points


def independently_enumerate(k, target, factor_points):
    remaining = [P for P in factor_points if P[0] not in {x for x,_ in target}]
    basis_rows = [function_terms(k,P) for P in target]
    values = set()
    eligible = 0
    for subset in combinations(remaining,6):
        if len({x for x,_ in subset}) != 6:
            continue
        eligible += 1
        rows,pivots = rank_over_quadratic(basis_rows+[function_terms(k,P) for P in subset],k)
        if pivots == list(range(6)):
            function = [k.neg[row[6]] for row in rows[:6]]+[1]
            assert all(not k.dot(function,function_terms(k,P)) for P in (*target,*subset))
            values.add(tuple(sorted(subset)))
    return eligible,values


def replay(k, shift, target, factor_points, title, planted=None):
    assert len(target) == 3 and len({x for x,_ in target}) == 3 and noncollinear(target,k)
    origin,basis = chart(target,k)
    parameters,counts = collect_coefficients(k,shift,target,origin,basis)
    outputs = set()
    drops = {}
    simple = 0
    for coordinates in parameters:
        h = function_from_coordinates(k,origin,basis,coordinates)
        status,points = accepted_places(k,shift,target,h,factor_points)
        if points is None:
            drops[status] = drops.get(status,0)+1
        else:
            outputs.add(points)
            simple += inversion_jacobian_rank(k,shift,h,target) == 6
    cap,reference = independently_enumerate(k,target,factor_points)
    assert outputs == reference
    if planted is not None:
        assert tuple(sorted(planted)) in outputs
    print(f"{title}: D'={target}; coefficient vectors {k.p**6}, probes {counts}, "
          f"rejected residuals {drops}, simple {simple}; "
          f"{len(outputs)} decompositions agree with {cap} independent subsets")


def independent_target(points,k):
    return next(triple for triple in combinations(sorted(P for P in points if P[0] >= k.p),3)
                if len({x for x,_ in triple}) == 3 and noncollinear(triple,k))


if __name__ == "__main__":
    for p in (13,17):
        k,shift,factors,all_points,_ = panel(p)
        target = independent_target(all_points,k)
        replay(k,shift,target,factors,f"F{p} independent coordinates")
        if p == 17:
            target,planted = quartic_norm_witness(k,shift,factors,all_points)
            replay(k,shift,target,factors,"F17 planted control",planted)
