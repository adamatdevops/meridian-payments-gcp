# Delivery Design

Status: Phase 05 submission package published; final email handoff is ready.

The material choices are consolidated in `docs/decisions/ARCHITECTURE.md`. The candidate approved cloud provisioning and deployment on 2026-12-02.

## Phase Status

| Phase | Status | Exit evidence |
|---|---|---|
| Discovery and requirements | Complete | Approved requirements, objections and gaps; immutable standalone clarification commit. |
| Architecture | Complete | ADR-01 through ADR-08 and exact candidate name approved. |
| Implementation | Complete | Application, infrastructure code, orchestration and local validation pass. |
| Deployment and cloud changes | Complete | Live contract, migration, private database, reviewer IAM and clean plans verified. |
| Submission | Ready | Public repository, live URL and reviewer GCP access verified. |
| Teardown | Pending | Keep the environment live through review; later teardown approval is required. |

## Live Evidence

- Project: `project-9002d9b5-8808-4302-879`; region: `europe-west1`.
- Endpoint: <https://meridian-poc-api-dewttaibka-ew.a.run.app/health>.
- Revision: `meridian-poc-api-00001-5h7`; deployed commit: `2645b61`.
- Image digest: `sha256:9dd9f9b4cadcc784276123849a72c6211ea74092f248663a1c381ed0de4aef93`.
- Migration execution `meridian-poc-migration-8w7pt` completed successfully.
- Cloud SQL `meridian-poc-postgres` has private address `10.102.189.3` and public IPv4 disabled.
- `group:gcp-hr@comm-it.cloud` has `roles/viewer`; both Terraform layers report no changes.

## Publication Evidence

- Public repository: <https://github.com/adamatdevops/meridian-payments-gcp>.
- Publication merge `012ce46d333ab52fa288b2e97146b4dee815e4fc` preserves the repository's initial MIT license without rewriting history; tag `submission-v1` identifies the final package.
- Gitleaks scanned all 15 commits with no leaks; GitHub reports zero secret-scanning alerts.
- Secret scanning, push protection, Dependabot security updates and protected `main` are enabled.
- Pull request [#2](https://github.com/adamatdevops/meridian-payments-gcp/pull/2) adds passing CodeQL, Go, Gitleaks and pre-commit workflows; explicit merge approval was granted.

## Mandatory Delivery Checklist

- Containerized public HTTP API on one justified Google Cloud compute service.
- Private-only Cloud SQL for PostgreSQL with a workable controlled migration path.
- Database password and third-party token in Secret Manager, read under the application's identity.
- Terraform-managed cloud resources with migrated GCS remote state and no long-lived repository credentials.
- Public `GET /health` with exactly the five required fields and live per-request database and secret checks.
- Focused tests and evidence for the health contract, private database posture and deployed revision metadata.
- README under one page covering architecture, operation, AI use and corrections, actual time and reflection.
- Final `ASSUMPTIONS.md`, separately supplied authentic AI transcript, repository access, live URL and project Viewer access.
- Candidate-authorized teardown after the review.

## Gate Order

1. Build and validate locally without cloud changes.
2. Approve cloud provisioning and deployment. Complete.
3. Deploy, verify the live contract and collect submission evidence. Complete.
4. Configure the intended Git remote and approve final submission; keep the environment available through review. Complete.
5. Approve and execute teardown after review.

The GitHub Actions Terraform plan is bonus scope and must not displace a mandatory item.
