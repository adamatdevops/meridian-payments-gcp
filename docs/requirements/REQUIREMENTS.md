# Requirements

Status: Phase 01 approved on 2026-12-02. The original assignment is authoritative. This register separates mandatory assessment requirements from fictional scenario constraints, optional work and review expectations. It does not select a solution architecture.

Sources refer to `.workspace/references/assignment.pdf` v3. "Brief" means the quoted Meridian platform lead statement on page 2.

## Assessment and Process

| ID | Priority | Class | Requirement | Acceptance criterion | Source |
|---|---|---|---|---|---|
| CON-01 | Must | Assessment constraint | Stop at 300 actual work minutes and disclose unfinished work. | Accurate time record and README disclosure. | pp. 1, 5 |
| CON-02 | Must | Assessment constraint | Submit within five calendar days. | Submission occurs within the stated deadline. | p. 1 |
| AI-01 | Must | Assessment deliverable | Use AI and preserve every complete, authentic conversation; redact only credentials or keys. | A session-separated local archive contains the full exchanges and is supplied separately. | p. 4 |
| CLR-01 | Must | Assessment deliverable | Write one concise email to Meridian's platform lead with material questions and objections before design. | Candidate-approved email was completed before design and is supplied separately. | pp. 2-3 |
| CLR-02 | Must | Assessment constraint | Commit the clarification email alone before code and never modify its approved content. | Git history records the standalone content commit; the approved email is retained separately. | pp. 3, 5 |
| ASM-01 | Must | Assessment deliverable | Resolve every clarification and every later assumption with reasoning. | `ASSUMPTIONS.md` traces each clarification and additional assumption. | pp. 3, 5 |

## Demonstration

| ID | Priority | Class | Requirement | Acceptance criterion | Source |
|---|---|---|---|---|---|
| DEM-01 | Must | Assessment requirement | Build a minimal, production-shaped working slice on Google Cloud. | Deployed demonstration works; production omissions are explicit. | pp. 2-3, 6 |
| APP-01 | Must | Assessment requirement | Deploy one containerized HTTP API. | A built container serves the deployed API. | p. 3 |
| ARC-01 | Must | Assessment requirement | Select one suitable Google Cloud compute service and justify it. | README records the selected service and concise rationale. | p. 3 |
| DAT-01 | Must | Assessment requirement | Provision Cloud SQL for PostgreSQL with no public internet reachability. | Instance has no public IP and the application connects privately. | pp. 2-3 |
| DAT-02 | Must | Scenario constraint | Address authorized developer schema migrations without public database exposure. | Assumption and design define a workable private or controlled execution path. | Brief, p. 2 |
| SEC-01 | Must | Assessment requirement | Store a database password and third-party API token in a GCP secret service. | Two non-production secrets exist in GCP and not in source. | pp. 2-3 |
| SEC-02 | Must | Assessment requirement | Read both secrets at runtime under the application's identity. | Runtime identity has scoped access and the application performs real reads. | p. 3 |
| IAC-01 | Must | Assessment requirement | Provision all cloud infrastructure with Terraform; create none manually in the console. | Terraform configuration and state account for every managed resource. | p. 3 |
| IAC-02 | Must | Assessment requirement | Store Terraform state remotely in GCS. | Active Terraform backend uses the Terraform-created GCS bucket. | p. 3 |
| IAC-03 | Must | Security constraint | Keep long-lived credentials out of the repository. | Repository and history scans find no long-lived credentials. | p. 3 |
| API-01 | Must | Assessment requirement | Expose public `GET /health`. | Endpoint is reachable on the submitted public URL. | pp. 3-4 |
| API-02 | Must | Assessment requirement | Return exactly `candidate`, `commit`, `region`, `db` and `secret`. | Contract test verifies the five keys and no extras. | pp. 3-4 |
| API-03 | Must | Assessment requirement | Return the exact submitted full name, deployed short Git SHA and actual region. | Response values match candidate record, deployed revision and resource region. | p. 4 |
| API-04 | Must | Assessment requirement | Return `db: "ok"` only after a successful Cloud SQL query on that request. | Positive and dependency-failure tests prove a live per-request query. | p. 4 |
| API-05 | Must | Assessment requirement | Return `secret: "ok"` only after a successful GCP secret read on that request. | Positive and dependency-failure tests prove a live per-request read. | p. 4 |
| FUT-01 | Should | Scenario consideration | Consider possible future US service without implementing speculative multi-region scope. | Assumptions or review notes identify the production consideration. | Brief, p. 2 |
| CICD-01 | Could | Bonus | On pull requests, authenticate GitHub Actions to GCP and run Terraform plan, or describe the intended pipeline. | Working workflow or concise design description. | p. 4 |

## Submission and Review

| ID | Priority | Class | Requirement | Acceptance criterion | Source |
|---|---|---|---|---|---|
| SUB-01 | Must | Submission | Provide a public repository or grant `gcp-hr@comm-it.cloud` private access. | Reviewer can access the submitted repository. | p. 5 |
| SUB-02 | Must | Submission | Provide the live `/health` URL and keep it running through review. | Endpoint is live at submission and review. | p. 5 |
| SUB-03 | Must | Submission | Grant `gcp-hr@comm-it.cloud` Viewer access to the GCP project. | Reviewer can inspect project resources read-only. | p. 5 |
| SUB-04 | Must | Submission | Keep README under one page and include all specified architecture, operation, AI, time and reflection disclosures. | Rendered README remains under one page and covers every listed item. | p. 5 |
| SUB-05 | Must | Submission | Submit approved clarifications, reasoned assumptions and complete AI transcripts. | Repository contains the public documents; the complete AI transcript is supplied separately. | p. 5 |
| SUB-06 | Must | Lifecycle | Tear down the environment after review. | Candidate-authorized destruction completes after review. | p. 5 |
| REV-01 | Should | Review expectation | Explain production security, performance and availability measures omitted from the POC. | Candidate can describe prioritized production deltas. | p. 6 |
| REV-02 | Should | Review expectation | Understand, explain and modify the submitted Terraform. | Candidate completes walkthrough and can make a small change. | p. 6 |

## Acceptance Interpretations

- "Exactly this JSON shape" means the five named keys and no additional fields; failure values and HTTP status remain an internal assumption.
- The sample response's `europe-west1` value is illustrative. The assignment requires the actual deployment region in the response but does not mandate a specific region or EU residency.
- "Nobody on the internet" means no public Cloud SQL IP or public route, not merely an empty authorized-network list.
- The health check must read at least one GCP-hosted secret per request; the application must be able to read both required secrets at runtime.
- The GCS backend bucket is a sequencing dependency: it must be created before that backend is activated, without a console-created exception.
- The bonus asks for pull-request plan, not unattended apply. Any CI identity must still satisfy the no-long-lived-credentials constraint.
