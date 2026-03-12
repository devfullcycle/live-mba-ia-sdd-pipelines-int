module "vpc" {
  source = "./modules/vpc"

  project_name = var.project_name
  environment  = var.environment
}

module "security_groups" {
  source = "./modules/security_groups"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
}

module "eks" {
  source = "./modules/eks"

  project_name           = var.project_name
  environment            = var.environment
  private_eks_subnet_ids = module.vpc.private_eks_subnet_ids
  eks_nodes_sg_id        = module.security_groups.eks_nodes_sg_id
}

module "rds" {
  source = "./modules/rds"

  project_name           = var.project_name
  environment            = var.environment
  private_rds_subnet_ids = module.vpc.private_rds_subnet_ids
  rds_sg_id              = module.security_groups.rds_sg_id
  db_username            = var.db_username
  db_password            = var.db_password
  db_name                = var.db_name
}
