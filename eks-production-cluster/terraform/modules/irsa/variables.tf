variable "name" {
  description = "IAM role and policy name."
  type        = string
}

variable "oidc_provider_arn" {
  description = "EKS OIDC provider ARN."
  type        = string
}

variable "oidc_provider_url" {
  description = "EKS OIDC provider URL."
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for the service account."
  type        = string
}

variable "service_account_name" {
  description = "Kubernetes service account name."
  type        = string
}

variable "policy_json" {
  description = "IAM policy JSON attached to the role."
  type        = string
}

variable "permissions_boundary_arn" {
  description = "Optional IAM permissions boundary ARN."
  type        = string
  default     = null
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
}
