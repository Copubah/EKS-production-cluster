#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:-dev}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="${ROOT_DIR}/terraform"
TFVARS="${TF_DIR}/environments/${ENVIRONMENT}/terraform.tfvars"

if [[ ! -f "${TFVARS}" ]]; then
  echo "Unknown environment '${ENVIRONMENT}'. Expected dev or prod." >&2
  exit 1
fi

AWS_REGION="$(awk -F' *= *' '/^aws_region/ { gsub(/"/, "", $2); print $2 }' "${TFVARS}")"
CLUSTER_NAME="eks-production-cluster-${ENVIRONMENT}"

if aws eks describe-cluster --name "${CLUSTER_NAME}" --region "${AWS_REGION}" >/dev/null 2>&1; then
  aws eks update-kubeconfig --region "${AWS_REGION}" --name "${CLUSTER_NAME}"
  kubectl delete -f "${ROOT_DIR}/k8s/ingress/app-alb.yaml" --ignore-not-found
  helm uninstall app-chart --namespace app || true
  helm uninstall kube-prometheus-stack --namespace monitoring || true
fi

cd "${TF_DIR}"
terraform init -backend-config="environments/${ENVIRONMENT}/backend.hcl"
terraform destroy -var-file="environments/${ENVIRONMENT}/terraform.tfvars"
