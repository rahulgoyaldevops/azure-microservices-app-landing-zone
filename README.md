<div align="center">

# 🚀 Azure Microservices Application Landing Zone (30 Services)

[![CI](https://github.com/rahulgoyaldevops/azure-microservices-app-landing-zone/actions/workflows/ci-validate.yml/badge.svg)](https://github.com/rahulgoyaldevops/azure-microservices-app-landing-zone/actions/workflows/ci-validate.yml)
[![Azure](https://img.shields.io/badge/Microsoft_Azure-0078D4?style=flat-square&logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/)
[![Terraform](https://img.shields.io/badge/Terraform-Reusable_Modules-623CE4?style=flat-square&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Kubernetes](https://img.shields.io/badge/AKS-30_Microservices-326CE5?style=flat-square&logo=kubernetes&logoColor=white)](https://azure.microsoft.com/en-us/products/kubernetes-service/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)

**Production-grade Azure Application Landing Zone hosting 30 microservices across 6 bounded domains — with reusable data-driven Terraform, hardened Docker images, ACR + Cosign supply chain, progressive rolling promotion (`dev` → `test` → `prod`), email-triggered manual approval gate, and dedicated healthcheck monitoring.**

</div>

---

## 🏗️ Architecture

```mermaid
flowchart TB
  subgraph EDGE["Edge & Security"]
    WAF["Azure Front Door / WAF"] --> APIM["Azure API Management"]
  end
  subgraph SPOKE["Application Landing Zone Spoke (dev / test / prod)"]
    AKS["Private AKS Cluster<br/>(Spot in non-prod • Multi-Zone in prod)"]
    ACR["ACR (Admin Disabled, Cosign Signed)"]
    KV["Azure Key Vault (RBAC + CSI Driver)"]
    DATA["Data Tier (for_each: Storage & Service Bus)"]
  end
  subgraph OPS["Observability & Healthcheck"]
    HC["healthcheck-aggregator<br/>(polls all 29 services)"]
    MON["Log Analytics + Azure Monitor Action Groups (Email)"]
  end
  WAF --> APIM --> AKS
  AKS --> ACR
  AKS --> KV
  AKS --> DATA
  HC --> MON
```

## 📦 30 Microservices (6 Bounded Domains)

Defined centrally in [`services-catalog.yaml`](services-catalog.yaml):

| Domain | Count | Services |
| :--- | :---: | :--- |
| **Core Platform & Identity** | 5 | `api-gateway-bff`, `auth-service`, `rbac-service`, `tenant-service`, `audit-log-service` |
| **Customer & Catalog** | 5 | `user-profile`, `address-service`, `catalog-service`, `search-service`, `media-service` |
| **Orders & Commerce** | 6 | `cart-service`, `order-service`, `pricing-service`, `discount-service`, `inventory-service`, `fulfillment-service` |
| **Payments & Billing** | 4 | `payment-orchestrator`, `invoice-service`, `refund-service`, `ledger-service` |
| **Notifications & Integrations** | 5 | `email-service`, `sms-service`, `push-service`, `webhook-dispatcher`, `erp-connector` |
| **Platform Health & Ops** | 5 | **`healthcheck-aggregator`**, `synthetic-probe`, `metrics-collector`, `alert-router`, `feature-flag-service` |

Every service ships with:
- Hardened multi-stage `Dockerfile` (non-root `uid=10001`, Debian security upgrades, minimal runtime)
- `/healthz`, `/readyz`, `/metrics`, and `/api/v1/info` endpoints
- Shared **golden Helm chart** ([`charts/microservice-golden`](charts/microservice-golden)) with `RollingUpdate` (`maxUnavailable: 0`), HPA, PDB, and Key Vault CSI support

## ⚙️ Generic, Zero-Impact Terraform

| Environment | VNet CIDR | AKS Compute | Storage Replication |
| :--- | :---: | :--- | :---: |
| **`dev`** | `10.103.0.0/16` | Spot pool (`Standard_D4s_v5`) | `LRS` |
| **`test`** | `10.102.0.0/16` | Spot pool (`Standard_D4s_v5`) | `LRS` |
| **`prod`** | `10.101.0.0/16` | Multi-Zone HA (`Standard_D8s_v5`) | `ZRS` |

Add a new Storage Account, Service Bus queue, or subnet **without touching any module code** — only add an entry in `infra/terraform/environments/<env>.tfvars`.

## 🔄 CI/CD Flow (`build-and-promote.yml`)
1. **Build & Supply Chain:** Docker build → Trivy CVE gate (`CRITICAL/HIGH`) → Syft CycloneDX SBOM → Cosign keyless sign → Push to ACR via **Azure OIDC**
2. **DEV:** `helm upgrade --atomic` rolling update + OWASP ZAP DAST baseline
3. **TEST:** Promote the **exact same `@sha256` digest** (never rebuilt)
4. **Email Approval Trigger:** Sends deployment summary + approve URL via Azure Logic App webhook (`APPROVAL_EMAIL_LOGIC_APP_URL`)
5. **PROD:** GitHub `production` Environment **manual approval gate** → Kyverno verifies Cosign signature → Rolling upgrade + automated `helm rollback` on failure

---

<sub>Designed & Implemented by <b><a href="https://github.com/rahulgoyaldevops">Rahul Goyal</a></b> — Senior / Lead DevSecOps Engineer (14+ Years Enterprise IT)</sub>
