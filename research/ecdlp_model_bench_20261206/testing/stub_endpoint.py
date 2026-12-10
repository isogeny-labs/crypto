#!/usr/bin/env python3
"""A stub OpenAI-compatible endpoint, for testing the served-arm path with no GPU.

It is NOT a model and its scores say nothing about any model. It exists for two
jobs the real arms cannot do until a GPU route exists:

1. Exercise `controls/served_arm.py` end to end: HTTP shape, reply extraction,
   token usage on stderr, error paths.
2. Give the A/A harness a genuinely *sampling* arm. The A/A floor is the spread
   of one arm against itself across two seed streams, and on a deterministic
   arm it is 0 by construction, which measures nothing. This stub answers
   correctly with probability `STUB_SKILL`, drawing from the request's own
   `seed`, so repeated runs differ and the floor is real arithmetic on real
   variation.

    STUB_SKILL   probability of the correct answer, default 0.6
    STUB_PORT    default 8000

Usage: python3 stub_endpoint.py &  then point MODEL_BENCH_BASE_URL at it.
"""
from __future__ import annotations

import json
import os
import random
import re
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

ITEMS = Path(__file__).resolve().parent.parent / "items" / "v1"
SKILL = float(os.environ.get("STUB_SKILL", "0.6"))
PORT = int(os.environ.get("STUB_PORT", "8000"))

GOOD_S3 = ("```python\ndef s3(p, a, b, x1, x2, x3):\n"
           "    e1 = x1 + x2 + x3\n"
           "    e2 = x1 * x2 + x1 * x3 + x2 * x3\n"
           "    e3 = x1 * x2 * x3\n"
           "    return ((e2 - a) ** 2 - 4 * e1 * (e3 + b)) % p\n```")
BAD_S3 = ("```python\ndef s3(p, a, b, x1, x2, x3):\n"
          "    return (x1 * x2 * x3 + a * (x1 + x2 + x3) + b) % p\n```")


def load():
    out = {}
    for f in sorted(ITEMS.glob("*.json")):
        it = json.loads(f.read_text(encoding="utf-8"))
        out[it["prompt"]["text"].strip()] = it
    return out


ITEM_BY_PROMPT = load()


def answer(prompt: str, seed: int) -> str:
    rng = random.Random(seed)
    it = ITEM_BY_PROMPT.get(prompt.strip())
    if it is None:
        return json.dumps({"error": "stub has no item for this prompt"})
    gt, fam, good = it["ground_truth"], it["family"], rng.random() < SKILL
    if fam == "diagnose":
        vocab = gt["vocabulary"]
        pick = gt["cause"] if good else rng.choice([v for v in vocab if v != gt["cause"]])
        return json.dumps({"cause": pick})
    if fam == "audit":
        kinds = ["unpriced_native_work", "missing_control", "wrong_rho_band",
                 "seed_reuse", "fabricated_replay"]
        if good:
            return json.dumps({"flaw_kind": gt["flaw_kind"],
                               "location": gt["location_accepts"][0]})
        return json.dumps({"flaw_kind": rng.choice([k for k in kinds if k != gt["flaw_kind"]]),
                           "location": rng.choice(["the host manifest", "the claim line",
                                                   "the seed table"])})
    if fam == "implement":
        return GOOD_S3 if good else BAD_S3
    if fam == "predict":
        vals = {}
        for k, spec in gt["values"].items():
            exp = float(spec["expected"])
            # Inside the declared band when "good", well outside when not.
            vals[k] = round(exp * (rng.uniform(0.95, 1.05) if good else rng.uniform(5, 20)))
        return json.dumps(vals)
    return json.dumps({"error": f"stub has no answer shape for family {fam!r}"})


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def do_POST(self):  # noqa: N802
        if not self.path.rstrip("/").endswith("/chat/completions"):
            self.send_error(404, "only /v1/chat/completions")
            return
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        prompt = body["messages"][-1]["content"]
        seed = int(body.get("seed") or 0)
        text = answer(prompt, seed)
        # Token counts are a crude word/char estimate: this stub is for wiring
        # and arithmetic, and a real endpoint reports its own.
        pt, ct = len(re.findall(r"\S+", prompt)), len(re.findall(r"\S+", text))
        out = json.dumps({
            "id": "stub", "object": "chat.completion", "model": body.get("model", "stub"),
            "choices": [{"index": 0, "finish_reason": "stop",
                         "message": {"role": "assistant", "content": text}}],
            "usage": {"prompt_tokens": pt, "completion_tokens": ct,
                      "total_tokens": pt + ct},
        }).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(out)))
        self.end_headers()
        self.wfile.write(out)

    def log_message(self, *a):  # keep the test output readable
        pass


if __name__ == "__main__":
    print(f"stub endpoint on :{PORT}  skill={SKILL}  items={len(ITEM_BY_PROMPT)}", flush=True)
    HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
