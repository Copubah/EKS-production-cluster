variable "name" {
  description = "EKS cluster name."
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the cluster and nodes."
  type        = list(string)
}

variable "node_instance_types" {
  description = "Managed node group instance types."
  type        = list(string)
}

variable "node_min_size" {
  description = "Minimum node group size."
  type        = number
}

variable "node_desired_size" {
  description = "Desired node group size."
  type        = number
}

variable "node_max_size" {
  description = "Maximum node group size."
  type        = number
}

variable "node_disk_size" {
  description = "Node root volume size in GiB."
  type        = number
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
}
