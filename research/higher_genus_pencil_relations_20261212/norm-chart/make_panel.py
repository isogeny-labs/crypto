"""Generate the fixed synthetic coordinate panel and separate controls."""
import json
from pathlib import Path

from fixtures import (
    QUARTIC_SMALL, coordinates, independent_target, plant, rational_points,
    reference, selected_curve, small_hyper,
)


def save(directory):
    inputs = {}
    expected = {}
    for i,(curve,target) in enumerate(QUARTIC_SMALL):
        label = f"quartic-small-{i}"
        inputs[label] = coordinates(curve,target)
        points = list(rational_points(curve))
        tested,solutions = reference(curve,target,points)
        counts = (2,1,3)
        expected[label] = {"reference_subsets":tested,"decompositions":solutions,
                           "rational_norm_vectors":counts[i]}
    for i,(curve,target,witness,points) in enumerate(small_hyper()):
        label = f"hyperelliptic-g{curve.genus}-small-{i%2}"
        inputs[label] = coordinates(curve,target)
        tested,solutions = reference(curve,target,points)
        assert witness is None or witness in solutions
        expected[label] = {"reference_subsets":tested,"decompositions":solutions}

    surfaces = (("quartic",3),("hyperelliptic",2),("hyperelliptic",3),("hyperelliptic",4))
    for family,g in surfaces:
        prefix = f"{family}-g{g}"
        for p in (31,67):
            c = selected_curve(family,g,p)
            points = list(rational_points(c))
            target,witness = plant(c,points)
            planted_label = f"{prefix}-p{p}-positive"
            inputs[planted_label] = coordinates(c,target)
            expected[planted_label] = {"contains":witness}
            other_label = f"{prefix}-p{p}-independent"
            inputs[other_label] = coordinates(c,independent_target(c,points))
            expected[other_label] = {"decompositions":[]}
        malformed = (target[0],target[0],*target[2:])
        malformed_label = f"{prefix}-p67-degenerate"
        inputs[malformed_label] = coordinates(c,malformed)
        expected[malformed_label] = {"error":"auxiliary support needs distinct abscissae"}
        x,y = target[0]
        off_y = next(other for other in range(c.p**2)
                    if other!=y and c.eval(c.ordinate_poly(x),other))
        off_label = f"{prefix}-p67-off-curve"
        inputs[off_label] = coordinates(c,((x,off_y),*target[1:]))
        expected[off_label] = {"error":"auxiliary point off curve"}

    for name,data in (("synthetic_inputs.json",inputs),("fixture_expectations.json",expected)):
        (directory/name).write_text(json.dumps(data,indent=2)+"\n")
    print(f"{len(inputs)} coordinate cases and separate expected controls")


if __name__ == "__main__":
    save(Path(__file__).parent)
