################################################################################
## shared
################################################################################
variable "region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "namespace" {
  type        = string
  description = "Namespace to assign the resources"
  default     = "arc"
}

variable "environment" {
  description = "Name of the environment the resource belongs to."
  type        = string
  default     = "poc"
}

variable "project_name" {
  description = "Name of the project the vpn resource belongs to."
  type        = string
  default     = "arc-example"
}

################################################################################
## vpn
################################################################################
variable "transit_gateway_id" {
  type        = string
  description = "ID of the existing Transit Gateway the VPN terminates on"
}

variable "transit_gateway_route_table_id" {
  type        = string
  description = "Transit Gateway route table to associate/propagate the VPN attachment with. Leave null to skip TGW routing."
  default     = null
}

variable "customer_gateway_ip_address" {
  type        = string
  description = "Public IP address of the on-premises VPN device"
}

variable "customer_gateway_bgp_asn" {
  type        = number
  description = "BGP ASN of the on-premises VPN device"
  default     = 65000
}

variable "on_prem_cidr" {
  type        = string
  description = "On-premises network CIDR reachable through the VPN"
  default     = "10.100.0.0/16"
}

variable "aws_cidr" {
  type        = string
  description = "AWS-side network CIDR reachable through the VPN"
  default     = "10.0.0.0/8"
}
