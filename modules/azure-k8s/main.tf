locals {
  cluster_name               = "${var.environment}-aks"
  use_autoscaling            = var.enable_default_autoscaling
  system_autoscale_min_count = var.enable_default_autoscaling ? var.system_node_count : null
  system_autoscale_max_count = var.enable_default_autoscaling ? (2 * var.system_node_count - 1) : null
  worker_autoscale_min_count = var.enable_worker_autoscaling ? 1 : null
  worker_autoscale_max_count = var.enable_worker_autoscaling ? (2 * var.worker_node_count - 1) : null
}

resource "azurerm_kubernetes_cluster" "aks_cluster" {
  name                = local.cluster_name
  location            = var.location
  resource_group_name = var.resource_group_name
  kubernetes_version  = var.k8s_version
  dns_prefix          = var.dns_prefix == "" ? local.cluster_name : var.dns_prefix
  sku_tier            = var.k8s_sku_tier

  default_node_pool {
    name                 = "System"
    vm_size              = var.system_node_vmsku_size
    node_count           = var.system_node_count
    os_disk_size_gb      = var.node_os_disk_size_gb
    vnet_subnet_id       = var.subnet_id
    type                 = "VirtualMachineScaleSets"
    zones                = local.use_autoscaling ? ["1", "2", "3"] : null
    auto_scaling_enabled = local.use_autoscaling
    min_count            = local.system_autoscale_min_count
    max_count            = local.system_autoscale_max_count
  }

  node_provisioning_profile {
    default_node_pools = "Auto"
    mode               = "Auto"
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin      = "azure"
    network_policy      = "azure"
    network_plugin_mode = "overlay"
  }

  tags = var.tags
}

resource "azurerm_kubernetes_cluster_node_pool" "worker" {
  name                  = "worker"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks_cluster.id
  vm_size               = var.worker_node_vmsku_size
  os_disk_size_gb       = var.node_os_disk_size_gb
  node_count            = var.worker_node_count
  vnet_subnet_id        = var.subnet_id
  zones                 = [ "1", "2", "3" ]
  auto_scaling_enabled  = var.enable_worker_autoscaling
  min_count             = local.worker_autoscale_min_count
  max_count             = local.worker_autoscale_max_count
  
  tags = var.tags
}