"""Cross-check the native algebra on small independent polynomial systems."""
from itertools import product
from pathlib import Path
from random import Random
from subprocess import run
import sys

from sympy import GF, groebner
from sympy.polys.rings import ring

from solve_chart import check_rational_basis, reduced_basis, roots_of_rational_ideal


def check(executable):
    rng = Random(819621)
    systems = 0
    for p,n in product((5,7,13),(2,3,4)):
        R = ring([f"x{i}" for i in range(n)],GF(p),order="grevlex")[0]
        units = [R.one,*R.gens]+[x*y for i,x in enumerate(R.gens) for y in R.gens[i:]]
        for _ in range(4):
            equations = [sum((rng.randrange(p)*unit for unit in units),R.zero)
                         for _ in range(n)]
            equations = [f for f in equations if f]
            exact = groebner([f.as_expr() for f in equations],*R.symbols,modulus=p,order='grevlex')
            baseline = {R.from_expr(f.as_expr()) for f in exact.polys}
            observed,_ = reduced_basis(R,equations,executable,20)
            assert set(observed)==baseline
            observed,_ = reduced_basis(R,equations,executable,20,rational=True)
            projected,_ = reduced_basis(R,equations,executable,20,rational=True,projected=True)
            assert set(projected) == set(observed)
            exact_points = roots_of_rational_ideal(R,observed,p)
            if n<=3:
                grid = [v for v in product(range(p),repeat=n)
                        if all(not f.evaluate(list(zip(R.gens,v))) for f in equations)]
                assert exact_points==grid
            systems += 1
    print(f"{systems} exact native-vs-symbolic basis checks and direct-vs-projected matches; "
          "24 exhaustive rational-grid controls")


def check_rational_controls(executable):
    # The first coordinate fibre has two lifts, and the geometric variety is a line
    # together with an isolated point before intersecting it with the base field.
    for p in (7,67,257):
        R,x,y = ring("x,y",GF(p),order="grevlex")
        if p == 7:
            equations = [x*(x-1),x*y]
            expected = [(0,value) for value in range(p)]+[(1,0)]
        elif p == 67:
            equations = [x*x+1,y-x]
            expected = []
        else:
            equations = [x*x-1,y-x]
            expected = [(1,1),(p-1,p-1)]
        exact = groebner([f.as_expr() for f in equations+[x**p-x,y**p-y]],
                         *R.symbols,modulus=p,order="grevlex")
        observed,stats = reduced_basis(R,equations,executable,20,rational=True)
        assert set(observed) == {R.from_expr(f.as_expr()) for f in exact.polys}
        check_rational_basis(R,observed,p)
        assert roots_of_rational_ideal(R,observed,p) == expected
        if p >= 64:
            assert stats["frobenius_products"] > 0
        projected,stats = reduced_basis(R,equations,executable,20,rational=True,projected=True)
        assert set(projected) == set(observed)
        assert stats["projection"]["used"] == (p >= 64)
    print("3 exact rational-basis controls for multiple lifts, no roots and larger field powers")


def check_native_input(executable):
    malformed = {
        "9 1 1\n1 1 1\n": "invalid ring header",
        "7 1 1\n": "invalid polynomial size",
        "7 1 1\n1\n": "missing coefficient",
        "7 1 1\n1 1\n": "invalid exponent",
        "7 1 1\n2 1 1 2 1\n": "duplicate monomial",
        "7 1 1\n1 1 1\n1\n": "trailing input",
    }
    for wire_input,message in malformed.items():
        result = run([str(executable)],input=wire_input,text=True,capture_output=True,timeout=20)
        assert result.returncode == 1 and result.stderr.strip() == message and not result.stdout
    print(f"{len(malformed)} malformed native inputs rejected without emitting a basis")


def check_unit_ideal(executable):
    R,x,y = ring("x,y",GF(7),order="grevlex")
    equations = [x*x+y+1,y,x*x+y+2,x]
    # A late generator produces 1 while the most recent reducer has index 1.
    # The final input must reduce against the new unit basis.
    for options in ({},{"rational":True},{"rational":True,"projected":True}):
        observed,_ = reduced_basis(R,equations,executable,20,**options)
        assert observed == [R.one]
    print("unit ideal reduces subsequent generators in all three modes")


if __name__=="__main__":
    backend = Path(sys.argv[1]).resolve()
    check(backend)
    check_rational_controls(backend)
    check_native_input(backend)
    check_unit_ideal(backend)
