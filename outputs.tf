output "client_vpn_arn" {
  value       = var.client_vpn_config.create ? module.client_vpn[0].client_vpn_arn : null
  description = "The client vpn ARN"
}

output "client_vpn_id" {
  value       = var.client_vpn_config.create ? module.client_vpn[0].client_vpn_arn : null
  description = "The client vpn ID"
}

output "server_certificate" {
  value       = var.client_vpn_config.create ? module.client_vpn[0].server_certificate_arn : null
  description = "Server certificate ARN"
}

output "vpn_gateway_id" {
  value       = var.site_to_site_vpn_config.create ? module.aws_site_to_site_vpn[0].vpn_gateway_id : 0
  description = "The VPN Gateway ID"
  sensitive   = true
}

output "site_to_site_vpn_id" {
  value       = var.site_to_site_vpn_config.create ? module.aws_site_to_site_vpn[0].id : null
  description = "The site to site vpn ID"
  sensitive   = true
}

output "customer_gateway_id" {
  value       = var.site_to_site_vpn_config.create ? module.aws_site_to_site_vpn[0].customer_gateway_id : null
  description = "Customer Gateway ID"
  sensitive   = true
}

output "transit_gateway_attachment_id" {
  value       = try(module.aws_site_to_site_vpn[0].transit_gateway_attachment_id, null)
  description = "Transit Gateway attachment ID of the Site-to-Site VPN (null when the VPN terminates on a VGW). Use it for TGW route table association and propagation."
}

output "vpn_connection_arn" {
  value       = try(module.aws_site_to_site_vpn[0].vpn_connection_arn, null)
  description = "ARN of the Site-to-Site VPN connection"
}

output "tunnel1_address" {
  value       = try(module.aws_site_to_site_vpn[0].tunnel1_address, null)
  description = "Public IP address of the first VPN tunnel (AWS side)"
}

output "tunnel2_address" {
  value       = try(module.aws_site_to_site_vpn[0].tunnel2_address, null)
  description = "Public IP address of the second VPN tunnel (AWS side)"
}
