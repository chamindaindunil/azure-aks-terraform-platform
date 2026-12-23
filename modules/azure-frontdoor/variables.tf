variable "environment" {
  description = "The environment name to use for naming resources."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group where the key vault will be created."
  type        = string
}

variable "tags" {
  description = "Tags to apply to the key vault."
  type        = map(string)
  default = {
    environment = "Terraform"
  }
}

variable "fd_sku_name" {
  type    = string
  default = "Standard_AzureFrontDoor"
}

variable "fd_response_timeout" {
  type    = number
  default = 120
}

variable "fd_endpoints" {
  description = "Azure Front Door endpoint configurations"
  type = set(string)
}

variable "fd_origin_groups" {
  type = map(object({
    session_affinity                   = optional(bool, false)
    additional_latency_in_milliseconds = optional(number, 50)
    sample_size                        = optional(number, 4)
    successful_samples_required        = optional(number, 3)
    health_probe_protocol              = optional(string, "Https")
    health_probe_interval_in_seconds   = optional(number, 60)
    health_probe_request_type          = optional(string, "HEAD")
    health_probe_path                  = optional(string, "/")
  }))
}

variable "fd_origins" {
  type = map(object({
    origin_group       = string
    host_name          = string
    origin_host_header = optional(string)
    priority           = optional(number, 1)
    weight             = optional(number, 1000)
  }))
}

variable "fd_domains" {
  type = map(object({
    host_name = string
    routes = list(string)
    certificate_type = optional(string, "ManagedCertificate")
  }))
}

variable "fd_routes" {
  type = map(object({
    endpoint               = string
    origin_group           = string
    origins                = list(string)
    domains                = list(string)
    host_name              = string
    patterns               = list(string)
    weight                 = number
    link_to_default_domain = optional(bool, false)

    cache = optional(object({
      query_string_caching_behavior = optional(string, "IgnoreQueryString")
      query_strings                 = optional(list(string), [])
      compression_enabled           = optional(bool, false)
      content_types_to_compress     = optional(list(string), [])
    }), null)
  }))
}

variable "fd_waf_enabled" {
  description = "Whether to create a Front Door WAF policy."
  type        = bool
  default     = true
}

variable "fd_waf_mode" {
  description = "WAF policy mode."
  type        = string
  default     = "Prevention"
}

variable "fd_waf_managed_rules" {
  description = "Managed WAF rule sets. These are added only to Premium Front Door policies."
  type = list(object({
    type    = string
    version = string
    action  = optional(string, "Block")
  }))
  default = [
    {
      type    = "Microsoft_DefaultRuleSet"
      version = "2.1"
      action  = "Block"
    },
    {
      type    = "Microsoft_BotManagerRuleSet"
      version = "1.0"
      action  = "Block"
    }
  ]
}

variable "fd_waf_custom_rules" {
  description = "Custom WAF rules applied regardless of the Front Door SKU."
  type = list(object({
    name     = string
    enabled  = optional(bool, true)
    priority = number
    type     = string
    action   = string
    match_conditions = list(object({
      match_variable = string
      operator       = string
      selector       = optional(string)
      negation       = optional(bool, false)
      match_values   = list(string)
    }))
    rate_limit_duration_in_minutes = optional(number)
    rate_limit_threshold           = optional(number)
  }))
  default = [
    {
      name           = "BlockSuspiciousUserAgents"
      enabled        = true
      priority       = 10
      type           = "MatchRule"
      action         = "Block"
      match_conditions = [
        {
          match_variable = "RequestHeader"
          operator       = "Contains"
          selector       = "User-Agent"
          negation       = false
          match_values   = ["nikto", "sqlmap", "acunetix"]
        }
      ]
    },
    {
      name           = "BlockAdminUri"
      enabled        = true
      priority       = 20
      type           = "MatchRule"
      action         = "Block"
      match_conditions = [
        {
          match_variable = "RequestUri"
          operator       = "BeginsWith"
          selector       = null
          negation       = false
          match_values   = ["/admin"]
        }
      ]
    },
    {
      name                           = "RateLimitRequests"
      enabled                        = true
      priority                       = 30
      type                           = "RateLimitRule"
      action                         = "Block"
      match_conditions = [
        {
          match_variable = "RequestUri"
          operator       = "BeginsWith"
          selector       = null
          negation       = false
          match_values   = ["/api"]
        }
      ]
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
    }
  ]
}