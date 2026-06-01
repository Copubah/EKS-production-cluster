aws_region  = "us-east-1"
environment = "prod"
project     = "eks-production-cluster"
owner       = "platform-team"

vpc_cidr             = "10.30.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
public_subnet_cidrs  = ["10.30.0.0/20", "10.30.16.0/20", "10.30.32.0/20"]
private_subnet_cidrs = ["10.30.48.0/20", "10.30.64.0/20", "10.30.80.0/20"]
single_nat_gateway   = false

cluster_version     = "1.29"
node_instance_types = ["m6i.large", "m6a.large"]
node_min_size       = 3
node_desired_size   = 3
node_max_size       = 9
node_disk_size      = 80
