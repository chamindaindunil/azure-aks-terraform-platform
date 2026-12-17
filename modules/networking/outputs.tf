output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "virtual_network" {
  value = {
    name                = azurerm_virtual_network.vnet.name
    id                  = azurerm_virtual_network.vnet.id
  }
}

output "subnets" {
  value = { for s in azurerm_subnet.subnet : s.name => { id = s.id } }
}