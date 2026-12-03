<h1 align="center">Meridian Payments Google Cloud POC</h1>

<p align="center">
  <a href="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/code-review.yml"><img alt="Code Review" src="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/code-review.yml/badge.svg?branch=main"></a>
  <a href="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/pre-commit.yml"><img alt="Pre-commit" src="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/pre-commit.yml/badge.svg?branch=main"></a>
  <a href="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/secret-scan.yml"><img alt="Secret Scan" src="https://github.com/adamatdevops/meridian-payments-gcp/actions/workflows/secret-scan.yml/badge.svg?branch=main"></a>
  <br>
  <a href="https://developer.hashicorp.com/terraform/install"><img alt="Terraform" src="https://img.shields.io/badge/Terraform-%E2%89%A51.11-844FBA?logo=terraform&amp;logoColor=white"></a>
  <a href="https://meridian-poc-api-dewttaibka-ew.a.run.app/health"><img alt="Google Cloud" src="https://img.shields.io/badge/Google%20Cloud-Deployed-4285F4?logo=googlecloud&amp;logoColor=white"></a>
  <a href="https://go.dev/"><img alt="Go" src="https://img.shields.io/badge/Go-1.26-00ADD8?logo=go&amp;logoColor=white"></a>
  <a href="https://terragrunt.gruntwork.io/"><img alt="Terragrunt" src="https://img.shields.io/badge/Terragrunt-%E2%89%A51.0-5C4EE5?logo=terragrunt&amp;logoColor=white"></a>
  <a href="https://github.com/adamatdevops/meridian-payments-gcp/actions"><img alt="GitHub Actions" src="https://img.shields.io/badge/GitHub%20Actions-Enabled-2088FF?logo=githubactions&amp;logoColor=white"></a>
</p>

Status: deployed and verified in Google Cloud. Live health endpoint: <https://meridian-poc-api-dewttaibka-ew.a.run.app/health>.

Repository: <https://github.com/adamatdevops/meridian-payments-gcp>.

## Architecture

<p align="center">
  <img src="docs/diagrams/architecture.svg" alt="Meridian Payments Google Cloud architecture" width="900">
</p>

A public Cloud Run service exposes `GET /health`. On every request it runs `SELECT 1` against private-only Cloud SQL for PostgreSQL and reads both Secret Manager values under its dedicated service account.

Cloud Run Direct VPC egress reaches Cloud SQL through a custom VPC and private services access; the database has no public IPv4.

An operator-triggered Cloud Run Job performs idempotent migrations through the same private path with a separate identity. Cloud Run was selected because this small stateless HTTP service needs managed HTTPS and scale-to-zero, while GKE or VMs would add unjustified POC operations.

Terraform owns every cloud resource. Terragrunt coordinates the foundation and service layers, and Go Task provides guarded lifecycle commands. The state bucket is created by Terraform with temporary local state, then that state is migrated to the versioned GCS backend.

Secrets use Terraform and Google-provider write-only arguments so values are not persisted in plan or state.

The POC intentionally uses one zonal `db-f1-micro` instance in `europe-west1`. Production would add validated residency and capacity, regional HA, tested recovery objectives, SLOs/alerts, policy enforcement and controlled promotion. Future US service remains out of scope.

## Operate

Prerequisites: Go 1.26, Terraform 1.11+, Terragrunt 1.0+, Go Task 3, Docker, Google Cloud CLI, `curl` and `jq`.

```sh
task check
export GCP_PROJECT_ID=... TF_STATE_BUCKET=... GCP_REGION=europe-west1
export TF_VAR_database_password=... TF_VAR_third_party_token=...
export GIT_COMMIT="$(git rev-parse --short=7 HEAD)"
export MERIDIAN_IMAGE="europe-west1-docker.pkg.dev/$GCP_PROJECT_ID/meridian-poc-app/api:$GIT_COMMIT"
ALLOW_CLOUD_CHANGES=yes task deploy
task verify
```

`ALLOW_CLOUD_CHANGES=yes` is set only after cloud approval. After review, separately approved teardown uses `ALLOW_DESTROY=yes task destroy`.

The bonus PR pipeline would use GitHub OIDC to repository-restricted Workload Identity Federation, read/plan permissions only, and no pull-request apply; it awaits the final GitHub repository identifiers.

GitHub Actions runs CodeQL with Go checks, a full-history Gitleaks scan, and repository-wide pre-commit hooks without cloud credentials.

## Assignment Flow

<p align="center">
  <img src="docs/diagrams/assignment-flow.svg" alt="Meridian Payments gated assignment delivery flow" width="900">
</p>

Editable hand-drawn Mermaid sources are stored in `docs/diagrams/`.

## AI and Reflection

OpenAI Codex CLI/Desktop and Cursor were used; model identifiers were not exposed consistently. AI generated approximately 95% of implementation code, while the candidate retained requirements, architecture and approval authority.

Notable AI-assisted corrections included rejecting enterprise over-scope, re-auditing an unsupported EU-region implication, replacing an imported ignore list that hid `app/cmd`, and rejecting Terraform 1.5 for write-only secrets.

The complete authentic AI transcript is retained locally and supplied separately with the submission rather than published in the public repository.

Known tracked time is 246 minutes plus earlier uncaptured work; Phase 03 implementation used 58 minutes, Phase 04 cloud work used 53 minutes, final publication used 13 minutes, and quality automation used 60 minutes. The unresolved earlier total remains explicitly disclosed.

Deployment evidence: project `project-9002d9b5-8808-4302-879`, revision `meridian-poc-api-00001-5h7`, commit `2645b61`, image digest `sha256:9dd9f9b4cadcc784276123849a72c6211ea74092f248663a1c381ed0de4aef93`. The live contract, migration job, private-only database, reviewer access and zero-drift plans were verified.

With more time, I would add the repository-specific WIF plan workflow, exercise dependency failure paths, and rehearse restore and migration rollback procedures.
