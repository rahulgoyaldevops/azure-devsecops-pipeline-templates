# OWASP DevSecOps Compliance Matrix (Azure Edition)

Maps every automated control in this repository to the **OWASP DevSecOps Guideline**, **NIST SP 800-218 (SSDF)**, and **CIS Microsoft Azure Foundations Benchmark**.

## Automated Security Controls Mapping

| DevSecOps Stage | Control / Tool | OWASP Guideline Ref | NIST SSDF | Template / File | Gate Behavior |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Pre-commit & Secrets** | Gitleaks + TruffleHog | `2-2-1-2` Secrets Management | `PS.1`, `PW.8` | `github-actions/devsecops-security-suite.yml` | **Blocking** |
| **SAST** | Semgrep (`p/default`) | `2-3-1-1` Static Analysis | `PW.7`, `PW.8` | `github-actions/devsecops-security-suite.yml` | **Blocking** |
| **SCA & Supply Chain** | Trivy `fs` + CycloneDX SBOM | `2-3-2-1`, `2-3-6-1` | `PO.3`, `PS.3` | `github-actions/devsecops-security-suite.yml` | **Blocking** (`CRITICAL/HIGH`) + SARIF |
| **Container Security** | Trivy `image` + SARIF | `2-3-3-1` Container Scanning | `PW.8`, `RV.1` | `github-actions/devsecops-security-suite.yml` | **Blocking** (`CRITICAL/HIGH`) |
| **IaC Security (Azure)** | Checkov + Trivy `config` + TFLint | `2-3-4-1` IaC Scanning | `PW.8`, `PO.5` | `github-actions/terraform-devsecops.yml` | **Blocking** |
| **Policy-as-Code** | OPA Rego + Conftest + `opa test` | `3-1-2` Policy-as-Code | `PO.5`, `PW.8` | `policies/terraform-guardrails.rego` | **Blocking** |
| **DAST & API Security** | OWASP ZAP Baseline & OpenAPI | `2-4-2`, `2-4-4` | `PW.8` | `github-actions/dast-owasp-zap.yml` | Configurable (`fail_action: true`) |
| **Identity & Access** | Azure OIDC Workload Identity | `2-3-6-3` CI/CD Security | `PS.1`, `PS.2` | `github-actions/terraform-devsecops.yml` | Passwordless (zero static secrets) |

## Centralized Vulnerability Triage & Remediation SLAs

All scan outputs export **SARIF** to the **GitHub Security tab** (and can be ingested into **DefectDojo** / **Dependency-Track** for enterprise tracking).

| Severity | SLA (Time to Remediate) | CI/CD Gate Action | Exception Process |
| :--- | :--- | :--- | :--- |
| **CRITICAL** | `24 hours` | **Hard Block** (no bypass without CISO/VP approval) | Time-bound risk acceptance (max 7 days) |
| **HIGH** | `7 days` | **Hard Block** (`ignore-unfixed: true`) | Documented PR justification + expiry date |
| **MEDIUM** | `30 days` | Tracked via SARIF / DefectDojo | Backlog ticket with owner |
| **LOW** | `90 days` | Advisory | Periodic dependency maintenance |

## Azure Cloud Security Guardrails

Enforced via **OPA Rego** (`policies/terraform-guardrails.rego`), **Checkov**, and **Azure Policy**:
1. Mandatory governance tags (`Environment`, `Owner`, `CostCenter`) on all taggable Azure resources.
2. No direct Public IP attachment on Azure Network Interfaces (`azurerm_network_interface`).
3. Mandatory HTTPS-only enforcement (`https_traffic_only_enabled = true`) on Azure Storage Accounts.
