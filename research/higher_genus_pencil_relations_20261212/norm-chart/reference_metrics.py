"""Measure the solver and independent small-fixture references in separate processes."""
import argparse
from collections import Counter
import json
from pathlib import Path
from resource import RUSAGE_SELF, getrusage
from subprocess import check_output
import sys
from time import perf_counter

from fixtures import rational_points, reference
from norm_chart import Curve, affine_chart


class MeasuredCurve(Curve):
    def initialize_counts(self):
        object.__setattr__(self,"operations",Counter())

    def add(self,a,b):
        self.operations["field_add"] += 1
        return super().add(a,b)

    def mul(self,a,b):
        self.operations["field_mul"] += 1
        return super().mul(a,b)

    def inv(self,a):
        self.operations["field_inv"] += 1
        return super().inv(a)


def peak_rss_kib():
    try:
        with Path("/proc/self/status").open() as status:
            for line in status:
                if line.startswith("VmHWM:"):
                    return int(line.split()[1])
    except OSError:
        pass
    peak = getrusage(RUSAGE_SELF).ru_maxrss
    return peak // 1024 if sys.platform == "darwin" else peak


def one_case(case, route, inputs, backend=None):
    data = inputs[case]
    target = tuple(map(tuple,data["auxiliary_divisor"]))
    started = perf_counter()
    if route == "subset":
        curve = MeasuredCurve(**data["curve"])
        curve.initialize_counts()
        affine_chart(curve,target)
        points = list(rational_points(curve))
        tested,answers = reference(curve,target,points)
        result = {"candidates":tested,"decompositions":len(answers),"operations":curve.operations}
    elif route == "coefficient":
        sys.path.insert(0,str(Path(__file__).parent.parent))
        from verify_closed_places import QuadraticField
        from verify_quartic_chart_replay import chart,collect_coefficients
        curve = Curve(**data["curve"])
        k = QuadraticField(curve.p)
        assert curve.nu == k.n
        origin,basis = chart(target,k)
        vectors,counts = collect_coefficients(k,curve.shift,target,origin,basis)
        result = {"candidates":curve.p**6,"probe_survivors":counts,
                  "rational_norm_vectors":len(vectors)}
    else:
        from solve_chart import solve_chart
        solved = solve_chart(Curve(**data["curve"]),target,backend)
        result = {"decompositions":len(solved["decompositions"]),
                  "rational_norm_vectors":solved["rational_norm_vectors"],
                  "native_rss_kib":solved["solver"]["operator_rss_kib"],
                  "native_coefficient_updates":solved["solver"]["coefficient_updates"]}
    result.update({"seconds":round(perf_counter()-started,6),
                   "rss_kib":peak_rss_kib()})
    return result


if __name__=="__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--case")
    parser.add_argument("--route",choices=("subset","coefficient","solver"),default="subset")
    parser.add_argument("--f4",type=Path,help="include solver measurements using this native backend")
    parser.add_argument("--output",type=Path)
    args = parser.parse_args()
    backend = args.f4.resolve() if args.f4 else None
    cases = json.loads((Path(__file__).parent/"synthetic_inputs.json").read_text())
    if args.case:
        if args.route == "solver" and backend is None:
            parser.error("--route solver requires --f4")
        print(json.dumps(one_case(args.case,args.route,cases,backend)))
    else:
        results = {}
        for name in cases:
            if "-small-" not in name:
                continue
            routes = ("subset","coefficient") if name.startswith("quartic") else ("subset",)
            if backend is not None:
                routes += ("solver",)
            results[name] = {}
            for route in routes:
                command = [sys.executable,"-B",__file__,"--case",name,"--route",route]
                if route == "solver":
                    command.extend(("--f4",str(backend)))
                started = perf_counter()
                output = check_output(command,text=True)
                results[name][route] = json.loads(output)
                results[name][route]["process_seconds"] = round(perf_counter()-started,6)
        out = json.dumps(results,indent=2)+"\n"
        if args.output:
            args.output.write_text(out)
        else:
            print(out,end="")
