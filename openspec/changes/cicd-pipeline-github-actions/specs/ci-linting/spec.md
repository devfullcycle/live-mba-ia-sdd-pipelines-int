## ADDED Requirements

### Requirement: Executar TFLint em todos os modulos Terraform
O sistema SHALL executar TFLint com plugin AWS em todos os arquivos `.tf` do repositorio a cada push na branch main e em execucoes manuais via workflow_dispatch.

#### Scenario: Codigo valido passa no linting
- **WHEN** um push e feito na branch main com codigo Terraform sem erros
- **THEN** o job de linting completa com status success e nenhum erro e reportado

#### Scenario: Erro de linting bloqueia a pipeline
- **WHEN** o codigo Terraform contem erros classificados como `error` pelo TFLint
- **THEN** o job de linting falha e os jobs subsequentes sao bloqueados

#### Scenario: Warning nao bloqueia a pipeline
- **WHEN** o codigo Terraform contem avisos classificados como `warning` pelo TFLint
- **THEN** o job de linting completa com status success e os warnings sao registrados no log

### Requirement: Usar TFLint versao minima 0.61.x
O sistema SHALL instalar TFLint em versao igual ou superior a 0.61.x via `terraform-linters/setup-tflint` action.

#### Scenario: Versao correta instalada
- **WHEN** o workflow e iniciado
- **THEN** a versao do TFLint instalada e >= 0.61.x conforme configuracao do workflow
