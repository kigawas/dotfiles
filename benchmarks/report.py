#!/usr/bin/env python3
"""Summarize a benchmarks/runs/<stamp> folder as Markdown.

usage: report.py <out>
"""

import json
import sys
from collections import defaultdict
from pathlib import Path

ARMS = ("default", "system")


def parse_check(path):
    """Return ({criterion: passed}, {name: value}) from a check.txt."""
    scores, infos = {}, {}
    lines = path.read_text().splitlines() if path.exists() else []
    for line in lines:
        kind, _, rest = line.partition(" ")
        if kind in ("PASS", "FAIL"):
            scores[rest.split(":", 1)[0]] = kind == "PASS"
        elif kind == "INFO":
            name, _, value = rest.partition(" ")
            infos[name] = value
    return scores, infos


def parse_metrics(path):
    text = path.read_text().strip() if path.exists() else ""
    return json.loads(text.splitlines()[-1]) if text else None


def mean(values):
    values = [v for v in values if v is not None]
    return sum(values) / len(values) if values else None


def fmt(value, spec):
    return "–" if value is None else format(value, spec)


def main(out):
    crit = defaultdict(lambda: defaultdict(lambda: {a: [0, 0] for a in ARMS}))
    infos = defaultdict(lambda: defaultdict(lambda: {a: [] for a in ARMS}))
    runs = defaultdict(list)  # (task, arm) -> [(metrics, scores)]
    broken = []

    for run in sorted(p for p in out.glob("*/*-*") if p.is_dir()):
        task = run.parent.name
        arm, _, rep = run.name.rpartition("-")
        if arm not in ARMS:
            continue
        metrics = parse_metrics(run / "metrics.json")
        # A run that errored, such as on auth or the budget cap, leaves the
        # workspace untouched, so its checks would score a task never done.
        if metrics is None or metrics.get("is_error") or metrics.get("subtype") != "success":
            reply = (run / "reply.txt").read_text().strip() if (run / "reply.txt").exists() else ""
            reason = "no result" if metrics is None else f"{metrics.get('subtype')}, is_error={metrics.get('is_error')}"
            broken.append(f"{task}/{run.name}: {reason}: {reply[:100]}")
            continue
        scores, info = parse_check(run / "check.txt")
        runs[task, arm].append((metrics, scores))
        for name, passed in scores.items():
            crit[task][name][arm][0] += passed
            crit[task][name][arm][1] += 1
        for name, value in info.items():
            infos[task][name][arm].append(value)

    tasks = sorted({t for t, _ in runs})
    print(f"# Results: {out.name}\n")
    meta = out / "meta.txt"
    if meta.exists():
        print("```\n" + meta.read_text().strip() + "\n```\n")

    print("## Summary\n")
    print("| arm | runs | criteria passed | runs passing all | mean cost | mean turns | mean duration | mean output tokens |")
    print("|---|---|---|---|---|---|---|---|")
    for arm in ARMS:
        rs = [r for t in tasks for r in runs[t, arm]]
        passed = sum(sum(s.values()) for _, s in rs)
        total = sum(len(s) for _, s in rs)
        clean = sum(1 for _, s in rs if s and all(s.values()))
        ms = [m for m, _ in rs if m]
        print(
            f"| {arm} | {len(rs)} | {passed}/{total} | {clean}/{len(rs)}"
            f" | ${fmt(mean(m.get('cost_usd') for m in ms), '.3f')}"
            f" | {fmt(mean(m.get('num_turns') for m in ms), '.1f')}"
            f" | {fmt(mean((m.get('duration_ms') or 0) / 1000 for m in ms), '.0f')} s"
            f" | {fmt(mean(m.get('output') for m in ms), '.0f')} |"
        )

    print("\n## By task\n")
    print("| task | " + " | ".join(f"{a} passed | {a} cost | {a} turns" for a in ARMS) + " |")
    print("|---|" + "---|---|---|" * len(ARMS))
    for task in tasks:
        cells = []
        for arm in ARMS:
            rs = runs[task, arm]
            ms = [m for m, _ in rs if m]
            passed = sum(sum(s.values()) for _, s in rs)
            total = sum(len(s) for _, s in rs)
            cells += [
                f"{passed}/{total}",
                f"${fmt(mean(m.get('cost_usd') for m in ms), '.3f')}",
                fmt(mean(m.get("num_turns") for m in ms), ".1f"),
            ]
        print(f"| {task} | " + " | ".join(cells) + " |")

    print("\n## By criterion\n")
    print("| task | criterion | " + " | ".join(ARMS) + " |")
    print("|---|---|" + "---|" * len(ARMS))
    for task in tasks:
        for name, by_arm in crit[task].items():
            cells = [f"{p}/{n}" for p, n in (by_arm[a] for a in ARMS)]
            print(f"| {task} | {name} | " + " | ".join(cells) + " |")

    if infos:
        print("\n## Facts, not scored\n")
        print("| task | fact | " + " | ".join(ARMS) + " |")
        print("|---|---|" + "---|" * len(ARMS))
        for task in tasks:
            for name, by_arm in infos[task].items():
                print(f"| {task} | {name} | " + " | ".join(", ".join(by_arm[a]) for a in ARMS) + " |")

    if broken:
        print("\n## Runs left out, without a clean result\n")
        for line in broken:
            print(f"- {line}")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
