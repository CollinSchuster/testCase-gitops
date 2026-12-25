"""Turn one k6 log (stdin) into a row of the game day table."""

import re
import sys

log = sys.stdin.read()
total = int(re.search(r"checks_total\.*: (\d+)", log)[1])
failures = [int(t) / 1000 for t in re.findall(r"FAILED (\d+)", log)]
p95_text = re.search(r"http_req_duration\.*:.*p\(95\)=([\d.]+)(ms|s|µs)", log)
p95_ms = float(p95_text[1]) * {"µs": 0.001, "ms": 1, "s": 1000}[p95_text[2]]
success = 1 - len(failures) / total
lasted = f"{max(failures) - min(failures):.1f} s" if failures else "none"
met = "yes" if success >= 0.995 and p95_ms <= 300 else "**no**"
print(
    f"| {sys.argv[1]} | {total} | {len(failures)} | {success:.2%} | {p95_ms:.0f} ms | {lasted} | {met} |"
)
