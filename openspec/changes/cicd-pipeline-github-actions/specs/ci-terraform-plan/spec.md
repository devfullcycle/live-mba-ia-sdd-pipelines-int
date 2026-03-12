## ADDED Requirements

### Requirement: Executar Terraform Plan apos aprovacao do Validation Summary
O sistema SHALL executar `terraform init` e `terraform plan` somente quando o Validation Summary tiver status success.

#### Scenario: Plan executado apos CI aprovado
- **WHEN** o Validation Summary completa com status success
- **THEN** o job de Terraform Plan e executado e gera o arquivo de plan

#### Scenario: Plan nao executado quando CI falha
- **WHEN** o Validation Summary falha
- **THEN** o job de Terraform Plan nao e executado

#### Scenario: Erro no plan bloqueia o apply
- **WHEN** o `terraform plan` retorna erro de configuracao
- **THEN** o job de Terraform Plan falha e o job de Terraform Apply nao e executado

### Requirement: Salvar artefato do plan para uso no apply
O sistema SHALL salvar o arquivo binario `.tfplan` como artefato do workflow via `actions/upload-artifact` para ser consumido pelo job de Terraform Apply.

#### Scenario: Artefato salvo com sucesso
- **WHEN** o `terraform plan` completa com sucesso
- **THEN** o arquivo `.tfplan` e disponibilizado como artefato do workflow run

### Requirement: Publicar resumo do plan como comentario no PR
O sistema SHALL postar o output resumido do `terraform plan` como comentario no Pull Request correspondente.

#### Scenario: Comentario de plan publicado no PR
- **WHEN** o Terraform Plan e executado com sucesso
- **THEN** o output do plan (recursos a criar, modificar e destruir) e publicado como comentario no PR

### Requirement: Usar Terraform versao minima 1.7.x
O sistema SHALL utilizar Terraform em versao igual ou superior a 1.7.x via variavel `TF_VERSION` do repositorio.

#### Scenario: Versao correta do Terraform configurada
- **WHEN** o workflow e iniciado
- **THEN** a versao do Terraform instalada corresponde ao valor da variable `TF_VERSION` e e >= 1.7.x
