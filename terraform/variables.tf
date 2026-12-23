
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "uksouth"
}

variable "resource_group_name" {
  description = "GridPulse resource group name"
  type        = string
  default     = "rg-gridpulse-dev"
}

variable "cluster_name" {
  description = "AKS cluster name"
  type        = string
  default     = "gridpulse-aks"
}

variable "acr_name" {
  description = "Globally unique Azure Container Registry name"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.acr_name))
    error_message = "ACR name must contain 5-50 alphanumeric characters."
  }
}

variable "node_count" {
  description = "Number of AKS worker nodes"
  type        = number
  default     = 1
}

variable "node_vm_size" {
  description = "Azure VM size for AKS worker nodes"
  type        = string
  default     = "Standard_D2s_v3"
}
