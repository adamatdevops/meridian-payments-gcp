# Subject: Meridian GCP evaluation - clarifications before design

To: Meridian Platform Lead

Hi,

Thank you for the brief. Before I design the three-week evaluation, I need to confirm a few material boundaries and challenge two requested patterns.

**Q1 - Data and location.** Will the evaluation use synthetic, non-sensitive data only? Please confirm the required EU location and whether possible US service is a future design consideration rather than part of this proof of concept.

**Q2 - Network.** Cloud SQL private connectivity does not require the default VPC specifically. I would not use the default auto-mode network solely on that premise; I propose a minimal custom network with no public database IP unless you have an existing network constraint that must be represented.

**Q3 - CI identity.** I would not store a service-account JSON key in GitHub. It is a long-lived credential and conflicts with the security objective. If the optional pipeline is included, I propose GitHub OIDC with Google Cloud Workload Identity Federation, restricted to the intended repository and permissions.

**Q4 - Schema migrations.** The Cloud SQL Auth Proxy secures connections but does not create a route from a laptop to a private address. Do developers already have private connectivity to GCP? If not, is running migrations from a controlled workload inside GCP acceptable instead of direct laptop access?

**Q5 - Evaluation service levels.** Are any availability or recovery objectives mandatory during the evaluation, or may I use a cost-conscious POC configuration and document the additional controls required for production?

I will record defensible assumptions for any unanswered points before presenting the architecture.

Regards,

Google Cloud Architect, Commit Delivery Team
