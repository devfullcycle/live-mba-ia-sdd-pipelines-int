## ADDED Requirements

### Requirement: VPC dedicada com CIDR definido
O módulo SHALL criar uma VPC dedicada com CIDR `10.0.0.0/16` na região `us-east-1`, com DNS hostnames e DNS support habilitados.

#### Scenario: VPC criada com configurações corretas
- **WHEN** o módulo vpc é aplicado
- **THEN** uma VPC com CIDR `10.0.0.0/16` SHALL existir com `enable_dns_hostnames = true` e `enable_dns_support = true`

### Requirement: Subnets públicas em duas AZs
O módulo SHALL criar 2 subnets públicas para ALB e NAT Gateway, uma em cada AZ.

#### Scenario: Subnets públicas criadas nas AZs corretas
- **WHEN** o módulo vpc é aplicado
- **THEN** SHALL existir subnet pública `10.0.0.0/24` em `us-east-1a` e subnet pública `10.0.1.0/24` em `us-east-1b`, ambas com `map_public_ip_on_launch = true`

### Requirement: Subnets privadas para EKS em duas AZs
O módulo SHALL criar 2 subnets privadas para os nodes do EKS, uma em cada AZ, com tags necessárias para o AWS Load Balancer Controller.

#### Scenario: Subnets privadas EKS criadas com tags corretas
- **WHEN** o módulo vpc é aplicado
- **THEN** SHALL existir subnet privada `10.0.2.0/24` em `us-east-1a` e `10.0.3.0/24` em `us-east-1b`, ambas com a tag `kubernetes.io/role/internal-elb = 1`

### Requirement: Subnets privadas para RDS em duas AZs
O módulo SHALL criar 2 subnets privadas dedicadas ao RDS, sem rota para Internet Gateway ou NAT Gateway.

#### Scenario: Subnets privadas RDS isoladas
- **WHEN** o módulo vpc é aplicado
- **THEN** SHALL existir subnet privada `10.0.10.0/24` em `us-east-1a` e `10.0.11.0/24` em `us-east-1b`, sem rotas para internet

### Requirement: Internet Gateway vinculado à VPC
O módulo SHALL criar e associar um Internet Gateway à VPC para permitir tráfego de entrada/saída das subnets públicas.

#### Scenario: IGW criado e associado
- **WHEN** o módulo vpc é aplicado
- **THEN** um Internet Gateway SHALL estar associado à VPC e a route table das subnets públicas SHALL ter rota `0.0.0.0/0` apontando para o IGW

### Requirement: NAT Gateway em subnet pública com Elastic IP
O módulo SHALL criar um NAT Gateway na subnet pública de `us-east-1b` com um Elastic IP dedicado para permitir saída de internet dos nodes EKS.

#### Scenario: NAT Gateway com EIP provisionado
- **WHEN** o módulo vpc é aplicado
- **THEN** um Elastic IP SHALL ser alocado e associado a um NAT Gateway na subnet pública `10.0.1.0/24`

### Requirement: Route tables configuradas por camada
O módulo SHALL criar route tables separadas para subnets públicas (via IGW) e privadas EKS (via NAT Gateway). Subnets RDS não terão rota para internet.

#### Scenario: Route table pública roteia para IGW
- **WHEN** tráfego parte de uma subnet pública
- **THEN** a rota `0.0.0.0/0` SHALL apontar para o Internet Gateway

#### Scenario: Route table privada EKS roteia para NAT
- **WHEN** tráfego parte de uma subnet privada EKS
- **THEN** a rota `0.0.0.0/0` SHALL apontar para o NAT Gateway

#### Scenario: Subnets RDS sem rota para internet
- **WHEN** uma subnet RDS tenta rotear tráfego para a internet
- **THEN** não SHALL existir rota `0.0.0.0/0` na route table das subnets RDS
