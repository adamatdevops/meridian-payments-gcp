# Meridian Payments Google Cloud POC

Status: implemented and validated locally; cloud provisioning and the live URL await explicit approval.

## Architecture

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

## AI and Reflection

OpenAI Codex CLI/Desktop and Cursor were used; model identifiers were not exposed consistently. AI generated approximately 95% of implementation code, while the candidate retained requirements, architecture and approval authority.

Notable corrections are preserved in `AI-LOG.md`: enterprise over-scope was rejected at line 11797; an unsupported EU-region implication was challenged and re-audited at line 12281.

At line 12517, implementation validation replaced an imported ignore list that hid `app/cmd`; the same session also rejected Terraform 1.5 for write-only secrets.

Known tracked time before implementation is 62 minutes plus earlier uncaptured work; the final implementation duration will be recorded in `.workspace/TIMELOG.md` before submission.

With more time, I would deploy and capture live evidence, add the repository-specific WIF plan workflow, exercise failure paths against real GCP dependencies, and rehearse restore and migration rollback procedures.
