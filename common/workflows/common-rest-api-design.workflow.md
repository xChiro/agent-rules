---
workflow_id: WORKFLOW-COMMON_REST_API_DESIGN_WORKFLOW
trigger: model_decision
description: "Design or evolve a resource-oriented REST contract with ATDD/TDD, compatibility, and clean boundary rules."
---

# Common REST API Design Workflow

Use this as a supporting workflow for `rest-endpoint`, `lambda-rest-endpoint`, and frontend REST-client tasks. It defines the contract; language workflows define execution details. Apply `RULE-COMMON_TEST_FIRST_DEVELOPMENT`.

## Order And Test-First Boundary

1. Invoke `WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW` and write the business-readable scenario from value and concrete examples.
2. Obtain one approval of the complete spec, tests and implementation plan before writing the spec or tests.
3. Define the smallest resource/contract partition: one behavior, one endpoint change, or one compatibility decision.
4. Complete affected domain and application `TEST-*` RED/GREEN/BLUE cycles and pass `LAYER-GATE-APPLICATION`.
5. Create acceptance RED before outer production: use the real public boundary for `integration/http`, or the affected Application use case plus real local resource for `integration/infrastructure`. Record the `TEST-*`, test type/scope, standalone command, expected failure, and mapped production files; invoke `WORKFLOW-COMMON_SDD_REVIEW_TEST_EVIDENCE_WORKFLOW` as Gate 3-BOUNDARY.
6. Implement the smallest mapped infrastructure adapter, delivery interface, and composition change in that order; make the relevant test GREEN with the real implementation/resource and refactor only while green. A newly discovered production responsibility requires a new RED cycle before it is edited.
7. Run the applicable HTTP integration, contract, security, quality, and mandatory coverage gates; mutation and critical-E2E gates remain selected by risk.

No controller, router, handler, DTO implementation, schema wiring, or infrastructure production code is changed before the core gate and the applicable Gate 3-BOUNDARY evidence are recorded. Contract design may occur in the approved spec without creating production delivery code.

## Contract Checklist

Record these decisions in the active change design and public contract documentation; the canonical spec receives current behavior during consolidation:

- Resource nouns, stable identifiers, shallow relationships, and route ownership.
- Method semantics: `POST` create/command, `GET` read, `PUT` replacement, `PATCH` partial update, `DELETE` removal.
- Request representation, content type, path/query rules, validation, and trusted identity/tenant context.
- Response representation, collection envelope, deterministic ordering, pagination bounds, and status codes.
- Machine-readable errors with a stable code, safe message, and correlation/request identifier.
- Authentication, authorization, rate limits, idempotency, concurrency, and retry behavior for the operation.
- Compatibility impact: additive change, versioned change, migration, deprecation, or breaking change.
- Observability: correlation, safe structured fields, latency, outcome, and dependency failure signals.

Prefer resource state transitions or sub-resources over verb-shaped paths. Do not expose domain entities, persistence shapes, framework types, secrets, or internal failure details.

## Clean Boundary

The dependency direction is:

```text
transport adapter -> application port/use case -> domain
        |                    |
   transport DTO        infrastructure port adapter
```

- Transport DTOs own transport-to-application and application-to-transport mapping functions.
- Persistence DTOs own domain-to-database and database-to-domain mapping functions in the persistence boundary.
- Mapping is pure structural translation; it performs no I/O, authorization, logging, orchestration, or business policy.
- Controllers, routers, and handlers parse, authenticate, validate transport shape, call one application operation, and map the result.
- Each backend Application port is one CQRS command or query with one executable operation; same-operation filters, pagination, and optional criteria use a typed request/options value. Separate operations use separate ports and matching one-behavior Infrastructure adapters, never a repository-shaped interface or implementation.

## Evidence And Completion

- Acceptance evidence proves the observable public contract through the closest stable boundary.
- Unit tests prove only domain/application rules; `integration/http` proves routing, serialization, auth context, DI, persistence wiring, and error mapping through the real public path. `integration/infrastructure` invokes the use case and proves real adapter/resource wiring when affected.
- Update OpenAPI/schema or equivalent checked-in contract artifacts when the public contract changes.
- Record RED -> GREEN -> REFACTOR in the selected profile evidence, with one entry per behavior partition.
- Record workflow routing, test IDs, commands, gate decisions, compatibility impact, and residual risk in the active change.

## Language Routing

| Surface | Required supporting workflow |
| --- | --- |
| Go REST/Lambda adapter | `WORKFLOW-GO_REST_API_WORKFLOW` |
| C# REST/Lambda adapter | `WORKFLOW-CSHARP_REST_API_WORKFLOW` |
| React + TypeScript + Vite client | `WORKFLOW-REACT_REST_API_CLIENT_WORKFLOW` |

## Done When

The contract is unambiguous, the business scenario and tests are traceable, boundaries preserve dependency direction, public compatibility is reviewed, required evidence is green, and no implementation detail has leaked into the BDD scenario.
