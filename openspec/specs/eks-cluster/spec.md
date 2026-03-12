## ADDED Requirements

### Requirement: IAM Role para o EKS Control Plane
O módulo SHALL criar uma IAM Role para o EKS cluster com a trust policy da AWS e a managed policy `AmazonEKSClusterPolicy` anexada.

#### Scenario: Role do cluster com policy correta
- **WHEN** o módulo eks é aplicado
- **THEN** SHALL existir uma IAM Role com trust relationship para `eks.amazonaws.com` e a policy `AmazonEKSClusterPolicy` anexada

### Requirement: IAM Role para os Node Groups
O módulo SHALL criar uma IAM Role para os nodes do EKS com as managed policies necessárias: `AmazonEKSWorkerNodePolicy`, `AmazonEKS_CNI_Policy` e `AmazonEC2ContainerRegistryReadOnly`.

#### Scenario: Role dos nodes com policies corretas
- **WHEN** o módulo eks é aplicado
- **THEN** SHALL existir uma IAM Role com trust relationship para `ec2.amazonaws.com` e as três managed policies anexadas

### Requirement: EKS Cluster Kubernetes 1.35
O módulo SHALL criar um EKS Cluster com Kubernetes versão `1.35` nas subnets privadas dos nodes, com endpoint público habilitado e privado habilitado.

#### Scenario: Cluster criado com versão correta
- **WHEN** o módulo eks é aplicado
- **THEN** o EKS Cluster SHALL ter versão `1.35` e status `ACTIVE`

#### Scenario: Cluster acessível via endpoint público
- **WHEN** um usuário executa `aws eks update-kubeconfig` e `kubectl get nodes`
- **THEN** o comando SHALL retornar os nodes do cluster via endpoint público

### Requirement: Managed Node Group com 2 nodes t3.medium
O módulo SHALL criar um Managed Node Group com exatamente 2 nodes `t3.medium` usando AMI Amazon Linux 2023 otimizada para EKS, nas subnets privadas EKS das duas AZs.

#### Scenario: Node Group com 2 nodes ativos
- **WHEN** o módulo eks é aplicado
- **THEN** o Managed Node Group SHALL ter `desired_size = 2`, `min_size = 2`, `max_size = 2` e os nodes SHALL estar em estado `Ready`

#### Scenario: Nodes distribuídos em duas AZs
- **WHEN** os nodes do EKS são listados
- **THEN** SHALL existir ao menos um node em `us-east-1a` e ao menos um node em `us-east-1b`

### Requirement: EKS associado ao Security Group dos nodes
O módulo SHALL associar o Security Group dos nodes (criado pelo módulo security_groups) ao Node Group.

#### Scenario: SG dos nodes associado ao Node Group
- **WHEN** o módulo eks é aplicado
- **THEN** o Managed Node Group SHALL referenciar o Security Group dos EKS nodes como `vpc_security_group_ids`
