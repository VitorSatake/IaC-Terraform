# Módulo: service-bus

Cria um **Azure Service Bus Namespace** com filas, tópicos e subscriptions opcionais.

## Padrões de segurança aplicados

- TLS mínimo `1.2`
- `local_auth_enabled = false` por padrão (SAS keys desabilitadas, acesso via Entra ID/RBAC)
- Managed Identity `SystemAssigned`
- Acesso público desabilitado por padrão no SKU **Premium** (use Private Endpoint).
  Basic/Standard não suportam Private Endpoint, então o acesso público fica habilitado por padrão.
- Diagnostic Settings opcionais para Log Analytics

## Uso

```hcl
module "service_bus" {
  source = "../../modules/service-bus"

  name                = "acme-dev-sbns"
  resource_group_name = "rg-messaging-dev"
  location            = "eastus"
  sku                 = "Standard"

  queues = {
    orders = { max_delivery_count = 5 }
  }

  topics = {
    events = {
      subscriptions = {
        billing = {}
      }
    }
  }

  tags = { Environment = "dev", ManagedBy = "Terraform" }
}
```

## Inputs

| Nome | Tipo | Default | Descrição |
|------|------|---------|-----------|
| `name` | string | — | Nome do namespace (globalmente único, 6-50 chars) |
| `resource_group_name` | string | — | Resource Group |
| `location` | string | — | Região |
| `sku` | string | `Standard` | `Basic`, `Standard` ou `Premium` |
| `capacity` | number | `1` | Messaging units (somente Premium) |
| `premium_messaging_partitions` | number | `1` | Partições (somente Premium) |
| `local_auth_enabled` | bool | `false` | Habilita SAS keys |
| `public_network_access_enabled` | bool | `null` | `null` = false no Premium, true nos demais |
| `queues` | map(object) | `{}` | Filas (chave = nome) |
| `topics` | map(object) | `{}` | Tópicos e subscriptions (chave = nome) |
| `log_analytics_workspace_id` | string | `null` | Habilita Diagnostic Settings |
| `tags` | map(string) | `{}` | Tags |

## Outputs

| Nome | Descrição |
|------|-----------|
| `id` | ID do namespace |
| `name` | Nome do namespace |
| `endpoint` | Endpoint do namespace |
| `identity_principal_id` | Principal ID da Managed Identity |
| `queue_ids` | Mapa nome => ID das filas |
| `topic_ids` | Mapa nome => ID dos tópicos |
| `subscription_ids` | Mapa `<topico>/<subscription>` => ID |

> Para regenerar a documentação: `terraform-docs markdown table .`
