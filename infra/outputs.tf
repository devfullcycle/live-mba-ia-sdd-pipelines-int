# VPC
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_eks_subnet_ids" {
  description = "Private EKS subnet IDs"
  value       = module.vpc.private_eks_subnet_ids
}

output "private_rds_subnet_ids" {
  description = "Private RDS subnet IDs"
  value       = module.vpc.private_rds_subnet_ids
}

# Security Groups
output "eks_nodes_sg_id" {
  description = "Security Group ID for EKS nodes"
  value       = module.security_groups.eks_nodes_sg_id
}

output "rds_sg_id" {
  description = "Security Group ID for RDS"
  value       = module.security_groups.rds_sg_id
}

# EKS
output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "EKS cluster certificate authority data"
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

# RDS
output "db_endpoint" {
  description = "RDS instance endpoint"
  value       = module.rds.db_endpoint
}

output "db_port" {
  description = "RDS instance port"
  value       = module.rds.db_port
}

output "db_name" {
  description = "RDS database name"
  value       = module.rds.db_name
}
