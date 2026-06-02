#!/usr/bin/env bash
# scan-image.sh — Run Trivy scan locally on any image
set -euo pipefail

IMAGE="${1:-}"

if [[ -z "$IMAGE" ]]; then
  echo "Usage: ./scripts/scan-image.sh <image:tag>"
  echo "Example: ./scripts/scan-image.sh myrepo/myapp:latest"
  exit 1
fi

echo "==> Checking Trivy installation"
if ! command -v trivy &>/dev/null; then
  echo "Installing Trivy..."
  brew install trivy 2>/dev/null || \
  curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin
fi

echo "==> Scanning image: $IMAGE"
echo ""

trivy image \
  --severity CRITICAL,HIGH \
  --ignore-unfixed \
  --exit-code 1 \
  "$IMAGE"

STATUS=$?

if [ $STATUS -eq 0 ]; then
  echo ""
  echo "✅ Image passed security scan — safe to deploy"
else
  echo ""
  echo "❌ Image FAILED security scan — fix vulnerabilities before deploying"
  exit 1
fi
