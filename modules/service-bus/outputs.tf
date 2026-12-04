output "id" {
  value       = azurerm_servicebus_namespace.this.id
  description = "ID do Service Bus Namespace."
}

output "name" {
  value       = azurerm_servicebus_namespace.this.name
  description = "Nome do Service Bus Namespace."
}

output "endpoint" {
  value       = azurerm_servicebus_namespace.this.endpoint
  description = "Endpoint do namespace (sb://<nome>.servicebus.windows.net/)."
}

output "identity_principal_id" {
  value       = azurerm_servicebus_namespace.this.identity[0].principal_id
  description = "Principal ID da Managed Identity (SystemAssigned) do namespace."
}

output "queue_ids" {
  value       = { for k, q in azurerm_servicebus_queue.this : k => q.id }
  description = "Mapa nome => ID das filas."
}

output "topic_ids" {
  value       = { for k, t in azurerm_servicebus_topic.this : k => t.id }
  description = "Mapa nome => ID dos tópicos."
}

output "subscription_ids" {
  value       = { for k, s in azurerm_servicebus_subscription.this : k => s.id }
  description = "Mapa <topico>/<subscription> => ID das subscriptions."
}
