"""Compare direct and projected field cuts on the fixed synthetic coordinates."""
import argparse
import json
from pathlib import Path
from statistics import median

from sympy.polys.rings import ring

from norm_chart import Curve, affine_chart, symbolic_equations
from solve_chart import reduced_basis


def compare(executable):
    directory = Path(__file__).parent
    cases = json.loads((directory/"synthetic_inputs.json").read_text())
    results = {}
    for label,data in cases.items():
        curve = Curve(**data["curve"])
        target = tuple(map(tuple,data["auxiliary_divisor"]))
        try:
            chart = affine_chart(curve,target)
        except ValueError:
            # The full replay checks the failure reason for malformed inputs.
            continue
        R,variables,equations = symbolic_equations(curve,target,chart)
        S = ring([str(variable) for variable in variables],R.domain,order="grevlex")[0]
        generators = [S.from_dict({exps[:-1]:value for exps,value in poly.items()})
                      for poly in equations if poly]
        repetitions = 3 if curve.family == "quartic" else 1
        samples = {"direct":[],"projected":[]}
        expected_basis = None
        for run in range(repetitions):
            modes = (False,True) if run % 2 == 0 else (True,False)
            for projected in modes:
                observed,stats = reduced_basis(S,generators,executable,120,
                                               rational=True,projected=projected)
                basis = set(observed)
                if expected_basis is None:
                    expected_basis = basis
                elif basis != expected_basis:
                    raise ArithmeticError(f"different reduced rational bases for {label}")
                samples["projected" if projected else "direct"].append(stats)
        comparison = {}
        for name,runs in samples.items():
            counts = {run["coefficient_updates"] for run in runs}
            if len(counts) != 1:
                raise ArithmeticError(f"inconsistent operation counts for {label} in {name} mode")
            comparison[name] = {
                "native_call_seconds_median":median(run["seconds"] for run in runs),
                "native_peak_rss_kib_median":median(run["operator_rss_kib"] for run in runs),
                "coefficient_updates":runs[0]["coefficient_updates"],
            }
        comparison["projected"].update(samples["projected"][0]["projection"])
        results[label] = {"runs_per_mode":repetitions,"basis_size":len(expected_basis),**comparison}
        print(label,comparison["projected"]["used"],flush=True)
    return results


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--f4",type=Path,required=True)
    parser.add_argument("--output",type=Path,required=True)
    args = parser.parse_args()
    results = compare(args.f4.resolve())
    args.output.write_text(json.dumps(results,indent=2)+"\n")
    print(f"{len(results)} identical reduced rational bases")
