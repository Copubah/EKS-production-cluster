bucket         = "eks-production-cluster-prod-tfstate"
key            = "eks-production-cluster/prod/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "eks-production-cluster-prod-tf-locks"
encrypt        = true
