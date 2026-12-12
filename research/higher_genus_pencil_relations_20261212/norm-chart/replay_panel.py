"""Verify the synthetic panel, without supplying control witnesses to the solver."""
import argparse
import json
from pathlib import Path
from subprocess import TimeoutExpired

from norm_chart import Curve
from solve_chart import solve_chart


def canonical(decompositions):
    return sorted(tuple(sorted(tuple(P) for P in decomposition)) for decomposition in decompositions)


def replay(executable, results, timeout, *, projected=False):
    directory = Path(__file__).parent
    cases = json.loads((directory/"synthetic_inputs.json").read_text())
    controls = json.loads((directory/"fixture_expectations.json").read_text())
    if set(cases) != set(controls):
        raise ValueError("coordinate inputs and controls have different labels")
    output = {}
    for label,data in cases.items():
        if set(data) != {"curve","auxiliary_divisor"}:
            raise ValueError(f"unexpected coordinate fields for {label}")
        c = Curve(**data["curve"])
        target = tuple(map(tuple,data["auxiliary_divisor"]))
        expectation = controls[label]
        try:
            value = solve_chart(c,target,executable,timeout,projected=projected)
        except ValueError as err:
            if str(err)!=expectation.get("error"):
                raise
            value = {"rejected_input":str(err)}
        except TimeoutExpired:
            raise RuntimeError(f"incomplete solve for {label} after {timeout}s") from None
        else:
            if "error" in expectation:
                raise ArithmeticError(f"invalid target admitted: {label}")
            keys = canonical(value["decompositions"])
            if "decompositions" in expectation and keys != canonical(expectation["decompositions"]):
                raise ArithmeticError(f"unexpected decompositions for {label}")
            if ("rational_norm_vectors" in expectation and
                    value["rational_norm_vectors"] != expectation["rational_norm_vectors"]):
                raise ArithmeticError(f"unexpected rational norm-vector count for {label}")
            if "contains" in expectation and canonical([expectation["contains"]])[0] not in keys:
                raise ArithmeticError(f"missing planted decomposition for {label}")
        output[label] = value
        results.write_text(json.dumps(output,indent=2)+"\n")
        print(label, value.get("rational_norm_vectors","rejected"),
              len(value.get("decompositions",[])), value.get("solver",{}).get("seconds",""),
              flush=True)
    print(f"{len(output)} verified cases")


if __name__=="__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--f4",type=Path,required=True)
    parser.add_argument("--results",type=Path,required=True)
    parser.add_argument("--timeout",type=int,default=120)
    parser.add_argument("--projected",action="store_true")
    args = parser.parse_args()
    replay(args.f4.resolve(),args.results,args.timeout,projected=args.projected)
