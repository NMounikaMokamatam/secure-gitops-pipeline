#!/usr/bin/env bash
# setup.sh — Bootstrap Vault for secure-gitops-pipeline
# Run once after terraform apply
set -euo pipefail

VAULT_ADDR="${VAULT_ADDR:-http://localhost:8200}"
VAULT_TOKEN="${VAULT_TOKEN:-root}"
K8S_CLUSTER_NAME="${1:-secure-gitops-pipeline}"
REGION="${2:-us-east-1}"

export VAULT_ADDR VAULT_TOKEN

echo "==> Connecting to Vault at $VAULT_ADDR"
vault status

echo "==> Enabling KV secrets engine"
vault secrets enable -path=secret kv-v2 2>/dev/null || echo "Already enabled"

echo "==> Writing app secrets"
vault kv put secret/app/config \
  db_password="$(openssl rand -base64 24)" \
  api_key="$(openssl rand -hex 32)"
echo "✅ Secrets written to secret/app/config"

echo "==> Writing Vault policy"
vault policy write app-policy vault/policy.hcl
echo "✅ Policy app-policy created"

echo "==> Enabling Kubernetes auth"
vault auth enable kubernetes 2>/dev/null || echo "Already enabled"

echo "==> Configuring Kubernetes auth"
aws eks update-kubeconfig --name "$K8S_CLUSTER_NAME" --region "$REGION"

K8S_HOST=$(kubectl config view --raw \
  --minify --flatten \
  -o jsonpath='{.clusters[].cluster.server}')

K8S_CA=$(kubectl config view --raw \
  --minify --flatten \
  -o jsonpath='{.clusters[].cluster.certificate-authority-data}' | base64 -d)

vault write auth/kubernetes/config \
  kubernetes_host="$K8S_HOST" \
  kubernetes_ca_cert="$K8S_CA"

echo "==> Creating Vault role for app"
vault write auth/kubernetes/role/app-role \
  bound_service_account_names=app-sa \
  bound_service_account_namespaces=app \
  policies=app-policy \
  ttl=1h

echo ""
echo "✅ Vault bootstrap complete!"
echo "   Vault address: $VAULT_ADDR"
echo "   Secrets path:  secret/app/config"
echo "   Policy:        app-policy"
echo "   K8s role:      app-role"
