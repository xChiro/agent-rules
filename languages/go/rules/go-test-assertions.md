---
rule_id: RULE-GO_TEST_ASSERTIONS
trigger: model_decision
description: "Canonical Go assertion policy: testing runner, Testify assert/require, and no hand-written assertion branches."
globs: "**/*_test.go"
---

# Go Test Assertions

Apply `RULE-COMMON_TEST_ASSERTION_STRUCTURE`. This rule owns assertion tooling for every new or changed Go unit, integration, and regression test, including tests changed during refactors.

## Required Toolchain

- Use Go's standard `testing` package as the runner.
- Use `github.com/stretchr/testify/assert` and `github.com/stretchr/testify/require` as the project's standard assertion libraries. Testify is an external dependency, not part of Go's standard library.
- Import only the assertion packages needed by the test. Do not use `testify/mock`, generated mocks, or another mocking framework; outgoing-port doubles remain hand-written.
- Keep all assertions in `// Assert`; Arrange, Act, builders, fixtures, and test doubles never assert.

## Assertion Selection

- Use `require.NoError(t, err, "operation context")` when later assertions need the successful result. It stops the current test on failure.
- Use `assert.NoError(t, err, "operation context")` only when subsequent assertions can safely continue after failure.
- Use `require.NotNil`, `require.Len`, or equivalent prerequisites before dereferencing or indexing a result when failure would otherwise panic.
- Use `assert.Equal`, `assert.NotEmpty`, `assert.Len`, and other focused assertions for independent observable outcomes.
- For expected errors, use `assert.ErrorIs`/`require.ErrorIs` or `assert.ErrorAs`/`require.ErrorAs`; use `assert.Error`/`require.Error` when only error presence is part of the contract. Avoid full error-string equality unless the string is a stable public contract.
- Do not write manual assertion branches such as `if err != nil`, `if err == nil`, `if !condition`, or `switch` followed by `t.Error`, `t.Errorf`, `t.Fatal`, or `t.Fatalf`. Express the expectation directly with assert/require.
- Do not replace those branches with `if !assert.NoError(...)`, boolean chains, or custom generic assertion helpers; use `require` for prerequisites and flat assertions afterward.
- Production error handling and error propagation in behavior-free fixtures/builders are separate concerns; this policy governs test expectations.

## Example

```go
func Test_given_valid_request_when_creating_order_then_order_is_saved(t *testing.T) {
    t.Parallel()

    // Arrange
    useCase, createCommand, ctx, request := setupOrderCreator()

    // Act
    response, err := useCase.Execute(ctx, request)

    // Assert
    require.NoError(t, err, "create order")
    assert.NotEmpty(t, response.OrderID)
    assert.Len(t, createCommand.Calls, 1)
}
```

Review rejects manual assertions or a rule that prohibits `require.NoError`. Reuse this policy from Go rules, skills, workflows, and examples instead of defining a conflicting error-assertion convention.
