module "network" {
  source               = "git::https://github.com/gorejuice99/terraform-aws-eks-platform-modules.git//modules/network?ref=v1.0.0"
  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones

  create_nat_gateway = var.create_nat_gateway
  tags = {
    Client = "client-a"
  }
}

module "eks" {
  source = "git::https://github.com/gorejuice99/terraform-aws-eks-platform-modules.git//modules/eks?ref=v1.0.0"

  project_name = var.project_name
  environment  = var.environment

  vpc_id = module.network.vpc_id

  private_subnet_ids = module.network.private_subnet_ids

  kubernetes_version = var.kubernetes_version

  node_instance_types = var.node_instance_types
  node_min_size       = var.node_min_size
  node_max_size       = var.node_max_size
  node_desired_size   = var.node_desired_size

  tags = {
    Client = "client-a"
  }
}