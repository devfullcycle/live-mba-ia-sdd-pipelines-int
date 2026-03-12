## Why

A infraestrutura da veronez.io precisa ser provisionada de forma reproduzível, auditável e versionada na AWS. A ausência de um projeto IaC estruturado impede o gerenciamento consistente dos recursos e dificulta a evolução controlada do ambiente.

## What Changes

- Criação do projeto Terraform com estrutura modular para provisionar a infraestrutura AWS da veronez.io
- Módulo `vpc`: VPC, subnets públicas e privadas (EKS e RDS), Internet Gateway, NAT Gateway, Elastic IP e route tables
- Módulo `security_groups`: Security Groups para EKS nodes e RDS PostgreSQL
- Módulo `eks`: IAM roles do cluster e dos nodes, EKS Cluster (Kubernetes 1.35), Managed Node Group (2x t3.medium)
- Módulo `rds`: DB Subnet Group, RDS PostgreSQL 16 (db.t3.micro, 20GB gp3, Single-AZ, encrypted)
- Backend S3 com locking nativo (Terraform 1.11+, `use_lockfile = true`) sem DynamoDB; bucket passado via `terraform init -backend-config`

## Capabilities

### New Capabilities

- `vpc`: Rede isolada com subnets públicas (ALB/NAT) e privadas (EKS nodes e RDS) em duas AZs (us-east-1a, us-east-1b)
- `security-groups`: Controle de tráfego entre EKS nodes e RDS; SG do ALB gerenciado pelo AWS Load Balancer Controller
- `eks-cluster`: Cluster Kubernetes gerenciado (EKS) com managed node group fixo de 2 nodes t3.medium
- `rds-postgres`: Banco de dados PostgreSQL 16 em subnet privada isolada, com backup automático e encryption at rest

### Modified Capabilities

## Impact

- Novos recursos provisionados na conta AWS (região us-east-1)
- Requer bucket S3 pré-existente para armazenamento do state
- AWS Provider v6.x, Terraform >= 1.11
- ALB e seus Security Groups ficam fora do escopo — gerenciados pelo AWS Load Balancer Controller via Ingress
