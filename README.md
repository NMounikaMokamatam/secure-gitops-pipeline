# Secure GitOps Pipeline

A battle-tested CI/CD pipeline where no image touches production unless it passes security scanning and no secret ever lives in code.

## The Problem This Solves

Most pipelines deploy fast. This one deploys safely.

- Vulnerable images in prod: Trivy blocks CRITICAL/HIGH CVEs before push
- Hardcoded secrets in code: HashiCorp Vault injects secrets at runtime
- Manual drift in K8s: ArgoCD self-heals and enforces Git as source of truth
- Unauthorized deployments: ArgoCD only pulls Trivy-verified images from ECR
- Leaked credentials in CI: All secrets via GitHub Secrets and Vault, never in YAML

## Pipeline Flow

Push to main triggers GitHub Actions which runs lint and tests, builds the Docker image, runs Trivy scan and blocks on CRITICAL or HIGH CVEs, pushes to ECR only if clean, then updates the K8s manifest with the new image tag. ArgoCD detects the manifest change, pulls the verified image from ECR, and deploys to EKS with the Vault sidecar injecting secrets at runtime.

## Stack

- CI/CD: GitHub Actions
- Image scanning: Trivy by Aqua Security
- GitOps: ArgoCD
- Secret management: HashiCorp Vault
- Container registry: Amazon ECR
- Orchestration: Amazon EKS
- Infrastructure: Terraform

## Security Principles

Shift-left scanning means Trivy runs before push, not after. A vulnerable image never reaches ECR. Zero hardcoded secrets means Vault agent sidecar injects secrets as files into pods at runtime. Git is the only source of truth and ArgoCD reverts any manual kubectl apply within 3 minutes. Least privilege means every service account has only the permissions it needs.

## Project Structure

- .github/workflows/: secure-pipeline.yaml and pr-check.yaml
- terraform/: EKS, ECR, Vault infrastructure
- argocd/: Application and project RBAC definitions
- k8s/: Namespaces, deployment with Vault sidecar, service account
- vault/: Policy and bootstrap script
- scripts/: bootstrap.sh and scan-image.sh

## Quick Start

cd terraform, copy terraform.tfvars.example to terraform.tfvars, run terraform init and terraform apply. Then run vault/setup.sh and scripts/bootstrap.sh.

## GitHub Secrets Required

- AWS_ACCESS_KEY_ID
- AWS_SECRET_ACCESS_KEY
- AWS_REGION
- AWS_ACCOUNT_ID
- ARGOCD_SERVER
- ARGOCD_TOKEN
- VAULT_ADDR
- VAULT_TOKEN

Every design decision in this project prioritizes security without sacrificing developer velocity.
