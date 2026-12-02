# Assumptions

Status: Candidate-approved Phase 02 baseline. ADR-01 through ADR-08 and the exact candidate name are approved. Implementation is authorized; cloud changes remain separately gated.

## Clarification Resolutions

| Ref | Decision without customer response | Reasoning |
|---|---|---|
| Q1 | Use synthetic, non-sensitive data in one EU region. Treat possible US service as a future consideration only. | The assignment does not mandate an EU region; this conservative choice aligns with the fictional company's Lithuanian and German footprint without introducing payment data, residency analysis or speculative multi-region scope. |
| Q2 | Do not use the default VPC. Use a dedicated custom-mode VPC and a private database connectivity pattern selected in the architecture record. | Cloud SQL private connectivity requires a supported network path, not the default network specifically. A dedicated network provides clearer isolation with little additional POC scope. |
| Q3 | Do not create or store a service-account key. If the optional GitHub workflow is implemented, use repository-restricted OIDC Workload Identity Federation and short-lived credentials for pull-request plans only. | This meets the no-long-lived-credentials constraint and avoids unattended apply scope. |
| Q4 | Assume developers have no existing private path from laptops to the VPC. Run schema migrations from a controlled workload inside GCP rather than exposing Cloud SQL or adding VPN infrastructure. | The Cloud SQL Auth Proxy does not create private network reachability, and a VPN would be disproportionate for this evaluation. |
| Q5 | Use a cost-conscious, single-region POC with useful native logs and metrics. Do not claim production availability; document the omitted production controls. | No availability or recovery objective was supplied, and the assignment explicitly does not require a production-ready environment. |

## Additional Assumptions

| ID | Assumption | Reasoning or required confirmation |
|---|---|---|
| A-01 | The health response candidate value is exactly `Adam Keinan`. | The candidate confirmed this is the exact submitted name on 2026-12-02. |
| A-02 | A successful `/health` response uses HTTP 200 and exactly the five required keys; a failed dependency check uses HTTP 503 with the same keys and a non-`ok` value for the failed check. | This preserves the exact response shape while making dependency failure observable. |
| A-03 | The database password and third-party token are synthetic values supplied at deployment and never committed. | Real credentials and payment data are unnecessary for the demonstration. |
| A-04 | The application must read both secrets under its runtime identity; `/health` performs a real Secret Manager read on every request and a real database query on every request. | This directly satisfies the runtime identity and health-contract requirements without hardcoded status values. |
| A-05 | The GCS backend is bootstrapped with Terraform using temporary local state, then the state is migrated to the created bucket. | A backend bucket must exist before Terraform can initialize that backend; no console-created exception is needed. |
| A-06 | Cloud provisioning, deployment, reviewer access and teardown remain separately approval-gated. | Implementation authorization permits local build and validation but does not override the engineering charter's cloud-change gate. |
| A-07 | Terraform 1.11 or newer and Google provider 7.24 or newer are required. | The approved write-only secret and SQL password arguments are unavailable in the repository's older local Terraform/provider combination. |
| A-08 | The optional GitHub pull-request plan is documented rather than implemented before a repository and immutable GitHub identity are known. | A secure WIF trust policy cannot be completed correctly without the final repository owner/name and numeric repository identifiers; mandatory delivery takes priority. |
