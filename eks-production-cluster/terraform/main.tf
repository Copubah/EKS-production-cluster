provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.tags
  }
}

locals {
  name_prefix = "${var.project}-${var.environment}"

  tags = {
    Environment = var.environment
    Project     = var.project
    Owner       = var.owner
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source = "./modules/vpc"

  name                 = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  single_nat_gateway   = var.single_nat_gateway
  tags                 = local.tags
}

module "eks" {
  source = "./modules/eks"

  name                = local.name_prefix
  cluster_version     = var.cluster_version
  private_subnet_ids  = module.vpc.private_subnet_ids
  node_instance_types = var.node_instance_types
  node_min_size       = var.node_min_size
  node_desired_size   = var.node_desired_size
  node_max_size       = var.node_max_size
  node_disk_size      = var.node_disk_size
  tags                = local.tags
}

provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.aws_region]
  }
}

provider "helm" {
  kubernetes {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.aws_region]
    }
  }
}

module "alb_irsa" {
  source = "./modules/irsa"

  name                     = "${local.name_prefix}-aws-load-balancer-controller"
  oidc_provider_arn        = module.eks.oidc_provider_arn
  oidc_provider_url        = module.eks.oidc_provider_url
  namespace                = var.alb_controller_namespace
  service_account_name     = "aws-load-balancer-controller"
  policy_json              = file("${path.module}/modules/alb/iam-policy.json")
  permissions_boundary_arn = null
  tags                     = local.tags
}

module "alb" {
  source = "./modules/alb"

  cluster_name             = module.eks.cluster_name
  chart_version            = var.alb_controller_chart_version
  namespace                = var.alb_controller_namespace
  service_account_name     = "aws-load-balancer-controller"
  service_account_role_arn = module.alb_irsa.role_arn
  vpc_id                   = module.vpc.vpc_id
  aws_region               = var.aws_region
  tags                     = local.tags

  depends_on = [module.eks]
}
