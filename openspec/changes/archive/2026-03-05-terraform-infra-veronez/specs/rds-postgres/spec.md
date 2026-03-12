## ADDED Requirements

### Requirement: DB Subnet Group dedicado para RDS
O módulo SHALL criar um DB Subnet Group usando exclusivamente as subnets privadas RDS (`10.0.10.0/24` e `10.0.11.0/24`), sem acesso à internet.

#### Scenario: Subnet Group criado com subnets RDS corretas
- **WHEN** o módulo rds é aplicado
- **THEN** o DB Subnet Group `veronez-io-db-subnet-group` SHALL referenciar as subnets das AZs `us-east-1a` e `us-east-1b` da camada RDS

### Requirement: RDS PostgreSQL 16 em instância db.t3.micro
O módulo SHALL criar uma instância RDS com engine PostgreSQL 16, classe `db.t3.micro`, em modo Single-AZ.

#### Scenario: RDS criado com engine e classe corretos
- **WHEN** o módulo rds é aplicado
- **THEN** a instância RDS SHALL ter `engine = postgresql`, `engine_version = 16`, `instance_class = db.t3.micro` e `multi_az = false`

### Requirement: Storage 20GB gp3
O módulo SHALL provisionar 20GB de storage do tipo `gp3` para a instância RDS.

#### Scenario: Storage alocado corretamente
- **WHEN** o módulo rds é aplicado
- **THEN** a instância RDS SHALL ter `allocated_storage = 20` e `storage_type = gp3`

### Requirement: Encryption at rest habilitado
O módulo SHALL habilitar criptografia em repouso na instância RDS via AWS KMS.

#### Scenario: RDS criado com storage encriptado
- **WHEN** o módulo rds é aplicado
- **THEN** a instância RDS SHALL ter `storage_encrypted = true`

### Requirement: Backup automático com retenção de 7 dias
O módulo SHALL habilitar backup automático na instância RDS com janela de retenção de 7 dias.

#### Scenario: Backup automático configurado
- **WHEN** o módulo rds é aplicado
- **THEN** a instância RDS SHALL ter `backup_retention_period = 7` e `backup_window` definido

### Requirement: RDS acessível apenas pelo SG dos EKS nodes
O módulo SHALL associar o Security Group do RDS (criado pelo módulo security_groups) à instância, garantindo que somente os nodes EKS possam conectar na porta 5432.

#### Scenario: RDS associado ao SG correto
- **WHEN** o módulo rds é aplicado
- **THEN** a instância RDS SHALL ter o `vpc_security_group_ids` referenciando exclusivamente o SG do RDS

### Requirement: RDS sem acesso público
O módulo SHALL garantir que a instância RDS não seja acessível publicamente.

#### Scenario: RDS com acesso público desabilitado
- **WHEN** o módulo rds é aplicado
- **THEN** a instância RDS SHALL ter `publicly_accessible = false`
