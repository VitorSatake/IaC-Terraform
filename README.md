# IaC-Terraform

Infraestrutura como código em Terraform para Azure.

## Estrutura

```text
.
├── .gitignore
├── README.md
├── modules/                          # Módulos reutilizáveis (sem provider/backend)
│   └── service-bus/                  # Service Bus Namespace, filas, tópicos e subscriptions
│       ├── versions.tf
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── README.md
└── live/                             # Stacks implantáveis (cada pasta = um state)
    └── service-bus/                  # Resource Group + Service Bus (usa modules/service-bus)
        ├── versions.tf
        ├── providers.tf
        ├── backend.tf                # Backend azurerm (configuração parcial)
        ├── backend.hcl.example       # Modelo da configuração do state remoto
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        ├── terraform.tfvars.example  # Modelo das variáveis
        └── README.md
```

- **modules/**: código reutilizável. Não define provider nem backend.
- **live/**: usa os módulos e define o provider, o backend remoto e as variáveis de cada ambiente.

### Convenções

| Item | Padrão | Exemplo |
|------|--------|---------|
| Resource Group | `rg-<domínio>-<env>` | `rg-messaging-dev` |
| Service Bus Namespace | `<empresa>-<env>-sbns` | `acme-dev-sbns` |
| Tags obrigatórias | `Environment`, `Project`, `Owner`, `ManagedBy`, `CostCenter` | — |
| Região padrão | `eastus` | — |

Abreviação do ambiente: `dev`, `qa`, `uat` e `prd` (para `prod`).

## Pré-requisitos

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.8.0
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
- Permissão na subscription de destino para criar recursos e atribuir roles

## 1. Bootstrap do state remoto (uma vez por ambiente)

O backend `azurerm` **não cria** o Storage Account nem o container. Os dois precisam existir antes do `terraform init`.

> O nome do Storage Account precisa ser único no Azure inteiro e ter de 3 a 24 caracteres, só letras minúsculas e números.

```bash
az login
az account set --subscription "<SUBSCRIPTION_ID>"

az group create -n rg-tfstate-dev -l eastus

az storage account create \
  -n sttfstatedev001 -g rg-tfstate-dev -l eastus \
  --sku Standard_ZRS --kind StorageV2 \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false \
  --allow-shared-key-access false

# Versionamento + soft delete (recuperação do state)
az storage account blob-service-properties update \
  --account-name sttfstatedev001 -g rg-tfstate-dev \
  --enable-versioning true \
  --enable-delete-retention true --delete-retention-days 30 \
  --enable-container-delete-retention true --container-delete-retention-days 30

# Permissão de dados no storage (o backend usa autenticação Azure AD)
az role assignment create \
  --role "Storage Blob Data Contributor" \
  --assignee $(az ad signed-in-user show --query id -o tsv) \
  --scope $(az storage account show -n sttfstatedev001 -g rg-tfstate-dev --query id -o tsv)

# Aguarde de 1 a 5 minutos para a role propagar
az storage container create \
  -n tfstate --account-name sttfstatedev001 --auth-mode login
```

> Ser **Owner** da subscription não basta: Owner gerencia o recurso, mas não dá acesso de leitura e escrita aos blobs.
> A role **Storage Blob Data Contributor** é obrigatória, inclusive para o service principal do pipeline.

## 2. Deploy de uma stack (ex.: `live/service-bus`)

### 2.1 Login e subscription

```bash
az login
az account set --subscription "<SUBSCRIPTION_ID>"
az account show --query "{nome:name, id:id}" -o table
```

### 2.2 Configurar o backend

```bash
cd live/service-bus
cp backend.hcl.example backend.hcl
```

Edite o `backend.hcl`:

```hcl
resource_group_name  = "rg-tfstate-dev"
storage_account_name = "sttfstatedev001"   # o nome real do seu storage
container_name       = "tfstate"
key                  = "live/service-bus/dev.tfstate"
```

### 2.3 Configurar as variáveis

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edite pelo menos `subscription_id`, `company`, `owner` e `cost_center`.
O nome final do Service Bus é `<company>-<env>-sbns`, que também precisa ser único no Azure.

> `backend.hcl` e `terraform.tfvars` ficam fora do git (`.gitignore`). Só os arquivos `.example` são versionados.

### 2.4 Init, validação, plan e apply

```bash
terraform init -backend-config=backend.hcl
# Se o diretório já foi inicializado antes (ex.: com -backend=false), use:
# terraform init -reconfigure -backend-config=backend.hcl

terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Com o `terraform.tfvars.example` padrão, o plano cria 6 recursos:

- o resource group
- o namespace
- a fila `orders`
- o tópico `events`
- as subscriptions `billing` e `notification`

O namespace Standard costuma levar de 1 a 3 minutos para ficar pronto.

```bash
terraform output        # endpoint e IDs
```

### 2.5 Remover os recursos

```bash
terraform destroy
```

## Qualidade e segurança

```bash
terraform fmt -recursive
terraform validate
tflint
tfsec .
checkov -d .
terraform-docs markdown table modules/service-bus
```

## Erros comuns

| Erro | Causa | Solução |
|------|-------|---------|
| `403 AuthorizationPermissionMismatch` no `init` ou no `container create` | A role de dados no storage ainda não foi atribuída ou ainda não propagou | Atribua a role **Storage Blob Data Contributor** e espere alguns minutos |
| `ContainerNotFound` no `init` | O container do state não existe | Crie o container (`az storage container create ...`) |
| `Backend configuration changed` / `Backend initialization required` | O diretório foi inicializado com outro backend ou com `-backend=false` | `terraform init -reconfigure -backend-config=backend.hcl` |
| `Subscription ... not registered to use namespace Microsoft.ServiceBus` | Subscription nova, sem o provider registrado | `az provider register -n Microsoft.ServiceBus` |
| `NamespaceNameAlreadyInUse` / nome indisponível | Outra conta do Azure já usa esse nome | Troque o `company` no `terraform.tfvars` |
| Nome do Storage Account indisponível | O nome precisa ser único no Azure inteiro | Use outro nome e atualize o `backend.hcl` |
