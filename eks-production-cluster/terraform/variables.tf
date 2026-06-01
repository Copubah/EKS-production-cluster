variable "aws_region" {
  description = "AWS region where all resources are created."
  type        = string
}

variable "environment" {
  description = "Deployment environment name, for example dev or prod."
  type        = string
}

variable "project" {
  description = "Project name used for naming and tagging."
  type        = string
}

variable "owner" {
  description = "Team or person responsible for this stack."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Exactly three availability zones used for public and private subnets."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 3
    error_message = "availability_zones must contain exactly three AZs."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == 3
    error_message = "public_subnet_cidrs must contain exactly three CIDRs."
  }
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets."
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_cidrs) == 3
    error_message = "private_subnet_cidrs must contain exactly three CIDRs."
  }
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway for cost-aware environments; false creates one NAT gateway per AZ."
  type        = bool
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS control plane."
  type        = string
  default     = "1.29"
}

variable "node_instance_types" {
  description = "EC2 instance types for the managed node group."
  type        = list(string)
}

variable "node_min_size" {
  description = "Minimum worker node count."
  type        = number
}

variable "node_desired_size" {
  description = "Desired worker node count."
  type        = number
}

variable "node_max_size" {
  description = "Maximum worker node count."
  type        = number
}

variable "node_disk_size" {
  description = "EBS disk size in GiB for worker nodes."
  type        = number
}

variable "alb_controller_chart_version" {
  description = "Helm chart version for aws-load-balancer-controller."
  type        = string
  default     = "1.7.2"
}

variable "alb_controller_namespace" {
  description = "Namespace for the AWS Load Balancer Controller."
  type        = string
  default     = "ingress-nginx"
}
