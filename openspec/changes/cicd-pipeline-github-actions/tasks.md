## 1. Configuracao do Repositorio GitHub

- [ ] 1.1 Criar secret `AWS_ACCESS_KEY_ID` no repositorio GitHub
- [ ] 1.2 Criar secret `AWS_SECRET_ACCESS_KEY` no repositorio GitHub
- [ ] 1.3 Criar variable `AWS_REGION` com o valor da regiao AWS utilizada
- [ ] 1.4 Criar variable `TF_VERSION` com a versao do Terraform (ex: 1.7.5)
- [ ] 1.5 Criar labels `validation-passed` e `validation-failed` no repositorio GitHub

## 2. Estrutura de Arquivos do Workflow

- [x] 2.1 Criar diretorio `.github/workflows/` na raiz do repositorio
- [x] 2.2 Criar arquivo `.github/workflows/ci.yml` para o workflow de integracao continua
- [x] 2.3 Criar arquivo `.github/workflows/cd.yml` para o workflow de entrega continua

## 3. Workflow de CI — TFLint Linting

- [x] 3.1 Configurar trigger do ci.yml para push na main e workflow_dispatch
- [x] 3.2 Adicionar job `linting` que instala TFLint >= 0.61.x via `terraform-linters/setup-tflint`
- [x] 3.3 Configurar plugin AWS no TFLint (`.tflint.hcl`)
- [x] 3.4 Executar `tflint --recursive` em todos os modulos Terraform
- [x] 3.5 Configurar job para falhar em erros e continuar em warnings

## 4. Workflow de CI — Trivy Security Scan

- [x] 4.1 Adicionar job `security-scan` que instala Trivy >= 0.69.x
- [x] 4.2 Configurar Trivy para escanear apenas arquivos `.tf` (IaC scan)
- [x] 4.3 Configurar para bloquear em severidades HIGH e CRITICAL
- [x] 4.4 Configurar saida em formato SARIF
- [x] 4.5 Adicionar step de upload do SARIF via `github/codeql-action/upload-sarif`

## 5. Workflow de CI — Validation Summary

- [x] 5.1 Adicionar job `validation-summary` com dependencia nos jobs de linting e security-scan
- [x] 5.2 Implementar logica de gate: falhar se qualquer etapa obrigatoria falhou
- [x] 5.3 Gerar relatorio consolidado e publicar no GitHub Actions Job Summary (`$GITHUB_STEP_SUMMARY`)
- [x] 5.4 Implementar adicao automatica de label `validation-passed` ou `validation-failed` no PR via GitHub API

## 6. Workflow de CI — Terraform Plan

- [x] 6.1 Adicionar job `terraform-plan` com dependencia em `validation-summary`
- [x] 6.2 Configurar autenticacao AWS via `aws-actions/configure-aws-credentials`
- [x] 6.3 Instalar Terraform via `hashicorp/setup-terraform` usando a variable `TF_VERSION`
- [x] 6.4 Executar `terraform init` com backend S3 configurado
- [x] 6.5 Executar `terraform plan -out=tfplan.binary` e salvar saida em arquivo de texto
- [x] 6.6 Publicar resumo do plan como comentario no PR via GitHub API
- [x] 6.7 Fazer upload do artefato `.tfplan` via `actions/upload-artifact`

## 7. Workflow de CD — Terraform Apply

- [x] 7.1 Configurar trigger do cd.yml para push na main (apos CI) e workflow_dispatch
- [x] 7.2 Adicionar job `terraform-apply` com dependencia no sucesso do workflow de CI
- [x] 7.3 Configurar autenticacao AWS via `aws-actions/configure-aws-credentials`
- [x] 7.4 Instalar Terraform via `hashicorp/setup-terraform`
- [x] 7.5 Baixar artefato do plan via `actions/download-artifact`
- [x] 7.6 Executar `terraform init` com backend configurado
- [x] 7.7 Executar `terraform apply tfplan.binary` sem interacao manual
- [x] 7.8 Implementar smoke tests basicos para validar recursos provisionados (EKS, RDS, VPC)
