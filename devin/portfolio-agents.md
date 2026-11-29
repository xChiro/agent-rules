# Reusable Devin agents for software projects

For a single-repository task, run Devin from the owning Git repository. The five profiles in `devin/agents/` are shared; `AGENTS.md` in each repository supplies product and boundary constraints. The existing native skills supply the full procedures only when selected. A profile is a role, not a permanent process or an automatic job.

Use [change branches and PR delivery](change-branch-delivery.md) for every approved L1–L3 change. The main session records each repository's `staging` base and dirty files before approval, creates one isolated feature branch per change immediately afterward, and keeps all approved work on that branch. After the final review and successful archive, it commits, pushes, opens a PR to `staging`, and reports the verified PR URL. The PR remains open for human review; archive completion alone is not delivery.

For a change spanning repositories or modules **within one project**, start from that project's root directory and invoke `/common-sdd-portfolio-change` in the main Devin session. The main agent discovers the affected scopes and remains the human-facing coordinator; the five profiles are bounded subagents. Use the single-repository flow below when only one repository is affected.

```mermaid
flowchart LR
    U[One project request] --> C[Main Devin session: discover repositories]
    C --> P[One project plan: contract, repos, tests, waves]
    P --> A[Human approval A]
    A --> B[Per-repo feature branches from staging]
    B --> W1[Independent repository tracks, max two by default]
    W1 --> W2[Dependent producer and consumer waves]
    W2 --> G[Per-repo SDD checks plus cross-repo integration]
    G --> R[Security and PR findings resolved]
    R --> F[Human approval B: whole project result]
    F --> X[Per-repo canonical consolidation and archive]
    X --> Y[Per-repo commit, push, PR to staging]
```

```mermaid
flowchart TD
    U[User task or PR] --> P[portfolio-planner: owner and risk L0-L3]
    P --> L{L0 or L1-L3?}
    L -- L0 --> D0[Native documentation/config checks]
    L -- L1-L3 --> P1[Human approval A: complete plan and tests]
    P1 --> BR[Create isolated feature branch from staging]
    BR --> B[Create active SDD change and BDD examples]
    B --> R[portfolio-implementer: scoped RED]
    R --> G3[Technical Gate 3: verify RED evidence]
    G3 --> I[Mapped GREEN → BLUE]
    I --> T[Relevant tests and risk-selected gates]
    T --> Q{Changed trust boundary or L3?}
    Q -- Yes --> SEC[portfolio-security: independent findings]
    Q -- No --> PR[portfolio-pr-reviewer: independent diff review]
    SEC --> PR
    PR --> F{Findings?}
    F -- Yes --> R
    F -- No --> D[portfolio-documenter: affected docs]
    D --> V[Human approval B: final task review]
    V --> C[Consolidate canonical spec + archive]
    C --> SH[Commit, push, PR to staging; report URL]
    D0 --> H[Human review of result]
```

## Routing

| Situation | Profile | Primary skill | Evidence |
| --- | --- | --- | --- |
| Several repositories or modules in one project | main Devin session coordinating bounded profiles | `/common-sdd-portfolio-change` | one approved scope map, dependency waves, per-scope evidence and one final review |
| Unclear scope, owner or business rule | `portfolio-planner` | `/common-sdd-spec` if a spec is required | owner, risk, contract, test plan |
| Go or C# behavior | `portfolio-implementer` | `/common-sdd-change-lifecycle` parent plus `/go-sdd-implement-change` or `/csharp-sdd-implement-change` primary | plan approval, technical RED checks, GREEN, BLUE, affected unit/integration tests |
| React or lightweight web | `portfolio-implementer` | `/common-sdd-change-lifecycle` parent plus `/react-implement-feature` or `/web-implement-frontend-change` primary | plan approval, technical RED checks, visible behavior and affected component/boundary tests |
| Other runtime without a specialized primary | `portfolio-implementer` | `/common-sdd-change-lifecycle` parent plus `/common-sdd-implement-change` primary | repository-native executable RED, technical gates, GREEN/BLUE and affected checks |
| Bug | planner then implementer | `/common-sdd-fix-bug` first, then the risk-scaled SDD lifecycle and implementation primary | reproduction, regression RED, scoped gates, fix |
| Security-sensitive change | `portfolio-security` | `/common-sdd-security-gate` when selected by risk | findings, trust boundaries, actual checks |
| PR or branch diff | `portfolio-pr-reviewer` | `/common-review-pull-request` | line-specific findings and tests reviewed |
| Verified documentation update | `portfolio-documenter` | `/common-sdd-update-documentation` when applicable | status and source of evidence |

Use the local `AGENTS.md` and canonical source workflow when a skill points to one. For every L1-L3 change, the common lifecycle is the parent and exactly one language implementation workflow is primary; supporting workflows add only affected boundaries. The lead agent should delegate only a bounded task with a baseline, relevant files, expected output and no overlapping write ownership. The active change records the initial plan approval, technical RED checks, and final approval; changing profiles or handing off work grants no new authority. Review agents are read-only and cannot grant security exceptions or merge. Do not spawn all five profiles for every task: a small L0 docs change needs one agent; a security-sensitive behavior change warrants independent security and PR review.

Parallel implementation is limited to independent scopes with disjoint files and resources. Producer/consumer work runs in dependency waves, followed by a cross-scope contract check. The default cap is two implementation tracks at once to limit token cost. The project approval is referenced in each affected active change; no subagent asks for another SDD approval. Devin's tool permissions may still prompt according to the CLI mode.

## Repository-specific boundaries

Product, architecture, security and deployment constraints belong in the selected repository's `AGENTS.md`, specs and source documentation. The shared profiles discover and load those rules for the affected scope. They do not assume a particular service layout, identity provider, cloud platform, business domain or implementation status. A proposal is not proof of implemented behavior; do not invent executable tests for documentation-only work.

## Cost policy

The profiles use Devin's `swe` alias. Check model eligibility and billing in the active account because free access and model routing can change. Keep the lead on an eligible low-cost model for routine work; use a stronger model only when complexity or failed evidence warrants it. A linked ChatGPT plan covers eligible GPT model requests only when account sharing is enabled; it does not make non-GPT models, cloud machine time or every child session free. Avoid `subagent_general` while a premium lead is selected: it inherits that model. Keep subagent scopes narrow and inspect actual usage after representative tasks.

## Engineering rationale

- Start with a simple, focused agent loop and add independent reviews only where evidence improves the outcome. Anthropic's [agent design guide](https://www.anthropic.com/research/building-effective-agents) recommends simple composable patterns and measured use of evaluator loops.
- Load context just in time: short rules point to relevant skills and source files. This follows [Devin's rules guidance](https://docs.devin.ai/cli/extensibility/rules.md) and [context engineering guidance](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents).
- Keep TDD as an executable design loop: list behaviors, RED, GREEN, refactor both code and tests. See [Martin Fowler's TDD explanation](https://martinfowler.com/bliki/TestDrivenDevelopment.html).
- Decompose by business bounded context and keep domain/application independent of adapters; [AWS's DDD and hexagonal architecture guidance](https://docs.aws.amazon.com/prescriptive-guidance/latest/hexagonal-architectures/overview.html) supports this boundary. This does not require introducing a new layer when the current task has no domain behavior.
- Evaluate with actual test outcomes, review findings, context loaded and model usage, following [agent evaluation guidance](https://www.anthropic.com/research/demystifying-evals-for-ai-agents). No estimated token savings are reported as measured savings.

## Operational notes

`python3 tools/devin/install-global.py` links profiles and skills into `~/.config/devin/`. `--check` verifies the installation. Start a new Devin session after changing profiles. The lead reads the selected repository's `AGENTS.md`; ask it to delegate a bounded review or investigation to `portfolio-security` or `portfolio-pr-reviewer` when applicable. Local `.windsurf/rules/` can be read selectively when the repository needs them. Custom profiles are experimental in Devin, so recheck discovery after future upgrades.
