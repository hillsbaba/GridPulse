
output "resource_group_name" {
  description = "Azure Resource Group"
  value       = azurerm_resource_group.gridpulse_rg.name
}

output "aks_cluster_name" {
  description = "AKS cluster name"
  value       = azurerm_kubernetes_cluster.gridpulse_aks.name
}

output "acr_name" {
  description = "Azure Container Registry name"
  value       = azurerm_container_registry.gridpulse_acr.name
}

output "acr_login_server" {
  description = "ACR login server"
  value       = azurerm_container_registry.gridpulse_acr.login_server
}

output "aks_kube_config_command" {
  description = "Command to configure kubectl"
  value       = "az aks get-credentials --resource-group ${azurerm_resource_group.gridpulse_rg.name} --name ${azurerm_kubernetes_cluster.gridpulse_aks.name}"
}

output "aks_node_resource_group" {
  description = "AKS managed node resource group"
  value       = azurerm_kubernetes_cluster.gridpulse_aks.node_resource_group
}
