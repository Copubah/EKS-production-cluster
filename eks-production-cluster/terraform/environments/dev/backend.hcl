bucket         = "eks-production-cluster-dev-tfstate"
key            = "eks-production-cluster/dev/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "eks-production-cluster-dev-tf-locks"
encrypt        = true
