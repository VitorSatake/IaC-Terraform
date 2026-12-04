# live/service-bus

Provisiona o Resource Group `rg-messaging-<env>` e o Service Bus `<empresa>-<env>-sbns`
usando o módulo [`modules/service-bus`](../../modules/service-bus).

## Pré-requisitos

- Terraform >= 1.8.0
- `az login` com permissão na subscription de destino
- Storage Account para o state remoto (com versionamento e soft delete habilitados)

## Como usar

```bash
cp backend.hcl.example backend.hcl            # ajuste os valores do state remoto
cp terraform.tfvars.example terraform.tfvars  # ajuste as variáveis

terraform init -backend-config=backend.hcl
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

## Qualidade

```bash
tflint
tfsec .
checkov -d .
```
