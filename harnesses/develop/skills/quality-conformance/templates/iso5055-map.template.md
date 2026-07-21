<!-- artifact: iso5055-map | mode: quality-conformance | updated: <DATE> | evidence: <analyzer config files>@<version> -->

# ISO 5055 mapping manifest — <product name>

> The SSOT for what `audit:code` measures: every wired analyzer rule-set, mapped to its CWE
> family and ISO 5055 characteristic. Config and this manifest must agree — the
> quality-conformance Phase B drift check reports both directions. Method:
> `harnesses/develop/process/23-quality-conformance.md` (framework repo).

**Staging:** advisory since <DATE> — arms (blocking in CI) when <condition, e.g. "open findings
reach 0" / "on <date>">. <!-- new codebases: "armed since <DATE>" -->

## Rule map

| Analyzer | Rule / rule-set | CWE family | Characteristic | Blocking? | Waiver route |
|---|---|---|---|---|---|
| <eslint / ruff / …> | <security plugin / S> | CWE-78/89/… | Security | yes | inline suppression + reason, counted below |
| <analyzer> | <promise/error rules / BLE, TRY> | CWE-252/390/396 | Reliability | yes | " |
| <analyzer> | <complexity rule at 20 / C901> | CWE-1121 | Maintainability | yes | " |
| <analyzer> | <perf rules / PERF> | CWE-1050 | Performance Efficiency | <yes/advisory> | " |

## Coverage (honesty section)

| Characteristic | Covered by | Gaps (flagged, never faked) |
|---|---|---|
| Security | <rows above> | <e.g. "no taint analysis — CWE-89 partially covered"> |
| Reliability | <rows above> | <…> |
| Performance Efficiency | <rows above> | <e.g. "no runtime profiling — static loop checks only"> |
| Maintainability | <rows above> | <…> |

## Waivers (accepted debt — visible, reasoned, counted)

| Site | Rule | Reason | Since |
|---|---|---|---|
| <file:line> | <rule> | <why the pattern is the design> | <date> |
