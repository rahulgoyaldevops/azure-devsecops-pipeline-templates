# CI/CD & Azure Cloud Supply-Chain Threat Model (STRIDE)

Reference threat model aligned with **OWASP DevSecOps Guideline `2-1-1` (Threat Modeling)** for Azure Terraform, container, and AKS delivery pipelines.

| STRIDE Category | Threat Scenario | Existing Mitigation in This Repo | Residual Control / Roadmap |
| :--- | :--- | :--- | :--- |
| **Spoofing** | Stolen long-lived Azure Service Principal secret | Passwordless **Azure OIDC Workload Identity Federation** (`id-token: write`) | Conditional Access & federated subject restrictions per branch/env |
| **Tampering** | Compromised third-party GitHub Action tag (`@main`/`@master`) | Explicit release tag pinning (`trivy-action@v0.36.0`, `trufflehog@v3.101.0`) | Dependabot weekly action updates + SHA pinning |
| **Repudiation** | Unaudited infra or policy changes | PR-driven workflow, `CODEOWNERS`, squash-merge history, CycloneDX SBOM artifacts | Immutable Azure Storage audit logs + signed commits |
| **Information Disclosure** | Hardcoded secrets, keys, or `.tfstate` leaked to Git | **Gitleaks + TruffleHog** in CI, strict `.gitignore`, Azure Remote Backend | GitHub Secret Scanning push protection |
| **Denial of Service** | Publicly exposed Azure NICs or unpatched container CVEs | **OPA Rego** blocks NIC Public IPs; **Trivy** blocks `CRITICAL/HIGH` CVEs | Azure Front Door / WAF + DDoS Protection Standard |
| **Elevation of Privilege** | Over-permissioned `GITHUB_TOKEN` or HTTP storage traffic | Top-level least-privilege `permissions: contents: read`; OPA enforces HTTPS-only | Azure PIM (just-in-time RBAC) + Kyverno admission policies |
