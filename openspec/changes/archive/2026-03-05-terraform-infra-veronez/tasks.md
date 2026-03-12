## 1. Estrutura base do projeto

- [x] 1.1 Criar diretório `infra/` com `versions.tf` (Terraform >= 1.11, AWS Provider ~> 6.0)
- [x] 1.2 Criar `infra/backend.tf` com backend S3, `use_lockfile = true`, sem `bucket` hard-coded
- [x] 1.3 Criar `infra/variables.tf` com variáveis globais (region, project_name, environment)
- [x] 1.4 Criar `infra/terraform.tfvars` com valores padrão para produção
- [x] 1.5 Criar `infra/outputs.tf` (outputs agregados dos módulos)
- [x] 1.6 Criar `infra/main.tf` (entrada principal que chama os módulos)

## 2. Módulo VPC

- [x] 2.1 Criar estrutura `infra/modules/vpc/` com `main.tf`, `variables.tf`, `outputs.tf`
- [x] 2.2 Implementar recurso `aws_vpc` (CIDR `10.0.0.0/16`, DNS habilitado)
- [x] 2.3 Implementar 2 subnets públicas (`10.0.0.0/24` us-east-1a, `10.0.1.0/24` us-east-1b) com `map_public_ip_on_launch = true`
- [x] 2.4 Implementar 2 subnets privadas EKS (`10.0.2.0/24` us-east-1a, `10.0.3.0/24` us-east-1b) com tag `kubernetes.io/role/internal-elb = 1`
- [x] 2.5 Implementar 2 subnets privadas RDS (`10.0.10.0/24` us-east-1a, `10.0.11.0/24` us-east-1b)
- [x] 2.6 Implementar `aws_internet_gateway` e associar à VPC
- [x] 2.7 Implementar `aws_eip` e `aws_nat_gateway` na subnet pública `us-east-1b`
- [x] 2.8 Implementar route table pública com rota `0.0.0.0/0` → IGW e associar às subnets públicas
- [x] 2.9 Implementar route table privada EKS com rota `0.0.0.0/0` → NAT e associar às subnets EKS
- [x] 2.10 Implementar route table privada RDS (sem rota para internet) e associar às subnets RDS
- [x] 2.11 Definir outputs do módulo: `vpc_id`, `public_subnet_ids`, `private_eks_subnet_ids`, `private_rds_subnet_ids`

## 3. Módulo Security Groups

- [x] 3.1 Criar estrutura `infra/modules/security_groups/` com `main.tf`, `variables.tf`, `outputs.tf`
- [x] 3.2 Implementar SG dos EKS nodes: ingresso self (todos os nodes entre si), egresso irrestrito
- [x] 3.3 Implementar SG do RDS: ingresso porta 5432 apenas do SG dos EKS nodes, egresso restrito
- [x] 3.4 Definir outputs do módulo: `eks_nodes_sg_id`, `rds_sg_id`

## 4. Módulo EKS

- [x] 4.1 Criar estrutura `infra/modules/eks/` com `main.tf`, `variables.tf`, `outputs.tf`
- [x] 4.2 Implementar `aws_iam_role` para o cluster EKS com trust policy `eks.amazonaws.com`
- [x] 4.3 Anexar managed policy `AmazonEKSClusterPolicy` à role do cluster
- [x] 4.4 Implementar `aws_iam_role` para os nodes com trust policy `ec2.amazonaws.com`
- [x] 4.5 Anexar managed policies `AmazonEKSWorkerNodePolicy`, `AmazonEKS_CNI_Policy`, `AmazonEC2ContainerRegistryReadOnly` à role dos nodes
- [x] 4.6 Implementar `aws_eks_cluster` (versão `1.35`, subnets privadas EKS, SG dos nodes)
- [x] 4.7 Implementar `aws_eks_node_group` (tipo `t3.medium`, `desired=2`, `min=2`, `max=2`, AMI AL2023, subnets privadas EKS)
- [x] 4.8 Definir outputs do módulo: `cluster_name`, `cluster_endpoint`, `cluster_certificate_authority_data`

## 5. Módulo RDS

- [x] 5.1 Criar estrutura `infra/modules/rds/` com `main.tf`, `variables.tf`, `outputs.tf`
- [x] 5.2 Implementar `aws_db_subnet_group` com as subnets privadas RDS
- [x] 5.3 Implementar `aws_db_instance` (PostgreSQL 16, `db.t3.micro`, 20GB gp3, Single-AZ, encrypted, `publicly_accessible = false`)
- [x] 5.4 Configurar `backup_retention_period = 7` e `backup_window` na instância RDS
- [x] 5.5 Associar o SG do RDS à instância via `vpc_security_group_ids`
- [x] 5.6 Definir outputs do módulo: `db_endpoint`, `db_port`, `db_name`

## 6. Composição e validação

- [x] 6.1 Referenciar módulo `vpc` em `infra/main.tf` com inputs corretos
- [x] 6.2 Referenciar módulo `security_groups` em `infra/main.tf` passando `vpc_id` do módulo vpc
- [x] 6.3 Referenciar módulo `eks` em `infra/main.tf` passando subnets EKS e SG dos nodes
- [x] 6.4 Referenciar módulo `rds` em `infra/main.tf` passando subnets RDS e SG do RDS
- [ ] 6.5 Executar `terraform init -backend-config="bucket=<BUCKET>"` e validar sem erros
- [x] 6.6 Executar `terraform validate` e corrigir eventuais erros
- [ ] 6.7 Executar `terraform plan` e revisar o plano gerado
