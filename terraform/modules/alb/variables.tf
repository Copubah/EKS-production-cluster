variable "cluster_name" {
  description = "EKS cluster name."
  type        = string
}

variable "chart_version" {
  description = "AWS Load Balancer Controller Helm chart version."
  type        = string
}

variable "namespace" {
  description = "Namespace for the controller."
  type        = string
}

variable "service_account_name" {
  description = "Controller service account name."
  type        = string
}

variable "service_account_role_arn" {
  description = "IRSA IAM role ARN for the controller."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID used by the controller."
  type        = string
}

variable "aws_region" {
  description = "AWS region where the cluster runs."
  type        = string
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
}
