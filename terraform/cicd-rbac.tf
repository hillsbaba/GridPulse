variable "github_actions_principal_id" {
  description = "Object ID of the GitHub Actions service principal"
  type        = string
}

# Allow GitHub Actions to access and push images to ACR
resource "azurerm_role_assignment" "github_acr" {
  for_each = toset(["AcrPush", "Reader"])

  scope                = azurerm_container_registry.gridpulse_acr.id
  role_definition_name = each.value
  principal_id         = var.github_actions_principal_id
  principal_type       = "ServicePrincipal"
}

# Allow GitHub Actions to connect to AKS
resource "azurerm_role_assignment" "github_aks_user" {
  scope                = azurerm_kubernetes_cluster.gridpulse_aks.id
  role_definition_name = "Azure Kubernetes Service Cluster User Role"
  principal_id         = var.github_actions_principal_id
  principal_type       = "ServicePrincipal"
}

# Allow GitHub Actions to deploy into the GridPulse namespace
resource "azurerm_role_assignment" "github_aks_writer" {
  scope                = "${azurerm_kubernetes_cluster.gridpulse_aks.id}/namespaces/gridpulse"
  role_definition_name = "Azure Kubernetes Service RBAC Writer"
  principal_id         = var.github_actions_principal_id
  principal_type       = "ServicePrincipal"
}

# Allow the Terraform operator to administer the lab cluster
resource "azurerm_role_assignment" "aks_operator" {
  for_each = toset([
    "Azure Kubernetes Service Cluster User Role",
    "Azure Kubernetes Service RBAC Cluster Admin"
  ])

  scope                = azurerm_kubernetes_cluster.gridpulse_aks.id
  role_definition_name = each.value
  principal_id         = data.azurerm_client_config.gridpulse_current.object_id
}