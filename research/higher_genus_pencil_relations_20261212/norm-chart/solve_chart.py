"""Algebraic inversion and exact recovery on the admitted geometric chart."""
import json
from pathlib import Path
from resource import RUSAGE_SELF, getrusage
from subprocess import PIPE, run
from time import perf_counter

from sympy import Poly, factor_list, groebner
from sympy.polys.rings import ring
from sympy.polys.groebnertools import spoly

from norm_chart import Curve, affine_chart, symbolic_equations, verified_places


def reduced_basis(ring_, generators, executable, timeout, rational=False, *, projected=False):
    if projected and not rational:
        raise ValueError("projection requires a rational basis")
    p = int(ring_.domain.mod)
    lines = [f"{p} {ring_.ngens} {len(generators)}"]
    for poly in generators:
        atoms = [str(len(poly))]
        for exponent, coefficient in poly.items():
            atoms.extend([str(int(coefficient) % p), *(str(e) for e in exponent)])
        lines.append(" ".join(atoms))
    started = perf_counter()
    command = [str(executable)]
    if rational:
        command.append("--rational-projected" if projected else "--rational")
    proc = run(command,input="\n".join(lines)+"\n",encoding="utf-8",
               stdout=PIPE,stderr=PIPE,check=True,timeout=timeout)
    records = proc.stdout.splitlines()
    fields = list(map(int,records[0].split()))
    if len(fields) != (18 if projected else 13):
        raise ArithmeticError("unexpected finite-field basis header")
    (count,updates,symbolic_rows,pairs,columns,peak_rss,geometric_count,geometric_updates,
     geometric_rows,geometric_pairs,geometric_columns,frob_products,frob_terms) = fields[:13]
    result = []
    for line in records[1:]:
        terms = list(map(int,line.split()))
        n = terms.pop(0)
        stride = ring_.ngens+1
        if len(terms)!=n*stride:
            raise ArithmeticError("incomplete finite-field basis")
        result.append(ring_.from_dict({tuple(terms[i+1:i+stride]):terms[i]
                                       for i in range(0,len(terms),stride)}))
    if len(result)!=count or any(poly.div(result)[1] for poly in generators):
        raise ArithmeticError("basis did not reduce each input")
    stats = {
        "seconds":round(perf_counter()-started,6),
        "coefficient_updates":updates,
        "symbolic_rows":symbolic_rows,
        "pairs":pairs,
        "matrix_columns_peak":columns,
        "operator_rss_kib":peak_rss,
        "basis_size":count,
        "geometric_basis_size":geometric_count,
        "geometric_updates":geometric_updates,
        "geometric_symbolic_rows":geometric_rows,
        "geometric_pairs":geometric_pairs,
        "geometric_matrix_columns_peak":geometric_columns,
        "frobenius_products":frob_products,
        "frobenius_term_products":frob_terms,
    }
    if projected:
        used,dimension,relation_degree,cut_degree,matrix_updates = fields[13:]
        stats["projection"] = {
            "used":bool(used),
            "quotient_dimension":dimension,
            "relation_degree":relation_degree if relation_degree >= 0 else None,
            "cut_degree":cut_degree if cut_degree >= 0 else None,
            "matrix_updates":matrix_updates,
        }
    return result,stats


def roots_of_rational_ideal(ring_, basis, p):
    variables = ring_.symbols
    if any(poly == ring_.one for poly in basis):
        return []

    def solve(equations, vars_):
        if not vars_:
            return [()] if all(equation % p==0 for equation in equations) else []
        gb = groebner(equations,*vars_,modulus=p,order='lex')
        if gb == [1]:
            return []
        if not gb.is_zero_dimensional:
            raise ArithmeticError("rational ideal is not a finite set")
        last = vars_[-1]
        eliminant = next(poly.as_expr() for poly in reversed(gb.polys)
                         if not poly.as_expr().has(*vars_[:-1]))
        factors = factor_list(eliminant,last,modulus=p)[1]
        output = []
        for factor,_ in factors:
            linear = Poly(factor,last,modulus=p)
            if linear.degree()!=1:
                raise ArithmeticError("rational ideal had non-rational residue")
            root = int(-linear.nth(0)) % p
            specialized = [poly.as_expr().subs(last,root) for poly in gb.polys]
            output.extend(values+(root,) for values in solve(specialized,vars_[:-1]))
        return output

    return sorted(solve([poly.as_expr() for poly in basis],variables))


def check_rational_basis(ring_, basis, prime):
    """Check the final basis property and the field equations independently."""
    if basis == [ring_.one]:
        return 0
    checked = 0
    for i, first in enumerate(basis):
        for second in basis[i+1:]:
            if spoly(first,second,ring_).div(basis)[1]:
                raise ArithmeticError("failed Buchberger check in the rational ideal")
            checked += 1
    for var in ring_.gens:
        result, power, exponent = ring_.one, var.div(basis)[1], prime
        while exponent:
            if exponent & 1:
                result = (result*power).div(basis)[1]
            exponent >>= 1
            if exponent:
                power = (power*power).div(basis)[1]
        if (result-var).div(basis)[1]:
            raise ArithmeticError("rational basis omitted a field equation")
    return checked


def solve_chart(curve,target,executable,timeout=120,*,projected=False):
    start = perf_counter()
    chart = affine_chart(curve,target)
    R,variables,equations = symbolic_equations(curve,target,chart)
    S = ring([str(v) for v in variables],R.domain,order='grevlex')[0]
    generators = [S.from_dict({exps[:-1]:v for exps,v in poly.items()}) for poly in equations if poly]
    if not generators:
        raise ValueError("identically zero norm chart")
    rational,stats = reduced_basis(S,generators,executable,timeout,rational=True,projected=projected)
    pair_checks = check_rational_basis(S,rational,curve.p)
    solutions = roots_of_rational_ideal(S,rational,curve.p)
    accepted = set()
    rejected = 0
    for parameters in solutions:
        values = list(zip(S.gens,parameters))
        if any(poly.evaluate(values) for poly in generators):
            raise ArithmeticError("root did not satisfy original norm equations")
        places = verified_places(curve,target,chart,parameters)
        if places is None:
            rejected += 1
        else:
            accepted.add(places)
    return {
        "decompositions":sorted(accepted),
        "rational_norm_vectors":len(solutions),
        "rejected_boundary":rejected,
        "certificate_pairs":pair_checks,
        "total_seconds":round(perf_counter()-start,6),
        "python_rss_kib":getrusage(RUSAGE_SELF).ru_maxrss,
        "solver":stats,
    }


if __name__ == '__main__':
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input",type=Path)
    parser.add_argument("--f4",type=Path,default=Path(__file__).with_name("norm-f4"))
    parser.add_argument("--timeout",type=int,default=120)
    parser.add_argument("--projected",action="store_true",help="try an exact projected first field cut")
    args = parser.parse_args()
    data = json.loads(args.input.read_text())
    if set(data) != {"curve","auxiliary_divisor"}:
        raise ValueError("input must contain only curve and auxiliary_divisor")
    output = solve_chart(Curve(**data["curve"]),tuple(map(tuple,data["auxiliary_divisor"])),
                         args.f4.resolve(),args.timeout,projected=args.projected)
    print(json.dumps(output,sort_keys=True))
