locals {
  prefix                   = "${var.namespace}-${var.environment}"
  vpn_routes               = nonsensitive(var.vpn_connection_config.routes)
  vpn_gateway_route_tables = nonsensitive(var.vpn_gateway_config.route_table_ids)

  # A VPN connection terminates on either a Virtual Private Gateway or a Transit Gateway, never both.
  # Use the VGW created here, otherwise an existing one passed in, otherwise none (Transit Gateway).
  vpn_gateway_id = var.vpn_gateway_config.create ? aws_vpn_gateway.this[0].id : var.vpn_connection_config.vpn_gateway_id

  tunnel1 = var.vpn_connection_config.tunnel_config.tunnel1
  tunnel2 = var.vpn_connection_config.tunnel_config.tunnel2
}
