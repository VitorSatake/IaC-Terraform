variable "name" {
  type        = string
  description = "Nome do Service Bus Namespace (globalmente único)."

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{4,48}[a-zA-Z0-9]$", var.name))
    error_message = "O nome deve ter 6-50 caracteres, começar com letra, terminar com letra/número e conter apenas letras, números e hífens."
  }
}

variable "resource_group_name" {
  type        = string
  description = "Nome do Resource Group onde o namespace será criado."
}

variable "location" {
  type        = string
  description = "Região do Azure."
}

variable "sku" {
  type        = string
  description = "SKU do namespace: Basic, Standard ou Premium."
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "sku deve ser Basic, Standard ou Premium."
  }
}

variable "capacity" {
  type        = number
  description = "Messaging units (somente Premium: 1, 2, 4, 8 ou 16). Ignorado para Basic/Standard."
  default     = 1

  validation {
    condition     = contains([1, 2, 4, 8, 16], var.capacity)
    error_message = "capacity deve ser 1, 2, 4, 8 ou 16."
  }
}

variable "premium_messaging_partitions" {
  type        = number
  description = "Número de partições (somente Premium: 1, 2 ou 4)."
  default     = 1

  validation {
    condition     = contains([1, 2, 4], var.premium_messaging_partitions)
    error_message = "premium_messaging_partitions deve ser 1, 2 ou 4."
  }
}

variable "local_auth_enabled" {
  type        = bool
  description = "Habilita autenticação por SAS keys. Recomendado false (usar Entra ID/RBAC)."
  default     = false
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Habilita acesso público. Quando null: false para Premium (usar Private Endpoint) e true para Basic/Standard (que não suportam Private Endpoint)."
  default     = null
}

variable "queues" {
  type = map(object({
    max_delivery_count                   = optional(number, 10)
    lock_duration                        = optional(string, "PT1M")
    max_size_in_megabytes                = optional(number, 1024)
    default_message_ttl                  = optional(string)
    requires_session                     = optional(bool, false)
    requires_duplicate_detection         = optional(bool, false)
    dead_lettering_on_message_expiration = optional(bool, true)
    partitioning_enabled                 = optional(bool, false)
    batched_operations_enabled           = optional(bool, true)
  }))
  description = "Mapa de filas a criar. A chave é o nome da fila."
  default     = {}
}

variable "topics" {
  type = map(object({
    max_size_in_megabytes        = optional(number, 1024)
    default_message_ttl          = optional(string)
    requires_duplicate_detection = optional(bool, false)
    support_ordering             = optional(bool, false)
    partitioning_enabled         = optional(bool, false)
    batched_operations_enabled   = optional(bool, true)
    subscriptions = optional(map(object({
      max_delivery_count                   = optional(number, 10)
      lock_duration                        = optional(string, "PT1M")
      default_message_ttl                  = optional(string)
      requires_session                     = optional(bool, false)
      dead_lettering_on_message_expiration = optional(bool, true)
      batched_operations_enabled           = optional(bool, true)
    })), {})
  }))
  description = "Mapa de tópicos (e suas subscriptions) a criar. Requer SKU Standard ou Premium."
  default     = {}
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "ID do Log Analytics Workspace para Diagnostic Settings. Quando null, não cria diagnóstico."
  default     = null
}

variable "tags" {
  type        = map(string)
  description = "Tags aplicadas aos recursos."
  default     = {}
}
