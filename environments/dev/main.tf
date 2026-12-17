module "networking" {
  source             = "../../modules/networking"
  environment        = var.environment
  location           = var.location
  vnet_address_space = var.vnet_address_space
  subnets            = var.subnets
  nsgs               = var.nsgs
  nsg_rules          = var.nsg_rules
}