output "resource_group_name" {
  value       = azurerm_resource_group.this.name
  description = "Nome do Resource Group."
}

output "service_bus_namespace_id" {
  value       = module.service_bus.id
  description = "ID do Service Bus Namespace."
}

output "service_bus_endpoint" {
  value       = module.service_bus.endpoint
  description = "Endpoint do Service Bus Namespace."
}

output "queue_ids" {
  value       = module.service_bus.queue_ids
  description = "IDs das filas."
}

output "topic_ids" {
  value       = module.service_bus.topic_ids
  description = "IDs dos tópicos."
}
