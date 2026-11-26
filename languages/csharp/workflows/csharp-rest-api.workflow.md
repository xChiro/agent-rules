---
workflow_id: WORKFLOW-CSHARP_REST_API_WORKFLOW
trigger: model_decision
description: "Implement or evolve a C# REST or API Gateway/Lambda boundary through the common REST and SDD test-first workflows."
---

# C# REST API Workflow

Use from `WORKFLOW-CSHARP_SDD_IMPLEMENT_CHANGE_WORKFLOW` for `rest-endpoint` and `lambda-rest-endpoint` tasks. It adapts execution without changing the common SDD/ATDD/TDD lifecycle. Apply `RULE-COMMON_TEST_FIRST_DEVELOPMENT`.

## Route The Supporting Workflows

Always load:

- `WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW`
- `WORKFLOW-COMMON_REST_API_DESIGN_WORKFLOW`
- `RULE-CSHARP_REST_API`
- `RULE-CSHARP_HTTP_INTEGRATION_TESTS`
- `RULE-COMMON_HTTP_INTEGRATION_HARNESS`

For `lambda-rest-endpoint`, also load `WORKFLOW-COMMON_AWS_LAMBDA_REST_WORKFLOW` and the repository's checked-in SAM/IaC rules.

## Execution Order

1. Record this workflow as primary and the common REST/Lambda workflows as supporting on the task; create `workflow-routing.md` only when routing is ambiguous.
2. Write the abstract BDD scenario and obtain the single plan-and-test approval before spec writes; use the existing plan approval before RED.
3. Model resources, methods, DTOs, errors/Problem Details, auth context, pagination/idempotency, compatibility, and OpenAPI through the common REST workflow.
4. Complete affected Domain and Application RED/GREEN/BLUE cycles and pass `LAYER-GATE-APPLICATION`.
5. Create the smallest public HTTP RED, or the use-case-driven Infrastructure RED when an adapter/resource is the affected boundary. Record the test type/scope, expected failure, and mapped production files; pass technical Gate 3-BOUNDARY.
6. Implement the smallest mapped outer change in order: one EF/Infrastructure adapter class/file for each single-operation command/query port, request/response DTO and delivery adapter, then composition/DI/IaC. Share provider clients/mappers only as private details; do not create a repository-shaped adapter or implement unrelated ports on one class. A new unmapped responsibility starts another RED cycle before its production edit. Make Infrastructure RED GREEN against the real local resource. Keep ASP.NET, API Gateway, Lambda, EF Core, AWS SDK, and transport types out of domain/application.
7. Keep `CancellationToken` flowing through application ports and I/O. Put `ToApplication`/`FromApplication` on HTTP DTOs and `FromDomain`/`ToDomain` on persistence DTOs.
8. For Lambda, use the common Lambda workflow: explicit payload version, trusted authorizer context, reusable clients outside invocation, no request state in static/global objects, bounded timeout/concurrency, least-privilege IAM, and cost evidence.
9. Make HTTP integration evidence GREEN through `HttpClient`/hosted local resources or the Lambda HTTP emulator. Do not call controllers/handlers directly and do not create another backend runtime suite.
10. Complete mandatory BLUE for production and tests while green; update OpenAPI, IaC, selected profile evidence, layer gates, and residual risk.
11. Invoke the required quality, security, and coverage workflows; mutation, E2E, and policy workflows remain selected by risk.

## Done When

The C# boundary preserves REST semantics, dependency direction, DTO-owned mapping, one command/query behavior and one executable operation per Application port, one matching Infrastructure adapter per port behavior, cancellation, compatibility, and observable HTTP evidence; Lambda-specific settings and cost choices are explicit when applicable.
