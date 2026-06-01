aws_region  = "us-east-1"
environment = "dev"
project     = "eks-production-cluster"
owner       = "platform-team"

vpc_cidr             = "10.20.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
public_subnet_cidrs  = ["10.20.0.0/20", "10.20.16.0/20", "10.20.32.0/20"]
private_subnet_cidrs = ["10.20.48.0/20", "10.20.64.0/20", "10.20.80.0/20"]
single_nat_gateway   = true

cluster_version     = "1.29"
node_instance_types = ["t3.medium"]
node_min_size       = 2
node_desired_size   = 2
node_max_size       = 4
node_disk_size      = 40
