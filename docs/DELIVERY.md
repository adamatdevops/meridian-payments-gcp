# Delivery Design

Status: Phase 03 local implementation complete; cloud provisioning remains candidate approval-gated.

The material choices are consolidated in `docs/decisions/ARCHITECTURE.md`. Local implementation is authorized; deployment and cloud provisioning remain blocked until the candidate explicitly approves that gate.

## Phase Status

| Phase | Status | Exit evidence |
|---|---|---|
| Discovery and requirements | Complete | Approved requirements, objections and gaps; immutable standalone clarification commit. |
| Architecture | Complete | ADR-01 through ADR-08 and exact candidate name approved. |
| Implementation | Complete | Application, infrastructure code, orchestration and local validation pass. |
| Deployment and cloud changes | Blocked | Separate candidate approval required before provisioning. |
| Submission and teardown | Pending | Live evidence, reviewer access, submission email and later teardown approval. |

## Mandatory Delivery Checklist

- Containerized public HTTP API on one justified Google Cloud compute service.
- Private-only Cloud SQL for PostgreSQL with a workable controlled migration path.
- Database password and third-party token in Secret Manager, read under the application's identity.
- Terraform-managed cloud resources with migrated GCS remote state and no long-lived repository credentials.
- Public `GET /health` with exactly the five required fields and live per-request database and secret checks.
- Focused tests and evidence for the health contract, private database posture and deployed revision metadata.
- README under one page covering architecture, operation, AI use and corrections, actual time and reflection.
- Final `ASSUMPTIONS.md`, complete authentic `AI-LOG.md`, repository access, live URL and project Viewer access.
- Candidate-authorized teardown after the review.

## Gate Order

1. Build and validate locally without cloud changes.
2. Approve cloud provisioning and deployment.
3. Deploy, verify the live contract and collect submission evidence.
4. Approve final submission; keep the environment available through review.
5. Approve and execute teardown after review.

The GitHub Actions Terraform plan is bonus scope and must not displace a mandatory item.
