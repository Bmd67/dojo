terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
    kubernetes = { source = "hashicorp/kubernetes", version = "~> 2.0" }
  }
}

provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source = "terraform-aws-modules/vpc/aws"
  name = "dojo-vpc"
  cidr = "10.0.0.0/16"
  azs = ["us-east-1a", "us-east-1b"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  public_subnets = ["10.0.101.0/24", "10.0.102.0/24"]
  enable_nat_gateway = true
  enable_vpn_gateway = false
}

module "eks" {
  source = "terraform-aws-modules/eks/aws"
  cluster_name = "dojo-cluster"
  cluster_version = "1.29"
  subnet_ids = module.vpc.private_subnets
  vpc_id = module.vpc.vpc_id
  node_groups = {
    main = {
      desired_capacity = 3
      max_capacity = 10
      min_capacity = 1
      instance_types = ["t3.medium"]
    }
  }
}
