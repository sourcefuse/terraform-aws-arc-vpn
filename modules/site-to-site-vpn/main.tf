# Create the Customer Gateway
resource "aws_customer_gateway" "this" {
  bgp_asn         = var.customer_gateway_config.bgp_asn
  certificate_arn = var.customer_gateway_config.certificate_arn
  device_name     = var.customer_gateway_config.device_name
  ip_address      = var.customer_gateway_config.ip_address
  type            = var.customer_gateway_config.type
  tags = merge(
    {
      Name = coalesce(var.customer_gateway_config.name, var.name)
    },
    var.tags
  )
}

# Create the Virtual Private Gateway (VGW)
resource "aws_vpn_gateway" "this" {
  count = var.vpn_gateway_config.create ? 1 : 0

  vpc_id            = var.vpn_gateway_config.vpc_id
  amazon_side_asn   = var.vpn_gateway_config.amazon_side_asn
  availability_zone = var.vpn_gateway_config.availability_zone
  tags = merge(
    {
      Name = var.name
    },
    var.tags
  )
}

# Main VPN connection resource
resource "aws_vpn_connection" "this" {
  customer_gateway_id = aws_customer_gateway.this.id
  type                = aws_customer_gateway.this.type
  vpn_gateway_id      = local.vpn_gateway_id
  transit_gateway_id  = var.vpn_connection_config.transit_gateway_id
  static_routes_only  = var.vpn_connection_config.static_routes_only
  enable_acceleration = var.vpn_connection_config.enable_acceleration

  # Tunnel 1 options (null values fall back to AWS defaults)
  tunnel1_inside_cidr                     = local.tunnel1.inside_cidr
  tunnel1_inside_ipv6_cidr                = local.tunnel1.inside_ipv6_cidr
  tunnel1_preshared_key                   = local.tunnel1.preshared_key
  tunnel1_dpd_timeout_action              = local.tunnel1.dpd_timeout_action
  tunnel1_dpd_timeout_seconds             = local.tunnel1.dpd_timeout_seconds
  tunnel1_enable_tunnel_lifecycle_control = local.tunnel1.enable_tunnel_lifecycle_control
  tunnel1_ike_versions                    = local.tunnel1.ike_versions
  tunnel1_phase1_dh_group_numbers         = local.tunnel1.phase1_dh_group_numbers
  tunnel1_phase1_encryption_algorithms    = local.tunnel1.phase1_encryption_algorithms
  tunnel1_phase1_integrity_algorithms     = local.tunnel1.phase1_integrity_algorithms
  tunnel1_phase1_lifetime_seconds         = local.tunnel1.phase1_lifetime_seconds
  tunnel1_phase2_dh_group_numbers         = local.tunnel1.phase2_dh_group_numbers
  tunnel1_phase2_encryption_algorithms    = local.tunnel1.phase2_encryption_algorithms
  tunnel1_phase2_integrity_algorithms     = local.tunnel1.phase2_integrity_algorithms
  tunnel1_phase2_lifetime_seconds         = local.tunnel1.phase2_lifetime_seconds
  tunnel1_rekey_fuzz_percentage           = local.tunnel1.rekey_fuzz_percentage
  tunnel1_rekey_margin_time_seconds       = local.tunnel1.rekey_margin_time_seconds
  tunnel1_replay_window_size              = local.tunnel1.replay_window_size
  tunnel1_startup_action                  = local.tunnel1.startup_action

  # Tunnel 2 options (null values fall back to AWS defaults)
  tunnel2_inside_cidr                     = local.tunnel2.inside_cidr
  tunnel2_inside_ipv6_cidr                = local.tunnel2.inside_ipv6_cidr
  tunnel2_preshared_key                   = local.tunnel2.preshared_key
  tunnel2_dpd_timeout_action              = local.tunnel2.dpd_timeout_action
  tunnel2_dpd_timeout_seconds             = local.tunnel2.dpd_timeout_seconds
  tunnel2_enable_tunnel_lifecycle_control = local.tunnel2.enable_tunnel_lifecycle_control
  tunnel2_ike_versions                    = local.tunnel2.ike_versions
  tunnel2_phase1_dh_group_numbers         = local.tunnel2.phase1_dh_group_numbers
  tunnel2_phase1_encryption_algorithms    = local.tunnel2.phase1_encryption_algorithms
  tunnel2_phase1_integrity_algorithms     = local.tunnel2.phase1_integrity_algorithms
  tunnel2_phase1_lifetime_seconds         = local.tunnel2.phase1_lifetime_seconds
  tunnel2_phase2_dh_group_numbers         = local.tunnel2.phase2_dh_group_numbers
  tunnel2_phase2_encryption_algorithms    = local.tunnel2.phase2_encryption_algorithms
  tunnel2_phase2_integrity_algorithms     = local.tunnel2.phase2_integrity_algorithms
  tunnel2_phase2_lifetime_seconds         = local.tunnel2.phase2_lifetime_seconds
  tunnel2_rekey_fuzz_percentage           = local.tunnel2.rekey_fuzz_percentage
  tunnel2_rekey_margin_time_seconds       = local.tunnel2.rekey_margin_time_seconds
  tunnel2_replay_window_size              = local.tunnel2.replay_window_size
  tunnel2_startup_action                  = local.tunnel2.startup_action

  tunnel_inside_ip_version                = var.vpn_connection_config.tunnel_inside_ip_version
  local_ipv4_network_cidr                 = var.vpn_connection_config.local_ipv4_network_cidr
  local_ipv6_network_cidr                 = var.vpn_connection_config.local_ipv6_network_cidr
  outside_ip_address_type                 = var.vpn_connection_config.outside_ip_address_type
  remote_ipv4_network_cidr                = var.vpn_connection_config.remote_ipv4_network_cidr
  remote_ipv6_network_cidr                = var.vpn_connection_config.remote_ipv6_network_cidr
  transport_transit_gateway_attachment_id = var.vpn_connection_config.transport_transit_gateway_attachment_id

  lifecycle {
    precondition {
      condition     = !((var.vpn_gateway_config.create || var.vpn_connection_config.vpn_gateway_id != null) && var.vpn_connection_config.transit_gateway_id != null)
      error_message = "A VPN connection cannot use both a Virtual Private Gateway and a Transit Gateway. When transit_gateway_id is set, set vpn_gateway_config.create = false and leave vpn_connection_config.vpn_gateway_id null."
    }
    precondition {
      condition     = var.vpn_gateway_config.create || var.vpn_connection_config.vpn_gateway_id != null || var.vpn_connection_config.transit_gateway_id != null
      error_message = "A VPN connection needs a target: create a VGW (vpn_gateway_config.create = true), pass vpn_connection_config.vpn_gateway_id, or pass vpn_connection_config.transit_gateway_id."
    }
  }

  # VPN Logging configuration
  dynamic "tunnel1_log_options" {
    for_each = var.vpn_connection_config.tunnel_config.tunnel1.log_enabled ? [1] : []
    content {
      cloudwatch_log_options {
        log_group_arn     = var.vpn_connection_config.tunnel_config.tunnel1.log_group_arn == null ? aws_cloudwatch_log_group.tunnel1[0].arn : var.vpn_connection_config.tunnel_config.tunnel1.log_group_arn
        log_output_format = var.vpn_connection_config.tunnel_config.tunnel1.log_output_format
        log_enabled       = var.vpn_connection_config.tunnel_config.tunnel1.log_enabled
      }

    }
  }
  dynamic "tunnel2_log_options" {
    for_each = var.vpn_connection_config.tunnel_config.tunnel2.log_enabled ? [1] : []
    content {
      cloudwatch_log_options {
        log_group_arn     = var.vpn_connection_config.tunnel_config.tunnel2.log_group_arn == null ? aws_cloudwatch_log_group.tunnel2[0].arn : var.vpn_connection_config.tunnel_config.tunnel2.log_group_arn
        log_output_format = var.vpn_connection_config.tunnel_config.tunnel2.log_output_format
        log_enabled       = var.vpn_connection_config.tunnel_config.tunnel2.log_enabled
      }

    }
  }

  tags = merge(
    {
      Name = var.name
    },
    var.tags
  )
}

# VPN connection routes (if static routes are enabled)
resource "aws_vpn_connection_route" "this" {
  for_each = { for obj in nonsensitive(var.vpn_connection_config.routes) : obj.destination_cidr_block => obj }

  destination_cidr_block = each.key
  vpn_connection_id      = aws_vpn_connection.this.id
}

# # VPN CloudWatch Logs
resource "aws_cloudwatch_log_group" "tunnel1" {
  count             = local.tunnel1.log_enabled && local.tunnel1.log_group_arn == null ? 1 : 0 # none when an existing log group is passed
  name              = "${local.prefix}-${var.name}-tunnel1"
  retention_in_days = var.vpn_connection_config.tunnel_config.tunnel1.log_retention_in_days
  kms_key_id        = var.vpn_connection_config.tunnel_config.tunnel1.log_group_kms_arn
}

resource "aws_cloudwatch_log_group" "tunnel2" {
  count             = local.tunnel2.log_enabled && local.tunnel2.log_group_arn == null ? 1 : 0 # none when an existing log group is passed
  name              = "${local.prefix}-${var.name}-tunnel2"
  retention_in_days = var.vpn_connection_config.tunnel_config.tunnel2.log_retention_in_days
  kms_key_id        = var.vpn_connection_config.tunnel_config.tunnel2.log_group_kms_arn
}

resource "aws_vpn_gateway_route_propagation" "this" {
  for_each = toset(local.vpn_gateway_route_tables)

  vpn_gateway_id = local.vpn_gateway_id
  route_table_id = each.value
}
