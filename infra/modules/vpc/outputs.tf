output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

output "private_eks_subnet_ids" {
  description = "Private EKS subnet IDs"
  value       = [aws_subnet.private_eks_a.id, aws_subnet.private_eks_b.id]
}

output "private_rds_subnet_ids" {
  description = "Private RDS subnet IDs"
  value       = [aws_subnet.private_rds_a.id, aws_subnet.private_rds_b.id]
}
