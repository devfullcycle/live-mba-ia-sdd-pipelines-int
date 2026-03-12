## ADDED Requirements

### Requirement: Executar Terraform Apply usando o plan gerado no CI
O sistema SHALL executar `terraform apply` utilizando exatamente o arquivo `.tfplan` gerado e salvo no job de Terraform Plan, sem regenerar o plan.

#### Scenario: Apply executado com sucesso
- **WHEN** o artefato do plan esta disponivel e o Terraform Plan completou com sucesso
- **THEN** o `terraform apply` e executado sem interacao manual e a infraestrutura e provisionada

#### Scenario: Apply nao executado quando plan falhou
- **WHEN** o job de Terraform Plan falhou ou nao foi executado
- **THEN** o job de Terraform Apply nao e executado

### Requirement: Executar Terraform Apply apenas em push na branch main
O sistema SHALL executar o Terraform Apply somente em eventos de push na branch main ou em execucoes manuais via workflow_dispatch.

#### Scenario: Apply executado em push na main
- **WHEN** um push e realizado na branch main e o CI passou
- **THEN** o Terraform Apply e executado automaticamente

#### Scenario: Apply nao executado em outras branches
- **WHEN** um push e realizado em uma branch diferente de main
- **THEN** o job de Terraform Apply nao e executado

### Requirement: Executar smoke tests apos o apply
O sistema SHALL executar verificacoes basicas (smoke tests) apos o Terraform Apply para confirmar que os recursos foram provisionados corretamente.

#### Scenario: Smoke tests passam apos apply bem-sucedido
- **WHEN** o `terraform apply` completa sem erros
- **THEN** smoke tests automatizados sao executados e confirmam a disponibilidade dos recursos provisionados

#### Scenario: Falha nos smoke tests sinaliza problema apos apply
- **WHEN** o `terraform apply` completa mas os smoke tests falham
- **THEN** o job de apply e marcado como falha e uma notificacao de erro e gerada

### Requirement: Usar credenciais AWS via secrets do repositorio
O sistema SHALL autenticar na AWS utilizando os secrets `AWS_ACCESS_KEY_ID` e `AWS_SECRET_ACCESS_KEY` configurados no repositorio GitHub, via `aws-actions/configure-aws-credentials`.

#### Scenario: Autenticacao AWS bem-sucedida
- **WHEN** o job de apply e iniciado com secrets configurados
- **THEN** as credenciais AWS sao configuradas e mascaradas nos logs do workflow
