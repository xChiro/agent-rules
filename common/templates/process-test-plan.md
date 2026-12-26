# Process Test Plan Fragment

Copy applicable rows into the existing design/tasks/verification artifact. This
template does not require a separate file or a new runtime suite. Follow
`RULE-COMMON_TESTING_STRATEGY` and keep stable requirement/scenario IDs.

Domain unit evidence: actual production packages/classes, native unit-only command,
tool/version, denominator/exclusions, baseline/current >=90%, uncovered invariants.
If Domain is unaffected: `domain: not_affected` plus the scope evidence.

| Process / actor / scenario ID | Risk and real boundary | Level | Successful outcome and oracle | Important edge/failure and oracle | Executable test / command / result |
| --- | --- | --- | --- | --- | --- |
| Changed critical process | Business impact and public/resource contract | Integration or E2E | Actor outcome plus state/event evidence | Selected rejection/recovery plus denied side-effect evidence | Actual path, command, owner and result |

For each selected process record fixture/dependency ownership, isolated setup,
readiness, cleanup, environment, timeout/retry policy and sensitive-data handling.
Link an existing shared fixture description instead of repeating it per row.

Select risks relevant to the changed behavior: authorization/tenant isolation,
invalid or boundary input, duplicate delivery, dependency failure, cancellation,
timeout or partial recovery. Explain unselected categories. A success-only smoke
test does not cover a critical recovery or trust boundary that changed.

Integration proves real wiring/contracts; E2E proves selected actor-visible
journeys through the composed system. Do not repeat all Domain unit permutations.
No integration/E2E percentage is required. Missing/failed required evidence blocks
completion; percentages or manual QA cannot mask it.
