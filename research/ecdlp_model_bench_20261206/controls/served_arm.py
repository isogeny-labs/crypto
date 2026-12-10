#!/usr/bin/env python3
"""A served language model as a benchmark arm.

Reads a prompt on stdin, sends one chat completion to an OpenAI-compatible
endpoint, writes the reply on stdout: the same contract as the control arms, so
vLLM, SGLang, llama.cpp's server, TGI and a hosted API are all the same thing
to the runner.

Configuration is by environment, so an arm in `arms.json` is a command plus
variables and carries no secret:

    MODEL_BENCH_BASE_URL   e.g. http://127.0.0.1:8000/v1   (required)
    MODEL_BENCH_MODEL      model id the endpoint serves    (required)
    MODEL_BENCH_API_KEY    sent as a bearer token if set
    MODEL_BENCH_TEMPERATURE  default 0.7
    MODEL_BENCH_TOP_P        default 0.95
    MODEL_BENCH_MAX_TOKENS   default 4096
    MODEL_BENCH_SEED         per-call seed, for a server that honours it
    MODEL_BENCH_TIMEOUT      seconds, default 300

Sampling is left on by default on purpose. The A/A floor is the spread of one
model against itself across two seed streams, and at temperature 0 that floor
collapses to an artefact of determinism rather than a measurement of the model.

Standard library only: no dependency is added to the repository for this.
"""
from __future__ import annotations

import json
import os
import sys
import urllib.error
import urllib.request


def env(name: str, default=None, cast=str):
    raw = os.environ.get(name)
    if raw is None or raw == "":
        return default
    return cast(raw)


def main() -> int:
    base = env("MODEL_BENCH_BASE_URL")
    model = env("MODEL_BENCH_MODEL")
    if not base or not model:
        # Written to stdout, not stderr: the runner grades stdout, and a
        # configuration mistake must read as malformed output rather than
        # vanish into a zero score.
        print(json.dumps({"error": "MODEL_BENCH_BASE_URL and MODEL_BENCH_MODEL must be set"}))
        return 0

    body = {
        "model": model,
        "messages": [{"role": "user", "content": sys.stdin.read()}],
        "temperature": env("MODEL_BENCH_TEMPERATURE", 0.7, float),
        "top_p": env("MODEL_BENCH_TOP_P", 0.95, float),
        "max_tokens": env("MODEL_BENCH_MAX_TOKENS", 4096, int),
    }
    seed = env("MODEL_BENCH_SEED", None, int)
    if seed is not None:
        body["seed"] = seed

    headers = {"Content-Type": "application/json"}
    key = env("MODEL_BENCH_API_KEY")
    if key:
        headers["Authorization"] = f"Bearer {key}"

    req = urllib.request.Request(
        base.rstrip("/") + "/chat/completions",
        data=json.dumps(body).encode(),
        headers=headers,
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=env("MODEL_BENCH_TIMEOUT", 300, int)) as r:
            payload = json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        detail = e.read().decode(errors="replace")[:400]
        print(json.dumps({"error": f"endpoint returned HTTP {e.code}", "detail": detail}))
        return 0
    except Exception as e:  # network, timeout, bad JSON
        print(json.dumps({"error": f"{type(e).__name__}: {e}"}))
        return 0

    try:
        print(payload["choices"][0]["message"]["content"])
    except (KeyError, IndexError, TypeError):
        print(json.dumps({"error": "endpoint reply had no choices[0].message.content",
                          "payload_head": json.dumps(payload)[:400]}))

    # Token usage goes to stderr so it never reaches the grader, and the
    # runner records it for cost per item scored correct.
    usage = payload.get("usage")
    if isinstance(usage, dict):
        print("MODEL_BENCH_USAGE " + json.dumps(usage), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
