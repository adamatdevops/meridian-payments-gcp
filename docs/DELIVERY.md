# Delivery Design

Status: Phase 04 deployment complete and verified; final submission remains candidate approval-gated.

The material choices are consolidated in `docs/decisions/ARCHITECTURE.md`. The candidate approved cloud provisioning and deployment on 2026-12-02.

## Phase Status

| Phase | Status | Exit evidence |
|---|---|---|
| Discovery and requirements | Complete | Approved requirements, objections and gaps; immutable standalone clarification commit. |
| Architecture | Complete | ADR-01 through ADR-08 and exact candidate name approved. |
| Implementation | Complete | Application, infrastructure code, orchestration and local validation pass. |
| Deployment and cloud changes | Complete | Live contract, migration, private database, reviewer IAM and clean plans verified. |
| Submission and teardown | Pending | Repository remote, submission approval and later teardown approval. |

## Live Evidence

- Project: `project-9002d9b5-8808-4302-879`; region: `europe-west1`.
- Endpoint: <https://meridian-poc-api-dewttaibka-ew.a.run.app/health>.
- Revision: `meridian-poc-api-00001-5h7`; deployed commit: `2645b61`.
- Image digest: `sha256:9dd9f9b4cadcc784276123849a72c6211ea74092f248663a1c381ed0de4aef93`.
- Migration execution `meridian-poc-migration-8w7pt` completed successfully.
- Cloud SQL `meridian-poc-postgres` has private address `10.102.189.3` and public IPv4 disabled.
- `group:gcp-hr@comm-it.cloud` has `roles/viewer`; both Terraform layers report no changes.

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
2. Approve cloud provisioning and deployment. Complete.
3. Deploy, verify the live contract and collect submission evidence. Complete.
4. Configure the intended Git remote and approve final submission; keep the environment available through review.
5. Approve and execute teardown after review.

The GitHub Actions Terraform plan is bonus scope and must not displace a mandatory item.
