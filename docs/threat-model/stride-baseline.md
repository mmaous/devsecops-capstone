# STRIDE Threat Model & Compliance Baseline

## 1. System Overview & Trust Boundaries

The Payments Platform processes payment card transactions across distinct trust zones. The Cardholder Data Environment (CDE) is segmented to satisfy PCI-DSS v4.0.1 Req 1.2 and DORA Art. 8 requirements.

### Data Flow Diagram (DFD)

```mermaid
flowchart TD
    subgraph ZONE_PUBLIC["Zone 0: Public Untrusted"]
        User["Client Browser / User"]
    end

    subgraph ZONE_EDGE["Zone 1: Edge DMZ (Namespace: edge)"]
        Ingress["Ingress Controller (TLS 1.3 Term)"]
        Frontend["Frontend UI (Nginx Non-Root)"]
    end

    subgraph ZONE_CDE["Zone 2: Cardholder Data Environment (Namespace: payments-cde)"]
        Payments["Payments Service (Spring Boot)"]
        Ledger["Ledger Service (Spring Boot)"]
        DB[("PostgreSQL Database (Encrypted Storage)")]
    end

    subgraph ZONE_TOOLING["Zone 3: Tooling & Control Plane"]
        Vault["HashiCorp Vault (K8s Auth / Dynamic Engine)"]
        Kyverno["Kyverno Admission Controller"]
        ArgoCD["Argo CD (Pull-Based GitOps)"]
        Sonar["SonarQube SAST (OCI Dedicated ARM Instance)"]
    end

    User -->|"HTTPS / POST /api/payments"| Ingress
    Ingress -->|"Internal HTTP"| Frontend
    Frontend -->|"API Proxy /api/payments"| Payments
    Payments -->|"mTLS / HTTP POST /api/ledger"| Ledger
    Payments -->|"JDBC (Dynamic Creds)"| DB
    Ledger -->|"JDBC (Dynamic Creds)"| DB

    Vault -.->|"Sidecar / DB Lease Injection"| Payments
    Vault -.->|"Sidecar / DB Lease Injection"| Ledger
    Kyverno -.->|"verifyImages & PSS Admission"| Payments
    Kyverno -.->|"verifyImages & PSS Admission"| Ledger
    ArgoCD -.->|"Pull GitOps Manifests"| ZONE_CDE
    Sonar -.->|"Quality Gate PR Status"| Payments
```

---

## 2. STRIDE Threat Matrix & Control Mapping

| ID | STRIDE Category | Target / Flow | Threat & Attack Vector | Mitigating DevSecOps Control | PCI-DSS v4.0.1 | DORA (EU 2022/2554) | Milestone |
|:---|:---|:---|:---|:---|:---|:---|:---|
| **T-01** | **Spoofing** | Image Supply Chain | Attacker compromises registry or pushes rogue, malicious image into production. | Keyless container signing with **Cosign** (GitHub OIDC) + **Kyverno `verifyImages`** policy enforcement. | Req 6.5.1 | Art. 9, Art. 13 | Day 3, 5 |
| **T-02** | **Spoofing** | Client $\to$ Ingress | Threat actor impersonates client or MITM attacker intercepts traffic. | Strict **TLS 1.3 encryption** on Ingress via internal CA / cert-manager certificates. | Req 4.2.1 | Art. 9 | Day 1 |
| **T-03** | **Tampering** | CI Pipeline Code | Malicious dependency or workflow tampering via compromised third-party GitHub Actions. | Pinning all GitHub Actions to full **commit SHAs** + least-privilege workflow token `permissions`. | Req 6.3.2, 6.4.1 | Art. 9 | Day 2 |
| **T-04** | **Tampering** | Payments $\to$ Ledger | Attacker on adjacent pod tampers with payment ledger RPC payloads in-flight. | Strict CNI **NetworkPolicies** restricting ledger access solely to Payments pods + cluster pod isolation. | Req 1.2.1 | Art. 8 | Day 6 |
| **T-05** | **Repudiation** | Transaction Processing | Disputed transaction where sender or system denies a charge was posted. | Immutable, append-only **Ledger entries** with timestamps + Kubernetes API **audit logging** (`Metadata` level). | Req 10.2.1, 10.2.2 | Art. 10 | Day 1 |
| **T-06** | **Information Disclosure** | API Responses & Logs | Raw Primary Account Number (PAN) leaked into application logs or API responses. | **PCI-DSS Req 3.4 masking** in DTO layer (`************4444`). Full PAN never persisted or rendered unmasked. | Req 3.3.1, 3.4 | Art. 9 | Done |
| **T-07** | **Information Disclosure** | Secret Storage | Attacker dumps `etcd` or queries K8s Secrets to obtain static database passwords. | **`etcd` encryption at rest** (`k8s:enc:`) + **Vault dynamic database credentials** with short TTLs (1h). | Req 3.6, 8.6.2 | Art. 9 | Day 1, 4 |
| **T-08** | **Information Disclosure** | Source Code Flaws | SQL Injection vulnerability exploited to exfiltrate cardholder transactions. | Static Application Security Testing (**SonarQube**) blocking PRs + Dynamic Application Security Testing (**OWASP ZAP**). | Req 6.2.4, 11.3.1 | Art. 9 | Day 2, 6 |
| **T-09** | **Information Disclosure** | Git Commit History | Developers accidentally commit AWS keys, database passwords, or Stripe API tokens. | Pre-commit and CI automated secret detection (**Gitleaks**) with blocking merge gate. | Req 8.6.2 | Art. 9 | Day 2 |
| **T-10** | **Denial of Service** | CDE Workloads | Compromised or rogue container executes CPU/memory starvation attack, downing payment gateway. | Hard **resource requests & limits** on all pods + namespace `ResourceQuotas` + PSA Restricted baseline. | Req 2.2.1 | Art. 9 | Day 5 |
| **T-11** | **Elevation of Privilege** | Container Runtime | Vulnerable container breakout allows root access to host node kernel and filesystems. | Enforce **Pod Security Standards (Restricted)**: `runAsNonRoot: true`, `readOnlyRootFilesystem: true`, drop `ALL` capabilities. | Req 2.2.4, 7.2 | Art. 9 | Day 5 |
| **T-12** | **Elevation of Privilege** | Lateral Movement | Compromised edge Frontend container pivots across internal network directly to database. | **Default-deny CNI NetworkPolicies** isolating `payments-cde` from `edge`. Only explicit Ingress $\to$ Payments allowed. | Req 1.2.1, 1.3 | Art. 8, Art. 9 | Day 6 |

---

## 3. Residual Risks & Out-of-Scope Lab Assumptions

1. **etcd Encryption Provider**: Lab relies on key-on-disk `EncryptionConfiguration` file (`aescbc`/`secretbox`). Production banking environments mandate a dedicated hardware security module (HSM) or KMS provider (AWS KMS, HashiCorp Vault KMS plugin).
2. **Vault Unsealing**: Vault is deployed in HA/persistent mode using Shamir keys with manual unseal for lab simplicity. Production requires Cloud Auto-Unseal (Transit or Cloud KMS).
3. **Internal mTLS**: Service-to-service traffic within CDE currently relies on CNI NetworkPolicy isolation. Full Linkerd/Istio mTLS mesh is reserved for enterprise post-Day 7 hardening.
