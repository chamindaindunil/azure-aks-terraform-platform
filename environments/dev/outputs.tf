output "subnet_ids" {
  description = "A map of subnet names to their IDs."
  value       = module.azure-vnet.subnet_ids
}