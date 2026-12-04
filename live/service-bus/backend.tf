# State remoto no Azure Storage (com locking via blob lease).
# Configuração parcial: os valores ficam em backend.hcl (ver backend.hcl.example).
#   terraform init -backend-config=backend.hcl
terraform {
  backend "azurerm" {
    use_azuread_auth = true
  }
}
