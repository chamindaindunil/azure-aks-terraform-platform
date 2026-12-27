resource "azurerm_cdn_frontdoor_profile" "fd_profile" {
  name                     = "${var.environment}-fd"
  resource_group_name      = var.resource_group_name
  sku_name                 = var.fd_sku_name
  response_timeout_seconds = var.fd_response_timeout

  tags = var.tags
}

resource "azurerm_cdn_frontdoor_endpoint" "endpoint" {
  for_each = var.fd_endpoints

  name                     = "${var.environment}-${each.value}-endpoint"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.fd_profile.id

  tags = var.tags
}

resource "azurerm_cdn_frontdoor_origin_group" "origin_group" {
  for_each = var.fd_origin_groups

  name                     = "${var.environment}-${each.key}-og"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.fd_profile.id
  session_affinity_enabled = each.value.session_affinity

  load_balancing {
    additional_latency_in_milliseconds = each.value.additional_latency_in_milliseconds
    sample_size                        = each.value.sample_size
    successful_samples_required        = each.value.successful_samples_required
  }

  health_probe {
    protocol            = each.value.health_probe_protocol
    interval_in_seconds = each.value.health_probe_interval_in_seconds
    request_type        = each.value.health_probe_request_type
    path                = each.value.health_probe_path
  }
}

resource "azurerm_cdn_frontdoor_origin" "origin" {
  for_each = var.fd_origins

  name = "${var.environment}-${each.key}-origin"
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.origin_group[each.value.origin_group].id
  enabled = true
  certificate_name_check_enabled = true
  host_name = each.value.host_name
  http_port = 80
  https_port = 443
  origin_host_header = each.value.origin_host_header
  priority = each.value.priority
  weight = each.value.weight
}

resource "azurerm_cdn_frontdoor_custom_domain" "domain" {
  for_each = var.fd_domains

  name = "${var.environment}-${each.key}-domain"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.fd_profile.id
  host_name = each.value.host_name

  tls {
    certificate_type = each.value.certificate_type
  }
}

resource "azurerm_cdn_frontdoor_route" "route" {
  for_each = var.fd_routes

  name = "${var.environment}-${each.key}-route"
  cdn_frontdoor_endpoint_id = azurerm_cdn_frontdoor_endpoint.endpoint[each.value.endpoint].id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.origin_group[each.value.origin_group].id
  cdn_frontdoor_origin_ids = [ 
    for origin in each.value.origins:
    azurerm_cdn_frontdoor_origin.origin[origin].id
   ]
  cdn_frontdoor_custom_domain_ids = [ 
    for domain in each.value.domains:
    azurerm_cdn_frontdoor_custom_domain.domain[domain].id ]
  enabled = true
  forwarding_protocol = "HttpsOnly"
  https_redirect_enabled = true
  patterns_to_match = each.value.patterns
  supported_protocols = [ "Http", "Https" ]
  link_to_default_domain = each.value.link_to_default_domain

  dynamic "cache" {
    for_each = each.value.cache == null ? [] : [each.value.cache]

    content {
      query_string_caching_behavior = cache.value.query_string_caching_behavior
      compression_enabled = cache.value.compression_enabled
      content_types_to_compress = cache.value.content_types_to_compress
      query_strings = (cache.value.query_string_caching_behavior == "IncludeSpecifiedQueryStrings" || cache.value.query_string_caching_behavior == "IgnoreSpecifiedQueryStrings") ? cache.value.query_strings : null
    }
  }
}

resource "azurerm_cdn_frontdoor_custom_domain_association" "domain_associations" {
  for_each = var.fd_domains

  cdn_frontdoor_custom_domain_id = azurerm_cdn_frontdoor_custom_domain.domain[each.key].id
  cdn_frontdoor_route_ids = [
    for route in each.value.routes :
    azurerm_cdn_frontdoor_route.route[route].id
  ]
}