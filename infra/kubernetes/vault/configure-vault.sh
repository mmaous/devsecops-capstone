#!/usr/bin/env bash
set -euo pipefail

VAULT_NS="hcp-vault"
VAULT_POD="vault-0"
APP_NS="payments-cde"

# Fetch initial DB admin credentials from K8s Secret without storing them in Git
PG_USER=$(kubectl get secret postgres-admin -n "$APP_NS" -o jsonpath='{.data.POSTGRES_USER}' | base64 -d)
PG_PASS=$(kubectl get secret postgres-admin -n "$APP_NS" -o jsonpath='{.data.POSTGRES_PASSWORD}' | base64 -d)

VAULT_TOKEN="${VAULT_TOKEN:?export VAULT_TOKEN (root or admin token) before running}"

kubectl exec -i -n "$VAULT_NS" "$VAULT_POD" --  env VAULT_TOKEN="$VAULT_TOKEN"  sh -s "$PG_USER" "$PG_PASS" <<'EOF'
set -eu
PG_USER="$1"
PG_PASS="$2"

# 1. Enable file audit logging (idempotent)
vault audit list | grep -q "^file/" || vault audit enable file file_path=/vault/file/audit.log

# 2. Configure Kubernetes auth
vault auth list | grep -q "^kubernetes/" || vault auth enable kubernetes
vault write auth/kubernetes/config \
    kubernetes_host="https://${KUBERNETES_PORT_443_TCP_ADDR}:443" \
    token_reviewer_jwt="$(cat /var/run/secrets/kubernetes.io/serviceaccount/token)" \
    kubernetes_ca_cert=@/var/run/secrets/kubernetes.io/serviceaccount/ca.crt

# 3. Write least-privilege ACL policies
vault policy write payments-policy - <<POLICY
path "database/creds/payments-role" {
  capabilities = ["read"]
}
POLICY

vault policy write ledger-policy - <<POLICY
path "database/creds/ledger-role" {
  capabilities = ["read"]
}
POLICY

# 4. Bind Kubernetes ServiceAccounts to Vault roles
vault write auth/kubernetes/role/payments-role \
    bound_service_account_names=payments-service \
    bound_service_account_namespaces=payments-cde \
    policies=payments-policy \
    ttl=1h

vault write auth/kubernetes/role/ledger-role \
    bound_service_account_names=ledger-service \
    bound_service_account_namespaces=payments-cde \
    policies=ledger-policy \
    ttl=1h

# 5. Configure PostgreSQL dynamic secrets engine and rotate root credentials
vault secrets list | grep -q "^database/" || vault secrets enable database
vault write database/config/postgresql \
    plugin_name=postgresql-database-plugin \
    allowed_roles="payments-role,ledger-role" \
    connection_url="postgresql://{{username}}:{{password}}@postgres.payments-cde.svc.cluster.local:5432/postgres?sslmode=disable" \
    username="${PG_USER}" \
    password="${PG_PASS}"

vault write -force database/rotate-root/postgresql

# 6. Define dynamic database roles with 1h TTL
vault write database/roles/payments-role \
    db_name=postgresql \
    creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}' INHERIT; GRANT payments_app TO \"{{name}}\";" \
    revocation_statements="REASSIGN OWNED BY \"{{name}}\" TO postgres; DROP OWNED BY \"{{name}}\"; DROP ROLE IF EXISTS \"{{name}}\";" \
    default_ttl="1h" \
    max_ttl="24h"

vault write database/roles/ledger-role \
    db_name=postgresql \
    creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}' INHERIT; GRANT ledger_app TO \"{{name}}\";" \
    revocation_statements="REASSIGN OWNED BY \"{{name}}\" TO postgres; DROP OWNED BY \"{{name}}\"; DROP ROLE IF EXISTS \"{{name}}\";" \
    default_ttl="1h" \
    max_ttl="24h"
EOF
