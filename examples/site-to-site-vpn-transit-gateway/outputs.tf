output "site_to_site_vpn_id" {
  value       = nonsensitive(module.vpn.site_to_site_vpn_id)
  description = "The site to site vpn ID"
}

output "customer_gateway_id" {
  value       = nonsensitive(module.vpn.customer_gateway_id)
  description = "Customer Gateway ID"
}

output "transit_gateway_attachment_id" {
  value       = module.vpn.transit_gateway_attachment_id
  description = "Transit Gateway attachment ID of the VPN connection"
}

output "tunnel1_address" {
  value       = module.vpn.tunnel1_address
  description = "Public IP of tunnel 1 (configure as remote gateway on the customer device)"
}

output "tunnel2_address" {
  value       = module.vpn.tunnel2_address
  description = "Public IP of tunnel 2 (configure as remote gateway on the customer device)"
}
