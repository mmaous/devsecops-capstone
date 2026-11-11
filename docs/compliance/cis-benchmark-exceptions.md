# CIS Kubernetes Benchmark: Security Exceptions & Remediation Register

## 1. Executive Summary

- **Audit Date**: 2026-11-06 / 2026-11-10
- **Auditor**: DevOps Team
- **Tooling**: Aqua Security `kube-bench` (CIS Kubernetes Benchmark v1.8 / v1.28 profile)
- **Target Environment**: 3-Node kubeadm Kubernetes Cluster
- **Raw Evidence Reference**: [kube-bench-initial.log](file:evidence/day-1/kube-bench-initial.log)
- **Audit Baseline Counts**:
  - **PASS**: 17 checks
  - **FAIL**: 2 checks
  - **WARN**: 40 checks
  - **INFO**: 0 checks

Under **PCI-DSS v4.0.1 Req 2.2** (System configuration standards) and **DORA Art. 9**, all non-compliant findings must be remediated or formally documented with technical justifications, compensating controls, and residual risk assessments.

---

## 2. Remediated & High-Priority Findings

The following items are prioritized for direct remediation during **Day 1 / INFRA-101**:

| CIS ID | Description | Initial Status | Remediation Plan | Verification Method |
|:---|:---|:---|:---|:---|
| **4.1.1** | Ensure kubelet service file permissions are 600 or more restrictive | `FAIL` | Execute `chmod 600 /lib/systemd/system/kubelet.service` across all worker nodes. | `stat -c %a /lib/systemd/system/kubelet.service` |
| **4.1.9** | Ensure kubelet `config.yaml` permissions are 600 or more restrictive | `FAIL` | Execute `chmod 600 /var/lib/kubelet/config.yaml` across all worker nodes. | `stat -c %a /var/lib/kubelet/config.yaml` |

---

## 3. CIS Exceptions & Phased Remediation Register

The following findings are granted temporary or permanent exceptions, mapped to corresponding DevSecOps pipeline controls and implementation milestones:

### 3.1 Node & Kubelet Configuration (Section 4)

| CIS ID | Title | Status | Justification | Compensating Control | Residual Risk | Review Milestone |
|:---|:---|:---|:---|:---|:---|:---|
| **4.1.3** | Proxy kubeconfig permissions $\le 600$ | `WARN` | kube-proxy runs as an in-cluster DaemonSet using projected ServiceAccount tokens; static `/etc/kubernetes/proxy.conf` does not exist on disk. | Node OS filesystem access restricted to root. | Low | Day 1 / INFRA-101 |
| **4.1.4** | Proxy kubeconfig ownership `root:root` | `WARN` | Static file not present; managed in-memory via kube-proxy ConfigMap. | K8s RBAC limits ConfigMap write access to cluster-admin. | Low | Day 1 / INFRA-101 |
| **4.2.9** | Kubelet TLS cert and private key arguments | `WARN` | Kubelet uses automated client certificate rotation via cluster CA (`--rotate-certificates=true`). | Kubelet server cert rotation active; unauthenticated requests blocked (4.2.1 PASS). | Low | Day 1 / INFRA-101 |
| **4.2.12** | Kubelet Strong Cryptographic Ciphers | `WARN` | Default Go/k8s cipher suites negotiated over TLS 1.3 internally. | Cluster control plane isolated within private VMware hypervisor subnet. | Low | Day 1 / INFRA-101 |
| **4.2.13** | Limit set on pod PIDs | `WARN` | Lab environment runs on 4GB memory nodes; global PID limits managed at container runtime level. | Pod resource limits enforced via namespace ResourceQuotas. | Medium | Day 5 / INFRA-501 |
| **4.2.14** | Set `--seccomp-default` to true | `WARN` | Default seccomp not enabled at kubelet flag level to preserve base VM stability during cluster bootstrap. | Seccomp `RuntimeDefault` applied via Pod Security Admission Restricted profile. | Low | Day 5 / INFRA-501 |

---

### 3.2 RBAC & Identity (Section 5.1)

| CIS ID | Title | Status | Justification | Compensating Control | Residual Risk | Review Milestone |
|:---|:---|:---|:---|:---|:---|:---|
| **5.1.1** | Restrict `cluster-admin` usage | `WARN` | Bootstrap and cluster initialization require cluster-admin for CNI/Ingress deployment. | Daily operations and CI runners restricted to namespace-scoped roles. | Medium | Day 5 / INFRA-501 |
| **5.1.2** | Minimize access to Secrets | `WARN` | Standard Kubernetes Secrets used during Day 1 bootstrap. | `etcd` encryption at rest enabled (Day 1) + HashiCorp Vault replaces static Secrets (Day 4). | High $\to$ Low | Day 4 / SEC-401 |
| **5.1.3** | Minimize wildcards in Roles | `WARN` | Kubernetes system controllers require broad verbs; application roles do not use wildcards. | Strict least-privilege RoleBindings for application namespaces. | Low | Day 5 / INFRA-501 |
| **5.1.5 - 5.1.6** | Disable default ServiceAccount tokens | `WARN` | Workloads currently inheriting default token automount during initial skeleton phase. | `automountServiceAccountToken: false` enforced on all non-control plane service accounts. | Medium | Day 5 / INFRA-501 |

---

### 3.3 Pod Security Standards (Section 5.2)

| CIS ID | Title | Status | Justification | Compensating Control | Residual Risk | Review Milestone |
|:---|:---|:---|:---|:---|:---|:---|
| **5.2.1 - 5.2.12** | Enforce Restricted Pod Security Standards | `WARN` | Cluster is on Day 1 skeleton; enforcing immediate `restricted` breaks bootstrap tooling. | `pod-security.kubernetes.io/enforce=baseline` and `warn/audit=restricted` applied on Day 1. Full Restricted flipped on Day 5. | Medium | Day 5 / INFRA-501 |

---

### 3.4 Network Segmentation & Policies (Section 5.3)

| CIS ID | Title | Status | Justification | Compensating Control | Residual Risk | Review Milestone |
|:---|:---|:---|:---|:---|:---|:---|
| **5.3.1** | CNI supports NetworkPolicies | `WARN` | Kube-bench manual check required to verify CNI data-plane enforcement. | Test namespace configured with default-deny; pod-to-pod `curl` proven blocked. | Low | Day 1 / INFRA-101 |
| **5.3.2** | NetworkPolicies defined for all Namespaces | `WARN` | CDE NetworkPolicies scheduled for Day 6 implementation to allow service-to-service validation first. | Perimeter ingress TLS + internal routing rules. | Medium $\to$ Low | Day 6 / NET-601 |

---

### 3.5 Secrets Management & Image Provenance (Sections 5.4 & 5.5)

| CIS ID | Title | Status | Justification | Compensating Control | Residual Risk | Review Milestone |
|:---|:---|:---|:---|:---|:---|:---|
| **5.4.1 - 5.4.2** | External Secret Storage & File Mounting | `WARN` | Application skeleton currently reads connection properties from config. | HashiCorp Vault Agent sidecar injects dynamic credentials into in-memory tmpfs files. | High $\to$ Low | Day 4 / SEC-401 |
| **5.5.1** | Configure Image Provenance | `WARN` | Built-in Kubernetes ImagePolicyWebhook requires out-of-tree webhook infrastructure. | Kyverno `verifyImages` policy verifies Cosign signatures and CycloneDX SBOM attestations. | High $\to$ Low | Day 5 / INFRA-501 |

---

## 4. Sign-Off & Governance

- **Exceptions Owner**: devsecops lead (i.e repo/platform owner)
