#!/usr/bin/env bash
# bootstrap.sh — Full cluster setup after terraform apply
set -euo pipefail

CLUSTER_NAME="${1:-secure-gitops-pipeline}"
REGION="${2:-us-east-1}"
ARGOCD_VERSION="v2.10.0"

echo "==> Configuring kubectl"
aws eks update-kubeconfig --name "$CLUSTER_NAME" --region "$REGION"

echo "==> Creating namespaces"
kubectl apply -f k8s/namespaces/

echo "==> Installing ArgoCD"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd -f \
  "https://raw.githubusercontent.com/argoproj/argo-cd/$ARGOCD_VERSION/manifests/install.yaml"
kubectl wait --for=condition=available deployment/argocd-server \
  -n argocd --timeout=120s

echo "==> Installing Vault agent injector"
helm repo add hashicorp https://helm.releases.hashicorp.com
helm repo update
helm upgrade --install vault hashicorp/vault \
  -n vault --create-namespace \
  --set "injector.enabled=true" \
  --set "server.enabled=false" \
  --set "injector.externalVaultAddr=${VAULT_ADDR:-http://vault:8200}" \
  --wait

echo "==> Applying ArgoCD project and app"
kubectl apply -f argocd/project.yaml
kubectl apply -f argocd/application.yaml

echo ""
echo "✅ Bootstrap complete!"
echo ""
echo "   ArgoCD password:"
echo "   kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath='{.data.password}' | base64 -d"
echo ""
echo "   ArgoCD UI:"
echo "   kubectl port-forward svc/argocd-server -n argocd 8080:443"
