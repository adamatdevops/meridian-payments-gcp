# Architectural Objections

Status: Phase 01 approved on 2026-12-02. These are the material objections raised by the fictional brief; approved dispositions are resolved in `ASSUMPTIONS.md` and do not by themselves authorize the proposed architecture.

## OBJ-01: Default VPC Is Not Required

**Brief:** Use the default VPC because Cloud SQL private IP requires the application and database to use the same VPC.

**Objection:** Private Cloud SQL connectivity requires a supported network path, not the default network specifically. Private services access associates Cloud SQL with a selected consumer VPC; Private Service Connect can support multiple consumer VPCs.

Google's default VPC is auto mode with pre-populated firewall rules, while custom mode is more flexible and better suited to production-shaped design.

The stated premise therefore does not justify accepting the default network.

**Disposition:** Reject the default-VPC mandate. Select the smallest suitable private connectivity pattern during the approved architecture phase.

**Sources:** [Cloud SQL private IP options](https://cloud.google.com/sql/docs/postgres/private-ip), [private services access](https://cloud.google.com/sql/docs/postgres/about-private-services-access), [VPC network types](https://cloud.google.com/vpc/docs/vpc).

## OBJ-02: Long-Lived GitHub Credential

**Brief:** Store a service-account JSON key as a GitHub secret for Terraform apply.

**Objection:** A service-account key is long-lived and conflicts with the assessment's explicit credential constraint. Google recommends Workload Identity Federation for deployment pipelines so GitHub OIDC tokens can obtain short-lived credentials without a stored service-account key.

**Disposition:** Reject the JSON-key pattern. If the bonus pipeline is implemented, use narrowly scoped federation and least privilege.

**Sources:** [Workload Identity Federation for deployment pipelines](https://cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines), [service accounts in pipelines](https://cloud.google.com/iam/docs/best-practices-for-using-service-accounts-in-deployment-pipelines).

## OBJ-03: Laptop Migrations Need a Network Path

**Brief:** Keep Cloud SQL off the internet while developers run migrations from laptops.

**Objection:** The Cloud SQL Auth Proxy authenticates and encrypts a connection but does not create network reachability. A proxy using private IP must already have access to the connected VPC. Direct laptop migrations therefore require an existing private path such as VPN.

Alternatively, migrations must run from a controlled workload that has private connectivity.

**Disposition:** Preserve the no-public-IP requirement and clarify the acceptable migration execution path.

**Sources:** [Cloud SQL Auth Proxy behavior](https://cloud.google.com/sql/docs/postgres/sql-proxy), [private services access connectivity](https://cloud.google.com/sql/docs/postgres/configure-private-services-access).

## OBJ-04: Production-Shaped Is Not Production-Ready

**Brief:** The three-week proof of concept should reflect the production target.

**Objection:** The assignment explicitly removes any requirement to guarantee a secure, highly available or high-performance production environment. Treating the POC as production-ready would add unsupported scope and misrepresent its validation.

**Disposition:** Implement only the controls needed for a secure working demonstration. Document important production deltas for the review.

**Source:** Assignment pp. 2, 3 and 6.
