<div align="center">

# 🔒 Azure DevSecOps Pipeline Templates
[![Validate Templates](https://github.com/rahulgoyaldevops/azure-devsecops-pipeline-templates/actions/workflows/validate.yml/badge.svg)](https://github.com/rahulgoyaldevops/azure-devsecops-pipeline-templates/actions/workflows/validate.yml)
[![Azure DevOps](https://img.shields.io/badge/Azure_DevOps-Pipelines-0078D7?style=for-the-badge&logo=azuredevops&logoColor=white)](https://azure.microsoft.com/en-us/products/devops)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI%2FCD-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![Terraform](https://img.shields.io/badge/Terraform-IaC-623CE4?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Security](https://img.shields.io/badge/Security-Shift_Left-c62828?style=for-the-badge&logo=snyk&logoColor=white)](https://snyk.io/)

**Battle-tested, reusable CI/CD pipeline templates for enterprise Azure infrastructure with security baked in at every stage.**

*Built from 14+ years of production delivery experience.*

</div>

---

## 🎯 Why This Exists

> Most teams treat CI/CD as an afterthought — a single YAML file that runs `terraform apply`.
> That breaks in production. This repo provides **enterprise-grade pipeline templates** with
> validation, security scanning, cost estimation, manual approvals, drift detection, and rollback.

## 🏗️ Pipeline Architecture

```
┌─────────────────────────── DevSecOps Pipeline ─────────────────────────────┐
│                                                                             │
│  ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐ │
│  │ VALIDATE │──▶│  BUILD   │──▶│ SECURITY │──▶│ APPROVAL │──▶│  DEPLOY  │ │
│  │          │   │          │   │          │   │          │   │          │  │
│  │ tf fmt   │   │ tf plan  │   │ checkov  │   │ Manual   │   │ tf apply │  │
│  │ tf valid │   │ infracost│   │ tfsec    │   │ Code     │   │ Smoke    │  │
│  │ tflint   │   │ cost est │   │ gitleaks │   │ Owners   │   │ Tests    │  │
│  │          │   │          │   │ trivy    │   │ Review   │   │          │  │
│  └──────────┘   └──────────┘   └──────────┘   └──────────┘   └──────────┘ │
│                                                                     │       │
│                                                              ┌──────▼─────┐ │
│                                                              │  ROLLBACK  │ │
│                                                              │  Template  │ │
│                                                              └────────────┘ │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────────────┐ │
│  │ 🔄 DRIFT DETECTION (Scheduled)                                        │ │
│  │ Runs terraform plan on schedule → Alerts on infrastructure drift      │ │
│  └─────────────────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────────────────┘
```

## 📁 Repository Structure

```
azure-devsecops-pipeline-templates/
│
├── .github/workflows/
│   └── validate.yml                          # YAML, shell, opa check --strict & opa test -v
│
├── azure-devops/templates/                   # Azure DevOps YAML Templates
│   ├── terraform-validate.yml                # Format check + validate + lint
│   ├── terraform-plan.yml                    # Plan + cost estimation
│   ├── terraform-apply.yml                   # Apply with approval gate
│   └── security-scan.yml                     # Gitleaks + Checkov + Trivy + CycloneDX SBOM
│
├── github-actions/                           # Reusable GitHub Actions Workflows (Azure)
│   ├── devsecops-security-suite.yml          # Always-on Secrets, Semgrep SAST, Trivy SCA/Image SARIF & SBOM
│   ├── dast-owasp-zap.yml                    # OWASP ZAP Baseline & OpenAPI DAST scan
│   └── terraform-devsecops.yml               # Azure OIDC Terraform + Checkov + Trivy + OPA Conftest
│
├── policies/
│   ├── terraform-guardrails.rego             # OPA/Rego v1 Azure guardrails
│   └── terraform-guardrails_test.rego        # OPA unit tests (verified in CI)
│
├── scripts/
│   └── drift-check.sh                        # Scheduled Terraform drift check
│
├── docs/
│   ├── BRANCHING_STRATEGY.md                 # Trunk-based branching guide
│   ├── ENTERPRISE_PIPELINE_DESIGN.md         # Enterprise pipeline architecture
│   ├── OWASP_DEVSECOPS_COMPLIANCE_MATRIX.md  # OWASP / NIST SSDF / CIS Azure mapping & SLAs
│   └── THREAT_MODEL_STRIDE.md                # Azure CI/CD supply-chain STRIDE threat model
│
├── azure-pipelines-root.yml
└── README.md
```

## 🔐 OWASP DevSecOps Suite (Azure Edition)

| File | Purpose |
| :--- | :--- |
| [`github-actions/devsecops-security-suite.yml`](github-actions/devsecops-security-suite.yml) | Zero-secret reusable workflow: **Gitleaks + TruffleHog**, **Semgrep SAST**, **Trivy `fs`/container SARIF upload**, **CycloneDX SBOM** |
| [`github-actions/dast-owasp-zap.yml`](github-actions/dast-owasp-zap.yml) | Reusable **OWASP ZAP** DAST Baseline & OpenAPI/Swagger scan with configurable blocking gate |
| [`github-actions/terraform-devsecops.yml`](github-actions/terraform-devsecops.yml) | Azure OIDC Terraform workflow with **Checkov**, **Trivy `config`**, **CycloneDX SBOM**, and **OPA Conftest** |
| [`policies/terraform-guardrails_test.rego`](policies/terraform-guardrails_test.rego) | OPA v1 unit tests validating Azure tagging, no NIC Public IP, and HTTPS-only Storage rules |
| [`docs/OWASP_DEVSECOPS_COMPLIANCE_MATRIX.md`](docs/OWASP_DEVSECOPS_COMPLIANCE_MATRIX.md) | Mapping to **OWASP DevSecOps Guideline**, **NIST SP 800-218 SSDF**, **CIS Azure**, and remediation SLAs |
| [`docs/THREAT_MODEL_STRIDE.md`](docs/THREAT_MODEL_STRIDE.md) | **STRIDE Threat Model** for Azure CI/CD and software supply chain |

## 🛡️ Security Gates

| Stage | Tool | Purpose |
|:--|:--|:--|
| **Pre-commit** | `gitleaks` | Prevent secrets from entering the repo |
| **Lint** | `tflint` | Catch misconfigurations before plan |
| **Static Analysis** | `checkov` | CIS benchmark compliance checks |
| **Static Analysis** | `tfsec` | Terraform-specific security scanning |
| **Container Scan** | `trivy` | Container image vulnerability scanning |
| **Cost Guard** | `infracost` | Block deployments exceeding cost thresholds |
| **Policy Check** | `OPA/Rego` | Custom organizational policy enforcement |
| **Secret Scan** | `gitleaks` | CI-level secret detection |

## 🔄 Branching Strategy

```
main (protected)
  │
  ├── feature/add-nsg-rules ──── PR ──── Code Review ──── Merge
  │     (short-lived)            │
  │                        Auto-triggers:
  │                        ✅ terraform validate
  │                        ✅ tflint
  │                        ✅ checkov scan
  │                        ✅ terraform plan
  │                        ✅ infracost estimate
  │                        ✅ Plan output as PR comment
  │
  └── (merge to main) ──── Auto-triggers:
                            ✅ terraform apply
                            ✅ Smoke tests
                            ✅ Slack/Teams notification
```

**Rules:**
- ❌ No direct pushes to `main`
- ✅ PR mandatory with minimum 2 reviewers
- ✅ CODEOWNERS file for module-level ownership
- ✅ Feature branches are short-lived (< 2 days)
- ✅ Branch auto-delete after merge

## 📊 Drift Detection

```yaml
# Runs every 6 hours — alerts if infrastructure has drifted from Terraform state
schedule:
  - cron: '0 */6 * * *'

# If drift detected → creates GitHub Issue / Teams alert with plan diff
```

## 🚀 Quick Start

```bash
# 1. Copy templates to your repo
cp -r azure-devops/templates/ your-repo/.azure-pipelines/templates/

# 2. Reference in your pipeline
trigger:
  - main
stages:
  - template: templates/terraform-validate.yml
  - template: templates/security-scan.yml
  - template: templates/terraform-plan.yml
  - template: templates/terraform-apply.yml
    parameters:
      environment: 'production'
      approvers: 'platform-team'
```
---

<div align="center">

<sub>Designed & Implemented by <b><a href="https://github.com/rahulgoyaldevops">Rahul Goyal</a></b> — Senior DevOps & Cloud Platform Engineer (14+ Years Total IT)</sub>

<p align="center">
  <a href="https://www.linkedin.com/in/rahulgoyaldevops/" target="_blank">
    <img src="https://img.shields.io/badge/LinkedIn-Connect-0A66C2?style=flat-square&logo=linkedin&logoColor=white" alt="LinkedIn" />
  </a>
  &nbsp;
  <a href="https://github.com/rahulgoyaldevops?tab=repositories" target="_blank">
    <img src="https://img.shields.io/badge/GitHub-Repositories-181717?style=flat-square&logo=github&logoColor=white" alt="GitHub" />
  </a>
</p>

</div>
