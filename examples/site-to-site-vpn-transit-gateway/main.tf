################################################################################
## defaults
################################################################################
terraform {
  required_version = ">= 1.4, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "tags" {
  source  = "sourcefuse/arc-tags/aws"
  version = "1.2.3"

  environment = var.environment
  project     = var.project_name

  extra_tags = {
    Example  = "True"
    RepoPath = "github.com/sourcefuse/terraform-aws-arc-vpn"
  }
}

################################################################################
## Site to Site VPN terminated on a Transit Gateway
################################################################################
module "vpn" {
  source = "../../"
  #version = "x.x.x" # pin the correct version

  name        = "${var.namespace}-${var.environment}-s2s-vpn-tgw-example"
  namespace   = var.namespace
  environment = var.environment
  # vpc_id is not needed: a Transit Gateway VPN is not attached to a VPC.

  site_to_site_vpn_config = {
    create = true

    customer_gateway = {
      bgp_asn     = var.customer_gateway_bgp_asn
      device_name = "on-prem-firewall"
      ip_address  = var.customer_gateway_ip_address
    }

    # `vpn_gateway` is omitted, so no Virtual Private Gateway is created.
    # AWS rejects a VPN connection that has both a VGW and a Transit Gateway.

    vpn_connection = {
      transit_gateway_id       = var.transit_gateway_id
      static_routes_only       = true
      local_ipv4_network_cidr  = var.on_prem_cidr # customer side
      remote_ipv4_network_cidr = var.aws_cidr     # AWS side

      # IKE / DH / lifetime options must match the customer gateway device
      # (e.g. FortiGate: IKEv2, AES128, SHA1, DH group 2). Anything left unset
      # falls back to the AWS default.
      tunnel_config = {
        tunnel1 = {
          ike_versions                 = ["ikev2"]
          phase1_encryption_algorithms = ["AES128"]
          phase1_integrity_algorithms  = ["SHA1"]
          phase1_dh_group_numbers      = [2]
          phase1_lifetime_seconds      = 28800
          phase2_encryption_algorithms = ["AES128"]
          phase2_integrity_algorithms  = ["SHA1"]
          phase2_dh_group_numbers      = [2]
          phase2_lifetime_seconds      = 3600
          dpd_timeout_action           = "restart"
          startup_action               = "start"
          log_enabled                  = true
        }

        tunnel2 = {
          ike_versions                 = ["ikev2"]
          phase1_encryption_algorithms = ["AES128"]
          phase1_integrity_algorithms  = ["SHA1"]
          phase1_dh_group_numbers      = [2]
          phase1_lifetime_seconds      = 28800
          phase2_encryption_algorithms = ["AES128"]
          phase2_integrity_algorithms  = ["SHA1"]
          phase2_dh_group_numbers      = [2]
          phase2_lifetime_seconds      = 3600
          dpd_timeout_action           = "restart"
          startup_action               = "start"
          log_enabled                  = true
        }
      }
      # Note: aws_vpn_connection_route (`routes`) applies to VGW VPNs only.
      # For a Transit Gateway VPN, add static routes on the TGW route table instead.
    }
  }

  tags = module.tags.tags
}

################################################################################
## Transit Gateway routing (optional)
################################################################################
resource "aws_ec2_transit_gateway_route_table_association" "vpn" {
  count = var.transit_gateway_route_table_id != null ? 1 : 0

  transit_gateway_attachment_id  = module.vpn.transit_gateway_attachment_id
  transit_gateway_route_table_id = var.transit_gateway_route_table_id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "vpn" {
  count = var.transit_gateway_route_table_id != null ? 1 : 0

  transit_gateway_attachment_id  = module.vpn.transit_gateway_attachment_id
  transit_gateway_route_table_id = var.transit_gateway_route_table_id
}

resource "aws_ec2_transit_gateway_route" "on_prem" {
  count = var.transit_gateway_route_table_id != null ? 1 : 0

  destination_cidr_block         = var.on_prem_cidr
  transit_gateway_attachment_id  = module.vpn.transit_gateway_attachment_id
  transit_gateway_route_table_id = var.transit_gateway_route_table_id
}
