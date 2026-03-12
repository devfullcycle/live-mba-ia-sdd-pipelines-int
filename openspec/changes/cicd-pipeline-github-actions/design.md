## Context

O projeto utiliza Terraform para gerenciar infraestrutura AWS (VPC, EKS, RDS, Security Groups). Atualmente nao existe automacao de validacao ou deploy — todas as alteracoes sao aplicadas manualmente via CLI local. O repositorio fica no GitHub, o que torna GitHub Actions a escolha natural para CI/CD.

O estado remoto do Terraform e armazenado em S3 com lock via DynamoDB (conforme padrao do projeto).

## Goals / Non-Goals

**Goals:**
- Automatizar validacao de codigo Terraform a cada push na main
- Bloquear merges com vulnerabilidades HIGH/CRITICAL ou erros de linting
- Gerar e publicar o Terraform Plan no PR antes de qualquer apply
- Executar o Terraform Apply automaticamente apos aprovacao do plan
- Integrar com GitHub Security Dashboard via SARIF

**Non-Goals:**
- Suporte a multiplos ambientes (staging/prod) — pipeline e para um unico ambiente
- Aprovacao humana manual antes do apply (o gate e automatico via Validation Summary)
- Smoke tests avancados alem de verificacao basica de recursos provisionados
- Configuracao de rotacao de secrets AWS

## Decisions

### Decisao 1: Dois workflows separados (ci.yml e cd.yml)

**Escolha**: Separar CI e CD em arquivos de workflow distintos.

**Rationale**: Permite reexecutar apenas o CD sem re-rodar todo o CI, e facilita visualizacao clara das fases no GitHub Actions. Alternativa de workflow unico com jobs sequenciais foi descartada pois acoplaria reexecucao de apply com revalidacao de codigo.

### Decisao 2: Salvar Terraform Plan como artefato

**Escolha**: Usar `actions/upload-artifact` para salvar o arquivo binario `.tfplan`.

**Rationale**: O CD precisa consumir exatamente o plan que foi validado no CI, evitando drift entre o que foi aprovado e o que sera aplicado. O plan e baixado no job de apply via `actions/download-artifact`.

### Decisao 3: Gate no Validation Summary, nao no job de apply

**Escolha**: O job de Validation Summary verifica status dos jobs anteriores e falha a pipeline se algum check obrigatorio falhou.

**Rationale**: Centraliza a logica de gate em um unico ponto, tornando mais facil auditar por que uma pipeline foi bloqueada. Alternativa de usar `needs` com `if: success()` em cada job deixaria a logica dispersa.

### Decisao 4: TFLint com plugin AWS

**Escolha**: Usar `terraform-linters/setup-tflint` com plugin `terraform-provider-aws`.

**Rationale**: O plugin AWS valida tipos de instancia, AMIs depreciadas e configuracoes especificas do provider, indo alem do linting basico de sintaxe Terraform.

### Decisao 5: Trivy com saida SARIF

**Escolha**: Gerar relatorio SARIF e fazer upload para GitHub Code Scanning.

**Rationale**: Integra os findings diretamente na aba "Security" do repositorio, permitindo rastreamento historico de vulnerabilidades sem ferramentas externas.

## Risks / Trade-offs

- **[Risco] Credentials AWS expostas em logs** → Mitigacao: usar `aws-actions/configure-aws-credentials` que mascara automaticamente as credenciais no output
- **[Risco] Plan gerado no CI pode ficar desatualizado se outro commit for mergeado antes do apply** → Mitigacao: o artefato do plan tem TTL curto e o apply valida o estado atual antes de aplicar
- **[Trade-off] Apply automatico sem aprovacao humana** → Aceito para este projeto como agilidade; pode ser revertido adicionando `environment` com reviewers no job de apply
- **[Risco] Custo de execucao do Trivy em repositorios grandes** → Mitigacao: Trivy executa apenas em arquivos `.tf`, limitando o escopo do scan
