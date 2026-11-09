# ADR 002: Dynamic Secrets Management via HashiCorp Vault

## Status
Accepted

## Context
Under PCI-DSS Req 8.6.2 and SOC 2 CC6.1, static credentials stored in configuration files (`application.yaml`), environment variables, or default base64-encoded Kubernetes Secrets represent critical points of failure. In the event of cluster or node compromise, attackers can extract persistent database credentials.

## Decision
We implement **HashiCorp Vault** with the following capabilities:
1. **Kubernetes Authentication Method**: Pods authenticate to Vault using their projected Kubernetes ServiceAccount tokens.
2. **Database Secrets Engine (PostgreSQL)**: Vault generates short-lived, dynamic database users with 1-hour TTLs on demand for each service instance.
3. **Vault Agent Sidecar Injection**: Credentials are automatically rendered to an in-memory shared volume (`/vault/secrets/`), allowing Spring Boot to consume them without baking credentials into images or manifests.

## Architecture

```mermaid
sequenceDiagram
    autonumber
    actor Pod as Payments Pod (ServiceAccount)
    participant K8s as K8s Token Reviewer
    participant Vault as HashiCorp Vault
    participant DB as PostgreSQL

    Pod->>Vault: Login with Projected ServiceAccount Token
    Vault->>K8s: Validate Token & Namespace
    K8s-->>Vault: Token Valid (payments-cde namespace)
    Vault->>DB: CREATE USER v_app_xxxx WITH PASSWORD '...' VALID UNTIL '...'
    DB-->>Vault: User Created
    Vault-->>Pod: Issue Dynamic Credential Lease (TTL: 1h)
    Pod->>DB: Connect using Lease Credentials
```

## Consequences
- **Positive**: Zero static database passwords in Git, manifests, or `etcd`. Automatic lease expiration mitigates credential leakage.
- **Negative**: Adds dependency on Vault availability; requires sidecar resource allocation (~50m CPU, 64Mi RAM per pod).
