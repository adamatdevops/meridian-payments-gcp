# Requirements Gaps

Status: Phase 01 approved on 2026-12-02. Customer-facing gaps are resolved in `ASSUMPTIONS.md`; remaining implementation dependencies stay open until their approval gates are reached.

## Customer-Facing

| ID | Missing or ambiguous information | Why it matters | Email reference |
|---|---|---|---|
| GAP-C01 | Evaluation data sensitivity, required EU location and whether US service is only future scope. | Resolved in `ASSUMPTIONS.md` Q1; exact EU region remains at the architecture approval gate. | Q1 |
| GAP-C02 | Whether developers already have private connectivity from laptops to GCP. | Resolved in `ASSUMPTIONS.md` Q4 by assuming no private laptop path and using controlled in-GCP migrations. | Q4 |
| GAP-C03 | Whether any availability or recovery objective is mandatory during the three-week evaluation. | Resolved in `ASSUMPTIONS.md` Q5 as a cost-conscious POC with documented production deltas. | Q5 |

## Internal and Assessment

| ID | Gap or dependency | Required resolution |
|---|---|---|
| GAP-I01 | Candidate's exact submitted full name is not recorded. | Confirm `Adam Keinan` at the architecture gate before implementation. |
| GAP-I02 | `/health` failure body, HTTP status and timeout are unspecified. | Failure shape and status are resolved in `ASSUMPTIONS.md` A-02; timeout remains an implementation detail. |
| GAP-I03 | The GCS backend bucket must pre-exist backend initialization. | Bootstrap and state migration are resolved in `ASSUMPTIONS.md` A-05 and proposed in ADR-07. |
| GAP-I04 | Initial synthetic values and ownership for both secrets are unspecified. | Synthetic inputs are resolved in `ASSUMPTIONS.md` A-03; write-only handling is proposed in ADR-06. |
| GAP-I05 | No Git remote exists, but repository and reviewer access are mandatory submissions. | Resolved with the public repository `https://github.com/adamatdevops/meridian-payments-gcp`. |
| GAP-I06 | Actual work time before the first known nine-minute entry is unknown. | Candidate reconstructs if possible; otherwise disclose the uncertainty honestly. |
| GAP-I07 | The original Codex Desktop transcript was not previously present in `AI-LOG.md`. | Preserve the complete retrieved conversation and continue logging every session. |

## Acceptance Ambiguities

- The public health endpoint has an exact success shape, but the assignment does not define failure semantics or require authentication.
- Developer migrations are a scenario requirement, but the assignment does not require implementing enterprise remote-access infrastructure for the POC.
- The customer requests CI apply, while the assessed bonus is pull-request plan. Unattended apply is not a mandatory deliverable.
- Viewer access, repository visibility and teardown timing are submission tasks, not customer discovery questions.
