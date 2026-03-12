# Pipeline CI/CD — Infraestrutura Veronez (AWS)

## Visão Geral

Este documento descreve a pipeline CI/CD responsável pelo ciclo de vida da infraestrutura da empresa Veronez, gerenciada via Terraform. Os recursos provisionados e suas configurações são definidos inteiramente nos módulos Terraform do projeto.

A pipeline é disparada a cada push na branch main, cobrindo desde a validação do código até a aplicação das alterações no ambiente, garantindo qualidade e segurança antes de qualquer mudança na infraestrutura.

O fluxo é dividido em três fases:

- **Commit** — Push na branch main
- **CI (Integração Contínua)** — Validação automatizada do código Terraform (linting via TFLint e segurança via Trivy) e geração do Terraform Plan
- **CD (Entrega Contínua)** — Execução do Terraform Apply para provisionar/atualizar os recursos na AWS

---

## Arquitetura da Pipeline

```mermaid
flowchart LR
    subgraph COMMIT["Commit"]
        C1["Push na main"]
    end

    subgraph CI["CI — Integração Contínua"]
        CI1["Validação de Código\n(lint, security)"]
        CI2["Terraform Plan"]
        CI1 --> CI2
    end

    subgraph CD["CD — Entrega Contínua"]
        CD1["Terraform Apply"]
    end

    COMMIT --> CI --> CD

    style COMMIT fill:#0f3460,stroke:#16c79a,color:#fff
    style CI fill:#0f3460,stroke:#f5a623,color:#fff
    style CD fill:#0f3460,stroke:#e94560,color:#fff

    style C1 fill:#1a1a2e,stroke:#16c79a,color:#fff
    style CI1 fill:#1a1a2e,stroke:#f5a623,color:#fff
    style CI2 fill:#1a1a2e,stroke:#f5a623,color:#fff
    style CD1 fill:#1a1a2e,stroke:#e94560,color:#fff
```

---

## Triggers da Pipeline

```mermaid
flowchart LR
    A["Push"] -->|"main"| B["Validação + Apply"]
    C["Manual\n(workflow_dispatch)"] -->|"Qualquer branch"| D["Execução\nsob Demanda"]

    style A fill:#0f3460,stroke:#16c79a,color:#fff
    style B fill:#1a1a2e,stroke:#16c79a,color:#fff
    style C fill:#0f3460,stroke:#f5a623,color:#fff
    style D fill:#1a1a2e,stroke:#f5a623,color:#fff
```

---

## Etapas da Pipeline

### Etapa 1 — TFLint Linting

| Item | Descrição |
|------|-----------|
| **Objetivo** | Identificar erros de sintaxe, boas práticas não seguidas e problemas específicos do provider |
| **Ferramenta** | [TFLint](https://github.com/terraform-linters/tflint) |
| **Função** | Executa análise estática em todos os módulos do projeto utilizando plugins específicos do cloud provider (AWS, Azure, GCP). Valida convenções de nomenclatura, tipos de instância depreciados, configurações inválidas e boas práticas recomendadas pela comunidade. |
| **Critério de aprovação** | Zero erros e zero warnings classificados como `error` |

---

### Etapa 2 — Trivy Security Scan

| Item | Descrição |
|------|-----------|
| **Objetivo** | Identificar vulnerabilidades de segurança e misconfigurações na infraestrutura antes do deploy |
| **Ferramenta** | [Trivy](https://github.com/aquasecurity/trivy) |
| **Função** | Analisa todos os arquivos Terraform em busca de problemas de segurança, classificando os findings por severidade (CRITICAL, HIGH, MEDIUM, LOW). Gera relatório em formato SARIF para integração com o GitHub Security Dashboard. |
| **Critério de aprovação** | Zero findings com severidade HIGH ou CRITICAL |

**Classificação de severidade:**

```mermaid
flowchart LR
    C["🔴 CRITICAL"] -->|Bloqueia| P["Pipeline"]
    H["🟠 HIGH"] -->|Bloqueia| P
    M["🟡 MEDIUM"] -->|Warning| W["Não bloqueia"]
    L["🟢 LOW"] -->|Informativo| I["Registra no log"]

    style C fill:#d32f2f,stroke:#b71c1c,color:#fff
    style H fill:#e65100,stroke:#bf360c,color:#fff
    style M fill:#f9a825,stroke:#f57f17,color:#000
    style L fill:#2e7d32,stroke:#1b5e20,color:#fff
    style P fill:#1a1a2e,stroke:#e94560,color:#fff
    style W fill:#1a1a2e,stroke:#f5a623,color:#fff
    style I fill:#1a1a2e,stroke:#16c79a,color:#fff
```

---

### Etapa 3 — Validation Summary

| Item | Descrição |
|------|-----------|
| **Objetivo** | Consolidar os resultados de todas as etapas anteriores e produzir um relatório unificado de validação |
| **Ferramenta** | Script customizado + GitHub Actions Job Summary |
| **Função** | Coleta o status de cada etapa anterior e gera um relatório consolidado no PR. Aplica a regra de gate: se qualquer etapa obrigatória falhou, bloqueia o avanço da pipeline. Define labels automáticos no PR (`validation-passed` ou `validation-failed`) com base nos resultados. |
| **Critério de aprovação** | Todas as etapas obrigatórias com status `success` |

---

### Etapa 4 — Terraform Plan

| Item | Descrição |
|------|-----------|
| **Objetivo** | Gerar e apresentar o plano de execução, mostrando exatamente quais recursos serão criados, alterados ou destruídos |
| **Ferramenta** | `terraform plan` (nativo do Terraform CLI) |
| **Função** | Executa `terraform init` e `terraform plan`, salvando o plano em arquivo binário para uso posterior no apply. Posta o resumo do plan como comentário no Pull Request e armazena o artefato para rastreabilidade. Só executa se o Validation Summary for aprovado. |
| **Critério de aprovação** | Plan executado com sucesso, sem erros de configuração |

---

### Etapa 5 — Terraform Apply

| Item | Descrição |
|------|-----------|
| **Objetivo** | Aplicar as alterações de infraestrutura no ambiente |
| **Ferramenta** | `terraform apply` (nativo do Terraform CLI) |
| **Função** | Executa `terraform init` com o backend configurado e aplica o plan gerado. Utiliza variáveis de ambiente específicas (tfvars) do ambiente. Após o apply, executa smoke tests automatizados para validar que a infraestrutura foi provisionada corretamente. |
| **Critério de aprovação** | Apply executado com sucesso e smoke tests passando |

---

## Resumo das Ferramentas

```mermaid
flowchart TB
    subgraph QUALIDADE["🔍 Qualidade de Código"]
        F1["TFLint\nLinting e boas práticas"]
    end

    subgraph SEGURANCA["🔒 Segurança"]
        F2["Trivy\nVulnerabilidades de segurança"]
    end

    subgraph PLANEJAMENTO["📋 Planejamento"]
        F4["GitHub Actions\nValidation Summary"]
        F5["terraform plan\nPlanejamento de infra"]
    end

    subgraph DEPLOY["🚀 Deploy"]
        F6["terraform apply"]
    end

    QUALIDADE --> SEGURANCA
    SEGURANCA --> PLANEJAMENTO
    PLANEJAMENTO --> DEPLOY

    style QUALIDADE fill:#0f3460,stroke:#16c79a,color:#fff
    style SEGURANCA fill:#0f3460,stroke:#e94560,color:#fff
    style PLANEJAMENTO fill:#0f3460,stroke:#9b59b6,color:#fff
    style DEPLOY fill:#0f3460,stroke:#e94560,color:#fff
```

| # | Fase | Etapa | Ferramenta | Função |
|---|------|-------|------------|--------|
| 1 | CI | TFLint Linting | TFLint | Análise estática de erros, boas práticas e regras do provider |
| 2 | CI | Trivy Security Scan | Trivy | Detecção de vulnerabilidades e misconfigurações de segurança |
| 3 | CI | Validation Summary | GitHub Actions | Consolidação dos resultados e gate de qualidade |
| 4 | CI | Terraform Plan | `terraform plan` | Geração do plano de execução para revisão humana |
| 5 | CD | Terraform Apply | `terraform apply` | Aplicação da infraestrutura no ambiente |

---

## Pré-requisitos

### Secrets necessários

| Secret | Descrição |
|--------|-----------|
| `AWS_ACCESS_KEY_ID` | Credencial de acesso AWS (ou equivalente do cloud provider) |
| `AWS_SECRET_ACCESS_KEY` | Chave secreta AWS |

### Variables necessárias

| Variable | Descrição | Exemplo |
|----------|-----------|---------|
| `AWS_REGION` | Região padrão do provider | `us-east-1` |
| `TF_VERSION` | Versão do Terraform | `1.7.5` |

### Versões mínimas das ferramentas

| Ferramenta | Versão Mínima | Site |
|------------|---------------|------|
| Terraform | 1.7.x | [developer.hashicorp.com/terraform](https://developer.hashicorp.com/terraform/cli) |
| TFLint | 0.61.x | [github.com/terraform-linters/tflint](https://github.com/terraform-linters/tflint) |
| Trivy | 0.69.x | [aquasecurity.github.io/trivy](https://aquasecurity.github.io/trivy/) |
