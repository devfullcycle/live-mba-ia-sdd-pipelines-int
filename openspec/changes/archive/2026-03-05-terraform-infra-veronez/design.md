## Context

A veronez.io não possui infraestrutura AWS provisionada via código. O objetivo é criar um projeto Terraform modular que provisione o ambiente de produção conforme especificado em `docs/INFRA.md`, usando AWS Provider v6.x e Terraform 1.11+ com backend S3 nativo (sem DynamoDB).

O ALB e seus Security Groups ficam fora do escopo do Terraform — serão gerenciados pelo AWS Load Balancer Controller instalado no EKS via Ingress.

## Goals / Non-Goals

**Goals:**
- Estrutura modular reutilizável (sem módulos de comunidade)
- Provisionar: VPC, Security Groups (EKS + RDS), EKS Cluster, RDS PostgreSQL
- Backend S3 com locking nativo (`use_lockfile = true`), bucket configurável via `terraform init`
- Código 100% Terraform sem scripts externos

**Non-Goals:**
- ALB, Target Groups e SG do ALB (gerenciados pelo AWS Load Balancer Controller)
- Pipeline CI/CD (escopo separado)
- Route 53, ACM, Secrets Manager (roadmap futuro)
- Ambiente de staging (fase posterior)
- Auto-scaling do node group

## Decisions

### Estrutura de módulos flat por recurso

```
infra/
├── versions.tf
├── backend.tf
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars
└── modules/
    ├── vpc/
    ├── security_groups/
    ├── eks/
    └── rds/
```

**Alternativa considerada:** módulo único monolítico (`infra.tf`).
**Decisão:** módulos separados — cada um com `main.tf`, `variables.tf` e `outputs.tf`. Permite reuso em futuro ambiente de staging e facilita code review isolado por componente.

### Backend S3 com locking nativo (sem DynamoDB)

`use_lockfile = true` disponível a partir do Terraform 1.11 (GA). O Terraform cria um arquivo `.tflock` no próprio bucket S3 para controle de concorrência.

**Alternativa considerada:** DynamoDB para locking (padrão anterior).
**Decisão:** DynamoDB deprecated no provider; `use_lockfile` elimina recurso adicional e reduz custo/complexidade.

Bucket passado via CLI para evitar hard-code no repositório:
```bash
terraform init -backend-config="bucket=<BUCKET_NAME>"
```

### AWS Provider v6.x, Terraform >= 1.11

**Decisão:** usar versões mais recentes disponíveis. Provider v6 traz melhorias de performance e recursos. Restrição `~> 6.0` garante compatibilidade sem quebras de major version.

### Security Groups isolados por camada

Três Security Groups:
- **SG EKS nodes**: ingresso do ALB (por tag, para o controller) + comunicação entre nodes; egresso liberado
- **SG RDS**: ingresso exclusivo do SG EKS nodes na porta 5432; egresso restrito

**Alternativa considerada:** SG único para todos os recursos privados.
**Decisão:** SGs separados aplicam princípio do menor privilégio e são referenciados individualmente pelos módulos.

### NAT Gateway em subnet pública us-east-1b

NAT Gateway posicionado em us-east-1b (10.0.1.0/24) com Elastic IP dedicado. Nodes EKS em ambas as AZs roteiam saída para internet via NAT.

**Alternativa considerada:** NAT Gateway por AZ (HA).
**Decisão:** Single NAT Gateway reduz custo (~$32/mês por NAT adicional). Adequado para fase inicial; pode ser expandido para HA futuramente.

### EKS com Managed Node Group fixo

2 nodes t3.medium, sem auto-scaling configurado.

**Decisão:** alinhado com a especificação atual. Auto-scaling pode ser adicionado posteriormente sem mudança de módulo — basta ajustar `min_size`, `max_size` e `desired_size`.

## Risks / Trade-offs

- **Single NAT Gateway** → ponto único de falha para saída de internet dos nodes. Mitigação: aceito na fase inicial; adicionar NAT por AZ quando HA for exigido.
- **Single-AZ RDS** → sem failover automático. Mitigação: backup automático habilitado (7 dias); Multi-AZ pode ser habilitado via parâmetro `multi_az = true` sem recriar o módulo.
- **Bucket S3 pré-existente** → o projeto assume que o bucket já existe. Mitigação: documentar no README o pré-requisito de criação manual do bucket (ou script bootstrap separado).
- **Senha do RDS via variável Terraform** → credencial no state. Mitigação: state criptografado no S3; rotação via Secrets Manager é item do roadmap.
- **K8s 1.35** → verificar disponibilidade da versão no EKS na época do apply; ajustar se necessário.

## Open Questions

- O bucket S3 para o state será criado manualmente ou via script bootstrap? (não bloqueante para o projeto)
- Qual o nome e a política de acesso IAM para o usuário/role que executará o Terraform?
