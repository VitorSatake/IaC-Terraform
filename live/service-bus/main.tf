locals {
  env_short = {
    dev  = "dev"
    qa   = "qa"
    uat  = "uat"
    prod = "prd"
  }[var.environment]

  common_tags = {
    Environment = var.environment
    Project     = var.project
    Owner       = var.owner
    ManagedBy   = "Terraform"
    CostCenter  = var.cost_center
  }
}

resource "azurerm_resource_group" "this" {
  name     = "rg-messaging-${local.env_short}"
  location = var.location
  tags     = local.common_tags
}

module "service_bus" {
  source = "../../modules/service-bus"

  name                       = "${var.company}-${local.env_short}-sbns"
  resource_group_name        = azurerm_resource_group.this.name
  location                   = azurerm_resource_group.this.location
  sku                        = var.sku
  queues                     = var.queues
  topics                     = var.topics
  log_analytics_workspace_id = var.log_analytics_workspace_id
  tags                       = local.common_tags
}
