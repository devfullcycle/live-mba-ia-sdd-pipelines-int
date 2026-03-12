## Why

O projeto possui infraestrutura Terraform sem automação de validacao e deploy. Toda alteracao na infraestrutura e aplicada manualmente, sem garantias de qualidade ou seguranca, aumentando o risco de erros e falhas em producao.

## What Changes

- Criacao de workflow GitHub Actions para CI com TFLint, Trivy e Terraform Plan
- Criacao de workflow GitHub Actions para CD com Terraform Apply
- Implementacao de Validation Summary com gate de qualidade e labels automaticos no PR
- Configuracao de triggers: push na main e workflow_dispatch manual
- Integracao com GitHub Security Dashboard via relatório SARIF do Trivy
- Armazenamento de artefatos do Terraform Plan para rastreabilidade

## Capabilities

### New Capabilities
- `ci-linting`: Validacao estatica do codigo Terraform via TFLint com plugins AWS
- `ci-security-scan`: Varredura de vulnerabilidades e misconfigurações via Trivy com saida SARIF
- `ci-validation-summary`: Consolidacao dos resultados de CI e gate de qualidade com labels no PR
- `ci-terraform-plan`: Geracao e publicacao do plano Terraform como comentario no PR
- `cd-terraform-apply`: Aplicacao da infraestrutura na AWS com smoke tests apos o deploy

### Modified Capabilities

## Impact

- Novo diretorio `.github/workflows/` com arquivos de workflow
- Necessidade de configurar secrets `AWS_ACCESS_KEY_ID` e `AWS_SECRET_ACCESS_KEY` no repositorio
- Necessidade de configurar variables `AWS_REGION` e `TF_VERSION` no repositorio
- Ferramentas requeridas: Terraform >= 1.7.x, TFLint >= 0.61.x, Trivy >= 0.69.x
