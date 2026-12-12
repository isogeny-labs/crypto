#!/usr/bin/env python3
"""Refresh only the leaderboard's progress view from the canonical timeline.

The full leaderboard builder also needs historical experiment artifacts.  This
scoped refresh touches only the timeline digest, cold-point list and its two
rendered tables; it does not recompute or change ranked measurements.
"""
from __future__ import annotations

import argparse
import hashlib
import html
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TIMELINE = ROOT / "docs/ic/progress-timeline.json"
BOARD = ROOT / "docs/ic/leaderboard.json"
MARKDOWN = ROOT / "docs/ic/LEADERBOARD.md"
PAGE = ROOT / "docs/ic-leaderboard.html"

MD_TABLE = re.compile(
    r"(?P<head>## Progress over time\n\n.*?\n\|:--\|:--\|--:\|:--\|:--\|\n)"
    r"(?P<rows>.*?)(?P<tail>\n## Native candidate tournament)", re.S
)
HTML_TABLE = re.compile(
    r'(?P<head><section class="panel" id="progress">.*?<tbody>)'
    r'(?P<rows>.*?)(?P<tail></tbody></table></div></section>)', re.S
)


def times(value: float) -> str:
    if value == 0:
        number = "0"
    elif abs(value) >= 1000:
        number = f"{value:,.0f}"
    else:
        number = f"{value:.3g}"
    return number + "×"


def replace_once(pattern: re.Pattern, text: str, rows: str) -> str:
    matches = list(pattern.finditer(text))
    if len(matches) != 1:
        raise ValueError(f"expected one progress table, found {len(matches)}")
    match = matches[0]
    return text[: match.start("rows")] + rows + text[match.end("rows") :]


def synchronized() -> dict[Path, str]:
    raw = TIMELINE.read_bytes()
    timeline = json.loads(raw)
    cold = [series for series in timeline["series"] if series["id"] == "ec-cold"]
    if len(cold) != 1:
        raise ValueError("timeline must have one ec-cold series")
    points = cold[0]["points"]
    if not points or timeline["updated"] < max(point["date"] for point in points):
        raise ValueError("timeline has no cold points or an outdated date")

    board = json.loads(BOARD.read_text())
    if board["progress"]["source"] != "docs/ic/progress-timeline.json" or board["progress"]["series_id"] != "ec-cold":
        raise ValueError("leaderboard progress source changed")
    old_hash = board["sources"]["progress_timeline"]["sha256"]
    old_updated = board["progress"]["updated"]
    new_hash = hashlib.sha256(raw).hexdigest()
    board["sources"]["progress_timeline"]["sha256"] = new_hash
    board["progress"]["updated"] = timeline["updated"]
    board["progress"]["points"] = [
        {key: float(f"{value:.12g}") if isinstance(value, float) else value
         for key, value in point.items()} for point in points
    ]
    outputs = {BOARD: json.dumps(board, indent=1, ensure_ascii=False) + "\n"}

    md_rows = "".join(
        f"| {point['date']} | [{point['label']}]({point['source']}) | "
        f"{times(point['value'])} | {point['reference']} | "
        f"{point.get('unit') or 'source-specific; see result'} |\n"
        for point in points
    )
    md = MARKDOWN.read_text()
    if md.count(old_hash[:16]) != 1:
        raise ValueError("Markdown timeline digest is missing or ambiguous")
    md = md.replace(old_hash[:16], new_hash[:16])
    outputs[MARKDOWN] = replace_once(MD_TABLE, md, md_rows)

    h = lambda value: html.escape(str(value))
    html_rows = "\n" + "\n".join(
        f'<tr><td>{h(point["date"])}</td>'
        f'<td><a href="{h(point["source"])}">{h(point["label"])}</a></td>'
        f'<td class="n"><span class="ratio">{times(point["value"])}</span></td>'
        f'<td>{h(point["reference"])}</td>'
        f'<td>{h(point.get("unit") or "source-specific; see result")}</td></tr>'
        for point in points
    ) + "\n"
    page = PAGE.read_text()
    if page.count(f"(updated {old_updated})") != 1:
        raise ValueError("HTML timeline date is missing or ambiguous")
    page = page.replace(f"(updated {old_updated})", f"(updated {timeline['updated']})")
    outputs[PAGE] = replace_once(HTML_TABLE, page, html_rows)
    return outputs


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    outputs = synchronized()
    stale = [path for path, expected in outputs.items() if path.read_text() != expected]
    if args.check:
        for path in stale:
            print(f"{path.relative_to(ROOT)} is stale")
        return bool(stale)
    for path in stale:
        path.write_text(outputs[path])
        print(f"updated {path.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
