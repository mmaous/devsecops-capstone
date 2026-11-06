# ADR 001: CI/CD & Security Tooling Selection

## Context
The platform requires a zero-trust deployment pipeline enforcing security scanning and supply-chain integrity without exposing cluster credentials to CI.

## Decisions
1. **Deployment Strategy:** Argo CD (pull-based GitOps). Prevents inbound access from CI runners to the internal cluster.
2. **Registry & Signing:** GitHub Container Registry (GHCR) with Cosign keyless signing via GitHub OIDC.
3. **SAST:** SonarQube Community Build mapped to PR quality gates.
4. **Policy Engine:** Kyverno. Chosen over Gatekeeper for native, simplified `verifyImages` integration with Cosign.
5. **Secrets Management:** HashiCorp Vault with Kubernetes Auth and dynamic PostgreSQL credentials, replacing static etcd Secrets.
