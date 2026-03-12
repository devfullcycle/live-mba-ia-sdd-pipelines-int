# Veronez.io — Infraestrutura Cloud

## Objetivo

Provisionar e manter a infraestrutura cloud para executar as aplicações da empresa veronez.io, utilizando um cluster Kubernetes gerenciado e banco de dados PostgreSQL na AWS.

## Visão Geral

| Atributo | Valor |
|----------|-------|
| **Provedor** | AWS (Amazon Web Services) |
| **Região Principal** | us-east-1 (N. Virginia) |

---

## Diagrama Técnico

> Visão dos recursos provisionados e suas conexões.

```mermaid
graph TB
    Internet["Internet"] --> ALB["Application Load Balancer"]

    subgraph VPC["VPC - 10.0.0.0/16"]
        subgraph PublicA["Subnet Pública - us-east-1a\n10.0.0.0/24"]
            ALB
        end

        subgraph PublicB["Subnet Pública - us-east-1b\n10.0.1.0/24"]
            NAT["NAT Gateway"]
        end

        subgraph EKS["EKS Cluster"]
            subgraph PrivateEKSA["Subnet Privada EKS - us-east-1a\n10.0.2.0/24"]
                Node1["Node 1 - t3.medium"]
            end

            subgraph PrivateEKSB["Subnet Privada EKS - us-east-1b\n10.0.3.0/24"]
                Node2["Node 2 - t3.medium"]
            end
        end

        subgraph PrivateRDSA["Subnet Privada RDS - us-east-1a\n10.0.10.0/24"]
            RDS["RDS PostgreSQL\ndb.t3.micro"]
        end

        subgraph PrivateRDSB["Subnet Privada RDS - us-east-1b\n10.0.11.0/24"]
            RDSStandby["RDS Standby\n(futuro Multi-AZ)"]
        end
    end

    ALB --> Node1
    ALB --> Node2
    Node1 --> RDS
    Node2 --> RDS
    Node1 --> NAT
    Node2 --> NAT
    NAT --> Internet
```

---

## Componentes

### Cluster Kubernetes (Amazon EKS)

| Atributo | Valor |
|----------|-------|
| Serviço | Amazon EKS |
| Versão do Kubernetes | 1.35 (latest stable) |
| Tipo de Node Group | Managed Node Group |
| Tipo de Instância | t3.medium (2 vCPU, 4 GB RAM) |
| Quantidade de Nodes | 2 |
| AMI | Amazon EKS optimized Amazon Linux 2023 |
| Scaling | Fixo: 2 nodes (sem auto-scaling) |
| Região | us-east-1 |

### Banco de Dados (Amazon RDS for PostgreSQL)

| Atributo | Valor |
|----------|-------|
| Serviço | Amazon RDS |
| Engine | PostgreSQL 16 |
| Classe da Instância | db.t3.micro (2 vCPU, 1 GB RAM) |
| Storage | 20 GB gp3 |
| Multi-AZ | Não (Single-AZ) |
| Backup Automático | Habilitado (7 dias de retenção) |
| Porta | 5432 |
| Encryption at Rest | Habilitado (AWS KMS) |

### Rede

#### VPC

| Atributo | Valor |
|----------|-------|
| Tipo | VPC dedicada |
| CIDR | 10.0.0.0/16 |
| Região | us-east-1 |
| Subnets Públicas | 2 (us-east-1a, us-east-1b) — ALB e NAT Gateway (10.0.0.0/24, 10.0.1.0/24) |
| Subnets Privadas (EKS) | 2 (us-east-1a, us-east-1b) — EKS Nodes (10.0.2.0/24, 10.0.3.0/24) |
| Subnets Privadas (RDS) | 2 (us-east-1a, us-east-1b) — DB Subnet Group dedicado (10.0.10.0/24, 10.0.11.0/24) |
| Finalidade | Isolar todos os recursos da infraestrutura veronez.io |

#### DB Subnet Group (RDS)

| Atributo | Valor |
|----------|-------|
| Nome | veronez-io-db-subnet-group |
| Subnets | 2 subnets privadas dedicadas (us-east-1a, us-east-1b) |
| CIDR | 10.0.10.0/24, 10.0.11.0/24 |
| Finalidade | Isolar o RDS PostgreSQL em subnets privadas sem acesso à internet |

> O RDS é provisionado exclusivamente em subnets privadas via DB Subnet Group dedicado, sem rota para Internet Gateway ou NAT Gateway, garantindo que o banco de dados não tenha acesso externo.

#### Application Load Balancer (ALB)

| Atributo | Valor |
|----------|-------|
| Porta de entrada | 80 (HTTP) / 443 (HTTPS) |
| Redirect | HTTP → HTTPS (301) |
| Destino | EKS Node Group (via AWS Load Balancer Controller) |

#### Security Groups

| Atributo | Valor |
|----------|-------|
| SG do ALB | Entrada: 80/443 de 0.0.0.0/0 — Saída: todas as portas para SG do EKS |
| SG do EKS Nodes | Entrada: todas as portas do SG do ALB e entre nodes — Saída: todo tráfego |
| SG do RDS | Entrada: 5432 apenas do SG do EKS Nodes — Saída: restrita |

#### DNS / Domínio

| Atributo | Valor |
|----------|-------|
| Status | Planejado |
| Serviço | Amazon Route 53 |

> Ainda não configurado. Previsto para fase posterior.

---

## Mapa de Aplicações

> Aplicações hospedadas nesta infraestrutura.

| Aplicação | Repositório |
|-----------|-------------|
| A definir | A definir |

> Ainda não configurado. Previsto para fase inicial de deploy.

---

## How-To

### Acessar o cluster EKS

```bash
# Instalar AWS CLI
# https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html

# Configurar credenciais AWS
aws configure

# Atualizar kubeconfig para o cluster EKS
aws eks update-kubeconfig --name veronez-io-cluster --region us-east-1

# Verificar conexão com o cluster
kubectl get nodes
kubectl cluster-info
```

### Conectar no banco de dados

```bash
# Obter endpoint do RDS
aws rds describe-db-instances \
  --db-instance-identifier veronez-io-postgres \
  --query 'DBInstances[0].Endpoint.Address' \
  --output text \
  --region us-east-1

# Conectar via psql (necessário estar na VPC ou via bastion/port-forward)
# Opção 1: Via kubectl port-forward de um pod com acesso
kubectl run psql-client --rm -it --image=postgres:16 -- \
  psql -h <ENDPOINT_RDS> -U postgres -d postgres

# Opção 2: Via psql local (requer conectividade com a VPC)
psql -h <ENDPOINT_RDS> -p 5432 -U postgres -d postgres
```

### Aplicar mudanças na infraestrutura

```bash
# Inicializar Terraform
terraform init

# Validar configuração
terraform validate

# Planejar mudanças
terraform plan -out=tfplan

# Aplicar mudanças (requer aprovação)
terraform apply tfplan

# Verificar estado atual
terraform state list
```

---

## Segurança

### Isolamento de Rede

- VPC dedicada (10.0.0.0/16) isola todos os recursos da infraestrutura
- EKS Nodes e RDS estão em subnets privadas, sem acesso direto à internet
- RDS aceita conexões apenas do Security Group dos EKS Nodes na porta 5432
- O único ponto de entrada externo é o ALB nas subnets públicas
- NAT Gateway permite que os nodes acessem a internet para pull de imagens

### Security Groups

- **ALB**: aceita tráfego HTTP (80) e HTTPS (443) da internet; envia tráfego apenas para os nodes do EKS
- **EKS Nodes**: aceita tráfego do ALB e comunicação entre nodes; acesso de saída via NAT Gateway
- **RDS**: aceita conexões na porta 5432 exclusivamente do Security Group dos EKS Nodes

### Acesso ao Cluster EKS

- Autenticação via AWS IAM integrada com Kubernetes RBAC
- Utilização de EKS Access Entries para gerenciar permissões
- Endpoint da API do cluster configurado como privado + público com restrição de CIDR

### Gestão de Secrets

- AWS Secrets Manager para armazenamento e distribuição de credenciais do banco de dados e secrets das aplicações
- Credenciais do RDS utilizam senha estática definida no Terraform, sem rotação automática via Secrets Manager
- Integração com EKS via CSI Secrets Store Driver

---

## Políticas

### Acesso

- Roles IAM separadas para administradores, desenvolvedores e CI/CD
- Integração com Identity Provider (SSO) para acesso centralizado — Planejado
- Princípio do **menor privilégio**: cada membro recebe apenas as permissões necessárias

### Gestão de Mudanças

- Toda infraestrutura gerenciada via **Terraform** com estado remoto no S3 + DynamoDB para lock
- Alterações passam por **code review** via Pull Request antes do apply
- Alterações manuais via console são **proibidas** — qualquer drift deve ser corrigido via IaC

### Incidentes

| Severidade | Descrição | Tempo de resposta |
|------------|-----------|-------------------|
| **Crítica** | Serviço totalmente indisponível | Imediato |
| **Alta** | Degradação significativa de performance | Até 1 hora |
| **Média** | Funcionalidade secundária indisponível | Até 4 horas |
| **Baixa** | Problema cosmético ou melhoria | Próximo ciclo |

- O responsável pelo incidente documenta um **post-mortem** após a resolução
- Incidentes críticos geram revisão de infraestrutura

---

## Disaster Recovery

### Escopo

Este plano cobre a restauração dos serviços em caso de falha grave na infraestrutura.

### Backup

| Recurso | Estratégia | Frequência | Retenção |
|---------|-----------|------------|----------|
| RDS PostgreSQL | Automated Backup + Point-in-Time Recovery | Diário (automático) | 7 dias |
| RDS PostgreSQL | Manual Snapshots | Antes de mudanças críticas | Até exclusão manual |
| EKS Cluster | Infraestrutura reproduzível via Terraform | N/A | Código versionado no Git |
| Kubernetes Workloads | Manifests versionados no Git | N/A | Código versionado no Git |

### Passos de Restauração

1. **Avaliar o impacto** — identificar quais componentes foram afetados
2. **Notificar responsáveis** — comunicar stakeholders sobre o incidente
3. **Restaurar infraestrutura** — executar `terraform apply` para reprovisionar recursos
4. **Restaurar banco de dados** — utilizar Point-in-Time Recovery ou snapshot para restore via console ou CLI:
   ```bash
   aws rds restore-db-instance-to-point-in-time \
     --source-db-instance-identifier veronez-io-postgres \
     --target-db-instance-identifier veronez-io-postgres-restored \
     --restore-time "2026-01-01T00:00:00Z" \
     --region us-east-1
   ```
5. **Validar serviços** — verificar health checks e conectividade dos componentes
6. **Documentar post-mortem** — registrar causa raiz, impacto e ações preventivas

### Contatos de Emergência

| Papel | Responsável | Canal |
|-------|-------------|-------|
| Infraestrutura | A definir | A definir |

---

## Previsão de Custo

> Preços obtidos via **AWS Pricing API** (`aws pricing get-products`) em 07/02/2026 para a região **us-east-1**.

### Produção

| Recurso | Especificação | Preço unitário (API) | Custo/mês (USD) |
|---------|---------------|---------------------|-----------------|
| EKS Control Plane | 1 cluster (730h/mês) | $0.10/hora | $73.00 |
| EC2 (EKS Nodes) | 2x t3.medium On-Demand (730h/mês cada) | $0.0416/hora | $60.74 |
| RDS PostgreSQL | db.t3.micro Single-AZ (730h/mês) | $0.018/hora | $13.14 |
| RDS Storage | 20 GB gp3 | $0.08/GB-mês | $1.60 |
| NAT Gateway | 1x NAT Gateway (730h/mês) | $0.045/hora | $32.85 |
| NAT Gateway (dados) | Estimativa ~10 GB/mês processados | $0.045/GB | $0.45 |
| Application Load Balancer | 1x ALB (730h/mês) | $0.0225/hora | $16.43 |
| ALB (LCU) | Estimativa ~1 LCU médio (730h/mês) | $0.008/LCU-hora | $5.84 |
| EBS (Nodes) | 2x 20 GB gp3 | $0.08/GB-mês | $3.20 |
| **Total Produção** | | | **~$207.25/mês** |

> Valores baseados em preços On-Demand da região us-east-1 obtidos via AWS Pricing API. Custos de transferência de dados, CloudWatch e Route 53 não estão incluídos. Consulte [AWS Pricing Calculator](https://calculator.aws/) para simulações personalizadas. Savings Plans ou Reserved Instances podem reduzir custos em até 72%.

---

## Troubleshooting

### Amazon EKS

| Sintoma | Causa provável | Solução |
|---------|---------------|---------|
| Nodes não entram no cluster (NotReady) | IAM Role do node incorreta ou `aws-auth` ConfigMap desconfigurado | Verificar se a IAM Role do node está mapeada corretamente: `eksctl get iamidentitymapping --cluster veronez-io-cluster` |
| `error: You must be logged in to the server (Unauthorized)` | Kubeconfig desatualizado ou IAM sem permissão | Atualizar kubeconfig: `aws eks update-kubeconfig --name veronez-io-cluster --region us-east-1` |
| Pods em estado `Pending` | Recursos insuficientes nos nodes | Verificar recursos: `kubectl describe nodes` e considerar escalar o node group |
| Insufficient capacity na criação do cluster | AZ sem capacidade disponível | Recriar utilizando AZs diferentes conforme sugerido pela mensagem de erro |
| Pods sem acesso à internet | NAT Gateway não configurado ou route table incorreta | Verificar route table das subnets privadas apontando para o NAT Gateway |

### Amazon RDS PostgreSQL

| Sintoma | Causa provável | Solução |
|---------|---------------|---------|
| `Connection timed out` ao conectar no banco | Security Group não permite acesso na porta 5432 | Verificar se o SG do RDS permite ingress do SG dos EKS Nodes na porta 5432 |
| `FATAL: database "name" does not exist` | Nome do banco incorreto na connection string | Usar o database padrão `postgres` ou verificar o nome correto do banco |
| Latência alta nas queries | Instância subdimensionada ou queries não otimizadas | Habilitar Performance Insights, analisar slow queries e considerar upgrade da instância |
| Storage cheio | Dados crescendo além do provisionado | Habilitar storage autoscaling ou aumentar manualmente o storage alocado |
| Falha na conexão após reboot | Endpoint DNS pode ter mudado (Multi-AZ failover) | Utilizar sempre o endpoint DNS do RDS (nunca IP fixo); verificar se a aplicação reconecta automaticamente |

---

## Decisões Técnicas (ADRs)

### Por que Amazon EKS?

- **Serviço gerenciado**: AWS gerencia o control plane do Kubernetes, reduzindo overhead operacional
- **Integração nativa**: Integração com IAM, VPC, ALB, CloudWatch e outros serviços AWS
- **Escalabilidade**: Managed Node Groups com auto-scaling facilitam o crescimento da infraestrutura
- **Ecossistema**: Compatível com todo o ecossistema Kubernetes (Helm, ArgoCD, etc.)

### Por que Amazon RDS for PostgreSQL?

- **Gerenciamento simplificado**: Backups automáticos, patching e failover gerenciados pela AWS
- **Point-in-Time Recovery**: Recuperação granular do banco de dados em caso de falha
- **PostgreSQL**: Banco relacional open-source robusto, com excelente suporte a JSON, extensões e performance
- **Encryption**: Suporte nativo a encryption at rest e in transit

### Por que Terraform?

- **Multi-cloud**: Permite expansão futura para outros provedores sem trocar de ferramenta
- **Declarativo**: Estado desejado definido em código, facilitando revisão e auditoria
- **Comunidade**: Ampla comunidade, módulos prontos e documentação extensa para AWS
- **State Management**: Controle preciso do estado da infraestrutura com lock e versionamento

### Por que região us-east-1?

- **Custo**: Uma das regiões com menor custo na AWS
- **Serviços**: Maior disponibilidade de serviços e features mais recentes
- **Latência**: Adequada para aplicações com público predominantemente nas Américas

---

## Evolução / Roadmap

| Item | Prioridade | Descrição |
|------|-----------|-----------|
| Configurar DNS com Route 53 | Alta | Configurar domínio e certificado SSL/TLS via ACM |
| Implementar CI/CD | Alta | Pipeline automatizado para deploy das aplicações no EKS |
| Configurar monitoramento | Alta | CloudWatch Container Insights + Prometheus/Grafana para observabilidade |
| Habilitar Multi-AZ no RDS | Média | Aumentar disponibilidade do banco de dados com failover automático |
| Implementar Secrets Manager | Média | Centralizar gestão de secrets com CSI Secrets Store Driver (sem rotação automática de senha do RDS) |
| Adicionar ambiente de Staging | Média | Ambiente separado para homologação antes do deploy em produção |
| Implementar backup cross-region | Baixa | Replicar snapshots do RDS para outra região para DR |
| Configurar SSO/Identity Provider | Baixa | Acesso centralizado via AWS IAM Identity Center |
| Implementar network policies | Baixa | Restringir comunicação entre pods com Calico ou Cilium |
