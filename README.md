# DevSecOps Payments Platform

A zero-trust payments platform built to figure out what real banking-grade DevSecOps looks like when you actually have to run it yourself—no enterprise licenses, no hand-waving.

## What's Going On Here?

Instead of just checking compliance boxes on paper, this repo simulates a regulated Cardholder Data Environment (PCI-DSS v4.0.1 & DORA) from the ground up:

- **The Apps**: A lightweight React frontend talking to two Spring Boot microservices (`payments-service` and `ledger-service`) with a PostgreSQL backend. Nothing fancy, just enough business logic to process transactions and mask credit card numbers properly.
- **Cluster Hardening**: Running on a multi-node Kubernetes cluster with `etcd` encryption at rest, API server audit trails logging metadata (no credential leaks), and Pod Security Standards keeping containers out of root privileges.
- **Zero-Trust Pipeline**: Pull-based GitOps (Argo CD), keyless image signing via Cosign + GitHub OIDC, dynamic short-lived database credentials via HashiCorp Vault, and Kyverno admission policies blocking anything unsigned or misconfigured.
- **Proof Over Promises**: Every control in the threat model has a corresponding screenshot, audit log, or test script saved in `evidence/`. If a policy claims to drop unauthorized traffic or block an unsigned image, there's proof of it breaking right beside it.

> **Note**: This is an architectural lab using synthetic test card numbers and dummy credentials. Not a real bank, not certified, just good engineering.
