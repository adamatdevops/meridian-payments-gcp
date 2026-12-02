# Proposed Architecture Decisions

Status: ADR-01 through ADR-08 approved on 2026-12-02. Local implementation is authorized; cloud changes remain separately approval-gated.

## Decision Summary

| ID | Status | Proposed decision | Rationale and trade-off |
|---|---|---|---|
| ADR-01 | Approved 2026-12-02 | Deploy in `europe-west1` (Belgium). | This is an explicit project assumption, not an assignment mandate. It aligns with the fictional EU footprint, is supported by Cloud Run and Cloud SQL, uses Cloud Run Tier 1 pricing, and matches the sample response. A production selection would require measured latency and residency validation. |
| ADR-02 | Approved 2026-12-02 | Run the public API on Cloud Run. | A stateless HTTP service fits Cloud Run directly, gains a dedicated service identity and scales to zero. GKE or managed VMs would add unjustified operational scope. |
| ADR-03 | Approved 2026-12-02 | Use one custom-mode VPC, Cloud Run Direct VPC egress and Cloud SQL private services access; disable Cloud SQL public IPv4. | Direct VPC egress avoids a connector. Private services access is sufficient for this single-VPC POC; Private Service Connect would add flexibility that is not required here. |
| ADR-04 | Approved 2026-12-02 | Use a single-zone, small Cloud SQL for PostgreSQL instance with automated backups, deletion protection and no HA replica. | This keeps evaluation cost proportionate while preserving basic recoverability safeguards. Regional HA, stronger sizing, PITR policy and tested recovery remain production deltas. |
| ADR-05 | Approved 2026-12-02 | Execute schema migrations as an operator-triggered Cloud Run Job using the same private network path and a dedicated migration identity. | This provides controlled in-GCP execution without exposing the database or building laptop VPN access. Execution remains explicit rather than automatic on every deployment. |
| ADR-06 | Approved 2026-12-02 | Store both values in Secret Manager and grant the runtime identity access only to those secrets. Use Terraform write-only arguments for secret versions and the SQL user password. | Runtime access uses identity rather than embedded values, and write-only provider arguments keep supplied secret data out of Terraform plan and state. |
| ADR-07 | Approved 2026-12-02 | Use Terraform plus the approved thin Terragrunt and Go Task layers. Bootstrap a versioned, access-controlled GCS state bucket with Terraform, then migrate state. | This satisfies the Terraform-only resource requirement while handling the backend creation dependency explicitly. Terragrunt coordinates dependencies; it does not replace Terraform ownership. |
| ADR-08 | Approved 2026-12-02 | Implement optional GitHub pull-request planning only if the time budget permits, using OIDC Workload Identity Federation restricted by immutable repository identifiers. | This meets the bonus without a long-lived key or an unattended apply path. Documentation is acceptable if implementation would threaten mandatory scope. |

## Runtime Shape

1. A public Cloud Run service receives `GET /health`.
2. Its dedicated service account reads a Secret Manager secret on that request.
3. Direct VPC egress routes the private database connection through the custom VPC.
4. Cloud SQL exposes only a private address through private services access.
5. A separate Cloud Run Job uses the same private path for operator-triggered migrations.

## Production Deltas

- Validate latency, residency, capacity and regional strategy against real customer requirements.
- Add regional database HA, tested recovery objectives and cross-region recovery where justified.
- Add formal SLOs, alerts, security policy enforcement and controlled delivery promotion.
- Reassess Private Service Connect if multiple VPCs, projects or organizations need database access.

## Authoritative References

- [Cloud Run Direct VPC egress](https://cloud.google.com/run/docs/configuring/vpc-direct-vpc)
- [Cloud Run locations](https://cloud.google.com/run/docs/locations)
- [Cloud SQL private IP options](https://cloud.google.com/sql/docs/postgres/private-ip)
- [Cloud SQL private services access](https://cloud.google.com/sql/docs/postgres/about-private-services-access)
- [Cloud SQL locations](https://cloud.google.com/sql/docs/postgres/locations)
- [Workload Identity Federation for deployment pipelines](https://cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines)
- [Google provider write-only arguments](https://registry.terraform.io/providers/hashicorp/google/latest/docs/guides/using_write_only_arguments)
