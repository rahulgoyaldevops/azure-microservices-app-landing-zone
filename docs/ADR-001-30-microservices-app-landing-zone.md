# ADR-001: Azure Application Landing Zone for 30+ Microservices

- **Status:** Accepted
- **Author:** Rahul Goyal

## Decisions
1. **Data-driven Terraform (`for_each` maps):** Adding a new Storage Account, Service Bus queue, or subnet only edits `environments/<env>.tfvars` — zero changes to reusable modules.
2. **Monorepo + `services-catalog.yaml` + Golden Helm Chart:** 30 microservices grouped across 6 bounded domains share one hardened Helm chart. Adding service #31 requires zero pipeline or chart edits.
3. **Build Once, Promote Many:** Docker image built once, scanned by Trivy, CycloneDX SBOM attached, Cosign keyless signed, pushed to ACR, and promoted by immutable `@sha256` digest across `dev` → `test` → `prod`.
4. **Production Approval + Email Notification:** Dedicated `notify-prod-approval` job triggers an Azure Logic App HTTP email alert before the GitHub `production` Environment manual approval gate.
5. **Non-prod Cost Control:** AKS Spot node pools in `dev` (`10.103.0.0/16`) and `test` (`10.102.0.0/16`); multi-zone regular pools in `prod` (`10.101.0.0/16`).
