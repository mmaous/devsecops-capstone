# ADR 001: CI/CD & Security Tooling Selection

## Status
Accepted

## Context
The Payments Platform operates under zero-trust principles and simulates compliance with PCI-DSS v4.0.1 and DORA. We require automated security controls throughout the software lifecycle without leaking infrastructure credentials to CI runners or running uncontrolled privileged containers in the cluster.

## Decision
We select the following core tooling stack:

1. **Deployment Architecture: Pull-based GitOps (Argo CD)**
   - *Alternative Considered*: Push-based GitHub Actions (`kubectl apply` with cluster kubeconfig).
   - *Justification*: Prevents storing long-lived Kubernetes cluster-admin credentials in GitHub secrets. The cluster securely pulls desired state from Git.
2. **Registry & Image Integrity: GitHub Container Registry (GHCR) + Cosign**
   - *Alternative Considered*: Self-hosted Harbor / static GPG keys.
   - *Justification*: Keyless signing via GitHub OIDC eliminates static private key management and storage risks. Signatures are verified against the Git commit workflow identity.
3. **Static Application Security Testing (SAST): SonarQube Community**
   - *Alternative Considered*: Checkmarx (Commercial).
   - *Justification*: Emulates enterprise SAST quality gates locally and on dedicated infrastructure without commercial licensing costs.
4. **Policy & Admission Engine: Kyverno**
   - *Alternative Considered*: OPA Gatekeeper (Rego).
   - *Justification*: Native Kubernetes CRDs with first-class, declarative `verifyImages` integration for Cosign. Avoids complex Rego coding for signature checks.

## Consequences
- **Positive**: Zero cluster credentials in CI, verifiable software supply chain, automated gatekeeping.
- **Negative**: Argo CD and Kyverno controller overhead (~500MB RAM combined) on resource-constrained lab nodes.
