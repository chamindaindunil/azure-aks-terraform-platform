resource "azurerm_network_security_group" "nsg" {
  count = length(var.nsgs)

  name                = "${var.environment}-${var.nsgs[count.index]}-nsg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  tags = var.tags

  depends_on = [azurerm_resource_group.rg]
}

resource "azurerm_network_security_rule" "nsg_rule" {
  for_each = var.nsg_rules

  network_security_group_name = "${var.environment}-${each.value.nsg_name}-nsg"
  name                        = each.value.name
  priority                    = each.value.priority
  direction                   = each.value.direction
  access                      = each.value.access
  protocol                    = each.value.protocol
  source_port_range           = each.value.source_port_range
  destination_port_range      = each.value.destination_port_range
  source_address_prefix       = each.value.source_address_prefix
  destination_address_prefix  = each.value.destination_address_prefix
  resource_group_name         = "${var.environment}-rg"

  depends_on = [azurerm_network_security_group.nsg]
}

resource "azurerm_subnet_network_security_group_association" "subnet_nsg_assoc" {
  count = length(var.nsgs)

  subnet_id                 = data.azurerm_subnet.subnet[count.index].id
  network_security_group_id = azurerm_network_security_group.nsg[count.index].id

  depends_on = [azurerm_subnet.subnet, azurerm_network_security_group.nsg]
}

data "azurerm_subnet" "subnet" {
  count = length(var.subnets)

  name                 = "${var.environment}-${keys(var.subnets)[count.index]}-subnet"
  virtual_network_name = azurerm_virtual_network.vnet.name
  resource_group_name  = azurerm_resource_group.rg.name

  depends_on = [azurerm_virtual_network.vnet, azurerm_subnet.subnet]
}