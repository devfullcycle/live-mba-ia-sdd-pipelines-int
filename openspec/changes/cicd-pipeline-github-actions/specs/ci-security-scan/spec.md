## ADDED Requirements

### Requirement: Executar Trivy scan em arquivos Terraform
O sistema SHALL executar Trivy em todos os arquivos Terraform do repositorio a cada push na branch main, verificando vulnerabilidades e misconfigurações.

#### Scenario: Nenhuma vulnerabilidade HIGH ou CRITICAL
- **WHEN** o codigo Terraform nao possui vulnerabilidades de severidade HIGH ou CRITICAL
- **THEN** o job de security scan completa com status success

#### Scenario: Vulnerabilidade HIGH ou CRITICAL bloqueia pipeline
- **WHEN** o codigo Terraform possui ao menos uma vulnerabilidade de severidade HIGH ou CRITICAL
- **THEN** o job de security scan falha e os jobs subsequentes sao bloqueados

#### Scenario: Vulnerabilidades MEDIUM e LOW nao bloqueiam
- **WHEN** o codigo Terraform possui apenas vulnerabilidades de severidade MEDIUM ou LOW
- **THEN** o job de security scan completa com status success e os findings sao registrados no log

### Requirement: Gerar relatorio SARIF e publicar no GitHub Security Dashboard
O sistema SHALL gerar o relatorio de seguranca em formato SARIF e fazer upload via `github/codeql-action/upload-sarif` para integracao com o GitHub Code Scanning.

#### Scenario: Relatorio SARIF publicado com sucesso
- **WHEN** o job de security scan e concluido
- **THEN** o arquivo SARIF e publicado na aba Security do repositorio GitHub

### Requirement: Usar Trivy versao minima 0.69.x
O sistema SHALL utilizar Trivy em versao igual ou superior a 0.69.x.

#### Scenario: Versao correta do Trivy
- **WHEN** o workflow de security scan e executado
- **THEN** a versao do Trivy utilizada e >= 0.69.x
