## ADDED Requirements

### Requirement: Consolidar resultados de CI e aplicar gate de qualidade
O sistema SHALL coletar o status dos jobs de linting e security scan e bloquear o avanco da pipeline caso qualquer etapa obrigatoria tenha falhado.

#### Scenario: Todos os checks passam
- **WHEN** os jobs de linting e security scan completam com status success
- **THEN** o Validation Summary completa com status success e a pipeline avanca para o Terraform Plan

#### Scenario: Qualquer check falha bloqueia o avanco
- **WHEN** pelo menos um dos jobs obrigatorios (linting ou security scan) falha
- **THEN** o Validation Summary falha e os jobs de Terraform Plan e Apply nao sao executados

### Requirement: Publicar relatorio consolidado no Job Summary do GitHub Actions
O sistema SHALL gerar e publicar um relatorio consolidado na aba "Summary" do workflow run no GitHub Actions, mostrando o status de cada etapa.

#### Scenario: Relatorio publicado com status de cada etapa
- **WHEN** o Validation Summary e executado
- **THEN** um relatorio com o status (success/failure) de cada etapa de CI e publicado no GitHub Actions Job Summary

### Requirement: Aplicar labels automaticos no PR com base no resultado
O sistema SHALL adicionar automaticamente o label `validation-passed` ou `validation-failed` no Pull Request de acordo com o resultado do Validation Summary.

#### Scenario: Label validation-passed aplicado
- **WHEN** o Validation Summary completa com sucesso
- **THEN** o label `validation-passed` e adicionado ao PR correspondente

#### Scenario: Label validation-failed aplicado
- **WHEN** o Validation Summary falha
- **THEN** o label `validation-failed` e adicionado ao PR correspondente
