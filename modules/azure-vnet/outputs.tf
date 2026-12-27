output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "virtual_network" {
  value = {
    name                = azurerm_virtual_network.vnet.name
    id                  = azurerm_virtual_network.vnet.id
  }
}

output "subnet_ids" {
  description = "A map of subnet names to their IDs."
  value = {
    for subnet_key, subnet in azurerm_subnet.subnet : subnet_key => subnet.id
  }
}