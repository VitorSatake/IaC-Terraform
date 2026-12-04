variable "subscription_id" {
  type        = string
  description = "ID da subscription Azure de destino."
}

variable "company" {
  type        = string
  description = "Prefixo da empresa usado na nomenclatura."

  validation {
    condition     = can(regex("^[a-z0-9]{2,10}$", var.company))
    error_message = "company deve ter 2-10 caracteres minúsculos alfanuméricos."
  }
}

variable "environment" {
  type        = string
  description = "Ambiente de deploy."

  validation {
    condition     = contains(["dev", "qa", "uat", "prod"], var.environment)
    error_message = "environment deve ser dev, qa, uat ou prod."
  }
}

variable "location" {
  type        = string
  description = "Região do Azure."
  default     = "eastus"
}

variable "project" {
  type        = string
  description = "Nome do projeto (tag)."
}

variable "owner" {
  type        = string
  description = "Responsável pelos recursos (tag)."
}

variable "cost_center" {
  type        = string
  description = "Centro de custo (tag)."
}

variable "sku" {
  type        = string
  description = "SKU do Service Bus."
  default     = "Standard"
}

variable "queues" {
  type        = any
  description = "Filas a criar (ver variável queues do módulo)."
  default     = {}
}

variable "topics" {
  type        = any
  description = "Tópicos e subscriptions a criar (ver variável topics do módulo)."
  default     = {}
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "ID do Log Analytics Workspace para diagnóstico (opcional)."
  default     = null
}
