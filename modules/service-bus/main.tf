locals {
  is_premium = var.sku == "Premium"

  public_network_access_enabled = coalesce(var.public_network_access_enabled, !local.is_premium)

  # Achata topics -> subscriptions para uso com for_each
  subscriptions = merge([
    for topic_name, topic in var.topics : {
      for sub_name, sub in topic.subscriptions :
      "${topic_name}/${sub_name}" => merge(sub, {
        topic_name = topic_name
        name       = sub_name
      })
    }
  ]...)
}

resource "azurerm_servicebus_namespace" "this" {
  name                          = var.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  sku                           = var.sku
  capacity                      = local.is_premium ? var.capacity : 0
  premium_messaging_partitions  = local.is_premium ? var.premium_messaging_partitions : 0
  local_auth_enabled            = var.local_auth_enabled
  public_network_access_enabled = local.public_network_access_enabled
  minimum_tls_version           = "1.2"

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags

  lifecycle {
    precondition {
      condition     = length(var.topics) == 0 || var.sku != "Basic"
      error_message = "Tópicos não são suportados no SKU Basic."
    }
  }
}

resource "azurerm_servicebus_queue" "this" {
  for_each = var.queues

  name         = each.key
  namespace_id = azurerm_servicebus_namespace.this.id

  max_delivery_count                   = each.value.max_delivery_count
  lock_duration                        = each.value.lock_duration
  max_size_in_megabytes                = each.value.max_size_in_megabytes
  default_message_ttl                  = each.value.default_message_ttl
  requires_session                     = each.value.requires_session
  requires_duplicate_detection         = each.value.requires_duplicate_detection
  dead_lettering_on_message_expiration = each.value.dead_lettering_on_message_expiration
  partitioning_enabled                 = each.value.partitioning_enabled
  batched_operations_enabled           = each.value.batched_operations_enabled
}

resource "azurerm_servicebus_topic" "this" {
  for_each = var.topics

  name         = each.key
  namespace_id = azurerm_servicebus_namespace.this.id

  max_size_in_megabytes        = each.value.max_size_in_megabytes
  default_message_ttl          = each.value.default_message_ttl
  requires_duplicate_detection = each.value.requires_duplicate_detection
  support_ordering             = each.value.support_ordering
  partitioning_enabled         = each.value.partitioning_enabled
  batched_operations_enabled   = each.value.batched_operations_enabled
}

resource "azurerm_servicebus_subscription" "this" {
  for_each = local.subscriptions

  name     = each.value.name
  topic_id = azurerm_servicebus_topic.this[each.value.topic_name].id

  max_delivery_count                   = each.value.max_delivery_count
  lock_duration                        = each.value.lock_duration
  default_message_ttl                  = each.value.default_message_ttl
  requires_session                     = each.value.requires_session
  dead_lettering_on_message_expiration = each.value.dead_lettering_on_message_expiration
  batched_operations_enabled           = each.value.batched_operations_enabled
}

resource "azurerm_monitor_diagnostic_setting" "this" {
  count = var.log_analytics_workspace_id == null ? 0 : 1

  name                       = "diag-${var.name}"
  target_resource_id         = azurerm_servicebus_namespace.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
