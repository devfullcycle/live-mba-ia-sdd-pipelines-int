## ADDED Requirements

### Requirement: Security Group para EKS nodes
O módulo SHALL criar um Security Group para os nodes do EKS que permita comunicação entre nodes e saída irrestrita. O ingresso do ALB será gerenciado pelo AWS Load Balancer Controller via tags, não via regras estáticas.

#### Scenario: Comunicação entre nodes permitida
- **WHEN** um node EKS inicia comunicação com outro node EKS
- **THEN** o tráfego SHALL ser permitido em todas as portas pelo SG dos nodes

#### Scenario: Egresso irrestrito dos nodes
- **WHEN** um node EKS inicia conexão de saída (ex: pull de imagem, NAT Gateway)
- **THEN** todo tráfego de saída SHALL ser permitido (`0.0.0.0/0`)

### Requirement: Security Group para RDS PostgreSQL
O módulo SHALL criar um Security Group para o RDS que permita conexão na porta 5432 exclusivamente a partir do Security Group dos EKS nodes.

#### Scenario: Conexão do EKS ao RDS permitida na porta 5432
- **WHEN** um pod/node EKS tenta conectar ao RDS na porta 5432
- **THEN** a conexão SHALL ser permitida pelo SG do RDS

#### Scenario: Conexão de outras origens ao RDS negada
- **WHEN** uma origem externa (fora do SG dos EKS nodes) tenta conectar ao RDS na porta 5432
- **THEN** a conexão SHALL ser bloqueada pelo SG do RDS

#### Scenario: Egresso do RDS restrito
- **WHEN** o RDS tenta iniciar tráfego de saída
- **THEN** apenas tráfego necessário SHALL ser permitido (sem egresso irrestrito para internet)
