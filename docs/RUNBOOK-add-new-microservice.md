# Runbook: Adding Microservice #31 (Zero Existing Code Impact)

1. Copy any existing service folder:
   `cp -r services/customer-catalog/catalog-service services/<domain>/<new-service>`
2. Update `SERVICE_NAME`, `DOMAIN`, and `values.yaml`.
3. Register one entry in `services-catalog.yaml`.
4. Open a Pull Request — `ci-validate.yml` automatically validates the new service, compiles Python, runs Gitleaks, Terraform, and OPA tests.
5. Trigger `build-and-promote.yml` with `service_name: <new-service>` to build, sign, push to ACR, roll out to `dev` → `test`, email approvers, and deploy to `prod` after approval.
