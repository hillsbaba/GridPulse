
# Common tags for all project resources
data "azurerm_client_config" "gridpulse_current" {}
locals {
  common_tags = {
    Project     = "GridPulse"
    Environment = "Development"
    ManagedBy   = "Terraform"
  }
}

# 1. Azure Resource Group
resource "azurerm_resource_group" "gridpulse_rg" {
  name     = var.resource_group_name
  location = var.location

  tags = local.common_tags
}

# 2. Azure Virtual Network
resource "azurerm_virtual_network" "gridpulse_vnet" {
  name                = "gridpulse-vnet"
  address_space       = ["10.20.0.0/16"]
  location            = azurerm_resource_group.gridpulse_rg.location
  resource_group_name = azurerm_resource_group.gridpulse_rg.name

  tags = local.common_tags
}

# 3. AKS Subnet
resource "azurerm_subnet" "aks_subnet" {
  name                 = "aks-subnet"
  resource_group_name  = azurerm_resource_group.gridpulse_rg.name
  virtual_network_name = azurerm_virtual_network.gridpulse_vnet.name
  address_prefixes     = ["10.20.1.0/24"]
}

# Create a user-assigned identity for AKS
resource "azurerm_user_assigned_identity" "aks_identity" {
  name                = "gridpulse-aks-identity"
  resource_group_name = azurerm_resource_group.gridpulse_rg.name
  location            = azurerm_resource_group.gridpulse_rg.location

  tags = local.common_tags
}

# Give AKS identity permission to manage its subnet
resource "azurerm_role_assignment" "aks_network_contributor" {
  scope                = azurerm_subnet.aks_subnet.id
  role_definition_name = "Network Contributor"

  principal_id   = azurerm_user_assigned_identity.aks_identity.principal_id
  principal_type = "ServicePrincipal"
}

# 4. Azure Container Registry
resource "azurerm_container_registry" "gridpulse_acr" {
  name                = var.acr_name
  resource_group_name = azurerm_resource_group.gridpulse_rg.name
  location            = azurerm_resource_group.gridpulse_rg.location

  sku           = "Basic"
  admin_enabled = false

  tags = local.common_tags
}

# 5. Azure Kubernetes Service
resource "azurerm_kubernetes_cluster" "gridpulse_aks" {
  name                = var.cluster_name
  location            = azurerm_resource_group.gridpulse_rg.location
  resource_group_name = azurerm_resource_group.gridpulse_rg.name

  dns_prefix = "${var.cluster_name}-dns"
  sku_tier   = "Free"

  identity {
    type = "UserAssigned"

    identity_ids = [
      azurerm_user_assigned_identity.aks_identity.id
    ]
  }

  # AKS default system node pool
  default_node_pool {
    name           = "system"
    node_count     = var.node_count
    vm_size        = "Standard_D2as_v6"
    vnet_subnet_id = azurerm_subnet.aks_subnet.id
  }

  # AKS networking configuration
  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    pod_cidr            = "10.244.0.0/16"
    load_balancer_sku   = "standard"
  }

  role_based_access_control_enabled = true
  local_account_disabled            = true

  azure_active_directory_role_based_access_control {
    tenant_id          = data.azurerm_client_config.gridpulse_current.tenant_id
    azure_rbac_enabled = true
  }

  tags = local.common_tags

  # Ensure network permissions are assigned before AKS creation
  depends_on = [
    azurerm_role_assignment.aks_network_contributor
  ]
}

# 6. Give AKS permission to pull images from ACR
resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = azurerm_container_registry.gridpulse_acr.id
  role_definition_name = "AcrPull"

  principal_id = azurerm_kubernetes_cluster.gridpulse_aks.kubelet_identity[0].object_id

  principal_type = "ServicePrincipal"
}

