<h1 align="center">Meridian Payments Google Cloud POC</h1>

<p align="center">
  <a href="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/code-review.yml"><img alt="Code Review" src="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/code-review.yml/badge.svg?branch=main"></a>
  <a href="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/pre-commit.yml"><img alt="Pre-commit" src="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/pre-commit.yml/badge.svg?branch=main"></a>
  <a href="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/secret-scan.yml"><img alt="Secret Scan" src="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/secret-scan.yml/badge.svg?branch=main"></a>
  <a href="https://coderabbit.ai"><img alt="CodeRabbit Pull Request Reviews" src="https://img.shields.io/coderabbit/prs/github/adamatdevops/meridian-payments-gcp?label=CodeRabbit%20Reviews"></a>
  <br>
  <a href="https://developer.hashicorp.com/terraform/install"><img alt="Terraform" src="https://img.shields.io/badge/Terraform-%E2%89%A51.11-844FBA?logo=terraform&amp;logoColor=white"></a>
  <a href="https://meridian-poc-api-dewttaibka-ew.a.run.app/health"><img alt="Google Cloud" src="https://img.shields.io/badge/Google%20Cloud-Deployed-4285F4?logo=googlecloud&amp;logoColor=white"></a>
  <a href="https://go.dev/"><img alt="Go" src="https://img.shields.io/badge/Go-1.26-00ADD8?logo=go&amp;logoColor=white"></a>
  <a href="https://terragrunt.gruntwork.io/"><img alt="Terragrunt" src="https://img.shields.io/badge/Terragrunt-%E2%89%A51.0-5C4EE5?logo=terragrunt&amp;logoColor=white"></a>
  <a href="https://github.com/adamatdevops/meridian-payments-gcp/actions"><img alt="GitHub Actions" src="https://img.shields.io/badge/GitHub%20Actions-Enabled-2088FF?logo=githubactions&amp;logoColor=white"></a>
</p>

A minimal, production-shaped Google Cloud proof of concept for the Commit Google Cloud Architect technical assessment. It demonstrates a public containerized API, private PostgreSQL connectivity, runtime secret access, Terraform-managed infrastructure, controlled schema migration, and automated repository quality controls.

**Status:** deployed and verified in `europe-west1` (Belgium). **Live contract:** <https://meridian-poc-api-dewttaibka-ew.a.run.app/health>.

## Assignment Objectives

| Objective | Technical delivery | Evidence |
|---|---|---|
| Compute and application | Containerized Go HTTP API on Cloud Run with managed HTTPS, dedicated identity, bounded scaling, and scale-to-zero. | Public `GET /health`; deployed revision `meridian-poc-api-00001-5h7`. |
| Data and networking | Cloud SQL for PostgreSQL 16 uses private services access in a custom VPC; public IPv4 is disabled. | Live `SELECT 1` check; instance `meridian-poc-postgres`. |
| Secrets and identity | Database password and third-party token are stored in Secret Manager and read at request time through least-privilege service accounts. | Live reads of both secret versions; no values in source or Terraform state. |
| Infrastructure as code | Terraform owns all resources; Terragrunt coordinates foundation and service layers; state is migrated to a versioned GCS backend. | Both infrastructure layers report zero drift. |
| Health contract | The endpoint returns exactly `candidate`, `commit`, `region`, `db`, and `secret`; dependency status is calculated per request. | Candidate `Adam Keinan`; deployed commit `2645b61`; live database and secret checks return `ok`. |
| Delivery quality | GitHub Actions runs Go/CodeQL review, full-history Gitleaks scanning, and repository-wide pre-commit validation on pull requests and schedules. | Required workflows pass on protected `main`. |

## Architecture

<p align="center">
  <img src="docs/diagrams/architecture.png" alt="Meridian Payments Google Cloud architecture" width="900">
</p>

1. A public Cloud Run service receives `GET /health` and reports the deployed Git SHA and region.
2. Its dedicated service account reads two Secret Manager versions and opens a private Cloud SQL connection through the Cloud SQL Go connector.
3. Cloud Run Direct VPC egress reaches a custom subnet; private services access exposes Cloud SQL only inside the VPC.
4. An operator-triggered Cloud Run Job runs the idempotent migration through the same private path under a separate identity.

Cloud Run was selected over GKE or VMs because the workload is a small stateless HTTP service that benefits from managed HTTPS and scale-to-zero without cluster or host operations.
The POC uses a zonal `db-f1-micro` instance to control evaluation cost; production would require validated residency and capacity, regional HA, tested recovery objectives, SLOs, alerts, policy enforcement, and controlled promotion. Future US expansion remains outside this single-region demonstration.

## Platform and Toolchain

| Tool or service | Function in the stack and assignment |
|---|---|
| [Cloud Run](https://cloud.google.com/run/docs/overview) | Hosts the public API and the controlled migration job; applies separate runtime identities and Direct VPC egress. |
| [Cloud SQL for PostgreSQL](https://cloud.google.com/sql/docs/postgres) | Provides the managed PostgreSQL database with private-only connectivity, backups, and deletion protection. |
| [VPC and private services access](https://cloud.google.com/sql/docs/postgres/about-private-services-access) | Supplies an isolated application subnet and private IP path from Cloud Run to Cloud SQL. |
| [Secret Manager](https://cloud.google.com/secret-manager/docs/overview) | Stores the database password and third-party token; IAM grants resource-level runtime access. |
| [IAM](https://cloud.google.com/iam/docs/overview) | Separates application, migration, deployment, and reviewer permissions using service accounts and predefined roles. |
| [Artifact Registry](https://cloud.google.com/artifact-registry/docs/overview) | Stores the immutable `linux/amd64` application image deployed to Cloud Run. |
| [Cloud Storage](https://cloud.google.com/storage/docs) | Hosts versioned Terraform remote state after the bootstrap state migration. |
| [Terraform](https://developer.hashicorp.com/terraform/docs) and [Google provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs) | Define every Google Cloud resource; ephemeral variables and write-only arguments keep secret values out of plan and state. |
| [Terragrunt](https://terragrunt.gruntwork.io/docs/) | Coordinates foundation and service roots, dependency outputs, shared inputs, plans, applies, and teardown ordering. |
| [Go 1.26](https://go.dev/doc/) | Implements the API, health contract, Cloud SQL checks, Secret Manager reads, migration command, and tests. |
| [Docker](https://docs.docker.com/) and distroless | Build a pinned multi-stage image and run the binaries as a non-root user with a minimal runtime surface. |
| [Task](https://taskfile.dev/) | Exposes guarded lifecycle commands for checks, planning, deployment, verification, and approved teardown. |
| [Google Cloud CLI](https://cloud.google.com/sdk/docs), `curl`, and `jq` | Authenticate local operations, publish images, execute the migration job, and verify the exact live response contract. |
| [GitHub Actions](https://docs.github.com/actions) | Runs pull-request, scheduled, and manual quality workflows without cloud credentials or unattended applies. |
| [CodeQL](https://codeql.github.com/docs/), [Gitleaks](https://github.com/gitleaks/gitleaks), and [pre-commit](https://pre-commit.com/) | Provide static analysis, full-history secret scanning, formatting, linting, and repository hygiene gates. |

## Delivery Progress

| When | Stage | How | Where | Result |
|---|---|---|---|---|
| 2026-12-01 | Discovery and clarification | Classified requirements, objections, gaps, and unresolved customer decisions before design. | `docs/requirements/`, `ASSUMPTIONS.md` | Clarification phase completed before design; email supplied separately. |
| 2026-12-02 | Architecture | Approved eight decisions covering region, compute, networking, database, migrations, secrets, IaC, and optional CI authentication. | `docs/decisions/ARCHITECTURE.md` | Minimal production-shaped architecture authorized. |
| 2026-12-02 | Implementation | Built the Go service, tests, container, Terraform modules, Terragrunt roots, and guarded Task lifecycle. | `app/`, `infra/`, `tasks/` | Local tests, vetting, formatting, validation, image, and security scans passed. |
| 2026-12-02 | Provisioning and deployment | Bootstrapped remote state, applied foundation and service layers, published the image, and executed the migration job. | GCP project `project-9002d9b5-8808-4302-879`, `europe-west1` | Cloud Run revision and private-only Cloud SQL instance deployed. |
| 2026-12-02 | Verification | Exercised the public contract and checked IAM, migration, private database posture, and Terraform drift. | Live endpoint and Google Cloud control plane | Exact five-field response verified; both plans clean. |
| 2026-12-02 to 2026-12-03 | Publication and quality | Published the repository, protected `main`, added CI/security workflows, badges, and architecture diagrams. | GitHub repository and Actions | CodeQL, Go, Gitleaks, and pre-commit checks passing. |

Recorded assignment execution is 300 minutes. The environment remains available for technical review, and teardown is intentionally approval-gated.

## Operate

Prerequisites: Go 1.26, Terraform 1.11+, Terragrunt 1.0+, Task 3, Docker, Google Cloud CLI, `curl`, and `jq`.

```sh
task check
export GCP_PROJECT_ID=... TF_STATE_BUCKET=... GCP_REGION=europe-west1
export TF_VAR_database_password=... TF_VAR_third_party_token=...
export GIT_COMMIT="$(git rev-parse --short=7 HEAD)"
export MERIDIAN_IMAGE="europe-west1-docker.pkg.dev/$GCP_PROJECT_ID/meridian-poc-app/api:$GIT_COMMIT"
ALLOW_CLOUD_CHANGES=yes task deploy
task verify
```

`ALLOW_CLOUD_CHANGES=yes` is used only after cloud-change approval. Post-review teardown additionally requires `ALLOW_DESTROY=yes task destroy`.
The documented bonus plan uses GitHub OIDC with repository-restricted Workload Identity Federation for pull-request `terraform plan`; no long-lived service-account key or pull-request apply is used.

## Assignment Flow

<p align="center">
  <img src="docs/diagrams/assignment-flow.png" alt="Meridian Payments gated assignment delivery flow" width="900">
</p>

Editable Excalidraw sources are stored in `docs/diagrams/`.

## AI-Assisted Engineering

OpenAI Codex CLI/Desktop and Cursor supported requirements analysis, implementation, validation, and review; approximately 95% of implementation code was AI-generated under candidate-owned architecture and approval gates.
Material corrections included rejecting enterprise over-scope, re-auditing an unsupported region assumption, restoring application paths hidden by an imported ignore list, and requiring Terraform support for write-only secret arguments.
The complete authentic transcript is retained locally and supplied separately.
