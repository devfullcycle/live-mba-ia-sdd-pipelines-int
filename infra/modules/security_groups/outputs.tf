output "eks_nodes_sg_id" {
  description = "Security Group ID for EKS nodes"
  value       = aws_security_group.eks_nodes.id
}

output "rds_sg_id" {
  description = "Security Group ID for RDS"
  value       = aws_security_group.rds.id
}
