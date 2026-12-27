locals {
  waf_name = substr(
    join("", regexall("[a-z0-9]", lower("${var.environment}fdwaf"))),
    0,
    128
  )
}

resource "azurerm_cdn_frontdoor_firewall_policy" "waf_policy" {
  count = var.fd_waf_enabled ? 1 : 0

  name                = local.waf_name
  resource_group_name = var.resource_group_name
  sku_name            = var.fd_sku_name
  enabled             = true
  mode                = var.fd_waf_mode

  dynamic "managed_rule" {
    for_each = var.fd_sku_name == "Premium_AzureFrontDoor" ? var.fd_waf_managed_rules : []

    content {
      type    = managed_rule.value.type
      version = managed_rule.value.version
      action  = managed_rule.value.action
    }
  }

  dynamic "custom_rule" {
    for_each = var.fd_waf_custom_rules

    content {
      name     = custom_rule.value.name
      enabled  = custom_rule.value.enabled
      priority = custom_rule.value.priority
      type     = custom_rule.value.type
      action   = custom_rule.value.action
      rate_limit_duration_in_minutes = (
        custom_rule.value.type == "RateLimitRule"
        ? custom_rule.value.rate_limit_duration_in_minutes
        : null
      )
      rate_limit_threshold = (
        custom_rule.value.type == "RateLimitRule"
        ? custom_rule.value.rate_limit_threshold
        : null
      )

      dynamic "match_condition" {
        for_each = custom_rule.value.match_conditions

        content {
          match_variable     = match_condition.value.match_variable
          operator           = match_condition.value.operator
          negation_condition = match_condition.value.negation
          selector           = match_condition.value.selector
          match_values       = match_condition.value.match_values
        }
      }
    }
  }

  tags = var.tags
}

resource "azurerm_cdn_frontdoor_security_policy" "waf_security_policy" {
  count = var.fd_waf_enabled ? 1 : 0

  name                     = "${var.environment}-fdwaf-securitypolicy"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.fd_profile.id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = var.fd_waf_enabled ? azurerm_cdn_frontdoor_firewall_policy.waf_policy[0].id : null

      association {
        dynamic "domain" {
          for_each = azurerm_cdn_frontdoor_custom_domain.domain

          content {
            cdn_frontdoor_domain_id = domain.value.id
          }
        }

        # Matching all paths; update this list to match only specific paths if needed, e.g., ["/api/*", "/images/*"]
        patterns_to_match = ["/*"]
      }
    }
  }
}