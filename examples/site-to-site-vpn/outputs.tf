output "vpn_gateway_id" {
  value       = nonsensitive(module.vpn.vpn_gateway_id)
  description = "The VPN Gateway ID"
}

output "site_to_site_vpn_id" {
  value       = nonsensitive(module.vpn.site_to_site_vpn_id)
  description = "The site to site vpn ID"
}

output "customer_gateway_id" {
  value       = nonsensitive(module.vpn.customer_gateway_id)
  description = "Customer Gateway ID"
}

output "vpn_connection_arn" {
  value       = module.vpn.vpn_connection_arn
  description = "ARN of the Site-to-Site VPN connection"
}

output "tunnel1_address" {
  value       = module.vpn.tunnel1_address
  description = "Public IP of tunnel 1"
}

output "tunnel2_address" {
  value       = module.vpn.tunnel2_address
  description = "Public IP of tunnel 2"
}
