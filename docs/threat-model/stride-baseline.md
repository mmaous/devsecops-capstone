# STRIDE Threat Model

## 1. Design Decisions (ADRs)

| Decision | Alternative Considered | Justification |
| :--- | :--- | :--- |
| **Pull-based GitOps (Argo CD)** | Push-based CI/CD (GitHub Actions) | Eliminates the need to store cluster admin credentials in GitHub. |
| **Kyverno** | OPA Gatekeeper | Native, simpler integration for verifying Cosign image signatures. |
| **SonarQube** | Checkmarx | Simulates enterprise SAST quality gates locally without a paid license. |


## 2. Threat Mitigations
| Threat | Attack Vector | DevSecOps Control Implemented |
| :--- | :--- | :--- |
| **Supply Chain Tampering** | Malicious image pushed to registry | Cosign keyless signing + Kyverno `verifyImages` admission control. |
| **Credential Theft** | Reading static Secrets in etcd | HashiCorp Vault dynamic database credentials with short TTLs. |
| **Lateral Movement** | Compromised frontend attacks DB | Default-deny NetworkPolicies isolating the Cardholder Data Environment. |
