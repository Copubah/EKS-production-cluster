#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:-dev}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/terraform"
TFVARS="${TF_DIR}/environments/${ENVIRONMENT}/terraform.tfvars"
BACKEND="${TF_DIR}/environments/${ENVIRONMENT}/backend.hcl"

if [[ ! -f "${TFVARS}" || ! -f "${BACKEND}" ]]; then
  echo "Unknown environment '${ENVIRONMENT}'. Expected dev or prod." >&2
  exit 1
fi

AWS_REGION="$(awk -F' *= *' '/^aws_region/ { gsub(/"/, "", $2); print $2 }' "${TFVARS}")"
CLUSTER_NAME="eks-production-cluster-${ENVIRONMENT}"
STATE_BUCKET="$(awk -F' *= *' '/^bucket/ { gsub(/"/, "", $2); print $2 }' "${BACKEND}")"
LOCK_TABLE="$(awk -F' *= *' '/^dynamodb_table/ { gsub(/"/, "", $2); print $2 }' "${BACKEND}")"

echo "Bootstrapping remote state for ${ENVIRONMENT} in ${AWS_REGION}..."
if ! aws s3api head-bucket --bucket "${STATE_BUCKET}" >/dev/null 2>&1; then
  if [[ "${AWS_REGION}" == "us-east-1" ]]; then
    aws s3api create-bucket --bucket "${STATE_BUCKET}" --region "${AWS_REGION}"
  else
    aws s3api create-bucket \
      --bucket "${STATE_BUCKET}" \
      --region "${AWS_REGION}" \
      --create-bucket-configuration LocationConstraint="${AWS_REGION}"
  fi
  aws s3api put-bucket-encryption \
    --bucket "${STATE_BUCKET}" \
    --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
  aws s3api put-bucket-versioning \
    --bucket "${STATE_BUCKET}" \
    --versioning-configuration Status=Enabled
fi

if ! aws dynamodb describe-table --table-name "${LOCK_TABLE}" --region "${AWS_REGION}" >/dev/null 2>&1; then
  aws dynamodb create-table \
    --table-name "${LOCK_TABLE}" \
    --region "${AWS_REGION}" \
    --billing-mode PAY_PER_REQUEST \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH
  aws dynamodb wait table-exists --table-name "${LOCK_TABLE}" --region "${AWS_REGION}"
fi

echo "Applying Terraform..."
cd "${TF_DIR}"
terraform init -backend-config="environments/${ENVIRONMENT}/backend.hcl"
terraform apply -var-file="environments/${ENVIRONMENT}/terraform.tfvars"

echo "Configuring kubectl..."
aws eks update-kubeconfig --region "${AWS_REGION}" --name "${CLUSTER_NAME}"

echo "Installing namespaces, app, monitoring, HPA, and ingress..."
kubectl apply -f "${ROOT_DIR}/k8s/namespaces/"
helm upgrade --install app-chart "${ROOT_DIR}/helm/app-chart" --namespace app --create-namespace
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --create-namespace \
  --values "${ROOT_DIR}/helm/monitoring/kube-prometheus-stack-values.yaml"
kubectl apply -f "${ROOT_DIR}/k8s/hpa/app-hpa.yaml"
kubectl apply -f "${ROOT_DIR}/k8s/ingress/app-alb.yaml"

echo "Bootstrap complete."
