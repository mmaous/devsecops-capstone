# OWASP ZAP DAST Triage Register

- **Date**: 2026-12-03
- **Owner**: mhand
- **Targets**:
  - Frontend (`zap-baseline.py`): `http://frontend.edge.svc.cluster.local` ([frontend-baseline.html](../../evidence/day-6/zap/frontend-baseline.html))
  - Payments API (`zap-api-scan.py`): `http://payments-service.payments-cde.svc.cluster.local:8080/api/v3/api-docs` ([payments-api.html](../../evidence/day-6/zap/payments-api.html))
- **Summary**: 0 High findings across both scans. Everything below is Medium/Low from passive header checks and active API fuzzing.

---

## Frontend Baseline (`edge`)

| Finding | Risk | Decision | Notes / Reason | Owner | Date |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Content Security Policy (CSP) Header Not Set | Medium | Fix (backlog) | `01-cm.yaml` overwrote `frontend/nginx.conf` without security headers. Need to add a `default-src 'self'` CSP block in the ConfigMap. | mhand | 2026-12-03 |
| Missing Anti-clickjacking Header (`X-Frame-Options`) | Medium | Fix (backlog) | Same root cause—`frontend/nginx.conf` has `X-Frame-Options "SAMEORIGIN"`, just got dropped when moving config into `01-cm.yaml`. | mhand | 2026-12-03 |
| Sub Resource Integrity (SRI) Attribute Missing | Medium | False Positive / Accept | Vite bundles local hashed assets; no external third-party CDN scripts are loaded in `index.html`. ZAP flags script/link tags without `integrity=` by default. | mhand | 2026-12-03 |
| Missing `X-Content-Type-Options` / `Permissions-Policy` / `COEP` / `COOP` / `CORP` | Low | Fix (backlog) | Low-risk hardening headers missing from `01-cm.yaml`. Easy ConfigMap patch; `X-Content-Type-Options: nosniff` is already in `frontend/nginx.conf`. | mhand | 2026-12-03 |
| Server Leaks Version Info (`Server: nginx/...`) | Low | Accept | Standard Nginx banner. Doesn't expose app stack secrets; can add `server_tokens off;` in `01-cm.yaml` later. | mhand | 2026-12-03 |

---

## Payments API (`payments-cde`)

| Finding | Risk | Decision | Notes / Reason | Owner | Date |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Spring Actuator Information Leak (`/actuator/health`) | Medium | False Positive / Accept | Only `/actuator/health` (`{"groups":["liveness","readiness"],"status":"UP"}`) is exposed for K8s probes. Sensitive endpoints (`/env`, `/heapdump`, `/beans`) are disabled, and `payments-cde` NetworkPolicies block direct external access anyway. | mhand | 2026-12-03 |
| Server Error `500` / Application Error Disclosure / Debug Error Messages | Low | Accept (monitor) | Triggered by ZAP active fuzzer sending malformed payloads/methods to `/api/v3/api-docs` and `/`. `GlobalExceptionHandler` already strips stack traces and returns a generic `"Internal Server Error"` JSON body—ZAP just alerts on the HTTP `500` status and phrase. Can tighten validation/400 mapping if needed. | mhand | 2026-12-03 |

---

## Cleanup Note
- `dast` namespace and temporary `allow-zap-to-payments` / `allow-zap-to-frontend` NetworkPolicies are removed after report extraction so `payments-cde` and `edge` return to strict default-deny isolation.
