output "custom_domain_txt_records" {
  description = "The TXT records required for custom domain validation, including domain name, TXT record name, and value."
  value = {
    for domain_key, domain in azurerm_cdn_frontdoor_custom_domain.domain :
    domain.host_name => {
      domain_name     = domain.host_name
      txt_record_name = "_dnsauth.${domain.host_name}"
      value           = domain.validation_token
    }
  }
}