# Site-to-Site VPN on a Transit Gateway example

Creates a Site-to-Site VPN that terminates on an existing Transit Gateway (no Virtual Private Gateway, no VPC):

- Customer Gateway for the on-premises device
- VPN connection attached to the Transit Gateway, with IKE / encryption / integrity / DH / lifetime options
  pinned on both tunnels to match the on-prem device (IKEv2, AES128, SHA1, DH group 2)
- CloudWatch log groups for both tunnels
- Optionally, when `transit_gateway_route_table_id` is set: TGW route table association, propagation and a
  static route to the on-premises CIDR, using the module's `transit_gateway_attachment_id` output

## Usage

```sh
terraform init
terraform plan \
  -var transit_gateway_id=tgw-0123456789abcdef0 \
  -var transit_gateway_route_table_id=tgw-rtb-0123456789abcdef0 \
  -var customer_gateway_ip_address=203.0.113.10
```

Configure `tunnel1_address` and `tunnel2_address` as the remote gateways on the on-premises device, using the same
IKE/IPsec proposals as `tunnel_config`.

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.4, < 2.0.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.0, < 7.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.0, < 7.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_tags"></a> [tags](#module\_tags) | sourcefuse/arc-tags/aws | 1.2.3 |
| <a name="module_vpn"></a> [vpn](#module\_vpn) | ../../ | n/a |

## Resources

| Name | Type |
|------|------|
| [aws_ec2_transit_gateway_route.on_prem](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ec2_transit_gateway_route) | resource |
| [aws_ec2_transit_gateway_route_table_association.vpn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ec2_transit_gateway_route_table_association) | resource |
| [aws_ec2_transit_gateway_route_table_propagation.vpn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ec2_transit_gateway_route_table_propagation) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_aws_cidr"></a> [aws\_cidr](#input\_aws\_cidr) | AWS-side network CIDR reachable through the VPN | `string` | `"10.0.0.0/8"` | no |
| <a name="input_customer_gateway_bgp_asn"></a> [customer\_gateway\_bgp\_asn](#input\_customer\_gateway\_bgp\_asn) | BGP ASN of the on-premises VPN device | `number` | `65000` | no |
| <a name="input_customer_gateway_ip_address"></a> [customer\_gateway\_ip\_address](#input\_customer\_gateway\_ip\_address) | Public IP address of the on-premises VPN device | `string` | n/a | yes |
| <a name="input_environment"></a> [environment](#input\_environment) | Name of the environment the resource belongs to. | `string` | `"poc"` | no |
| <a name="input_namespace"></a> [namespace](#input\_namespace) | Namespace to assign the resources | `string` | `"arc"` | no |
| <a name="input_on_prem_cidr"></a> [on\_prem\_cidr](#input\_on\_prem\_cidr) | On-premises network CIDR reachable through the VPN | `string` | `"10.100.0.0/16"` | no |
| <a name="input_project_name"></a> [project\_name](#input\_project\_name) | Name of the project the vpn resource belongs to. | `string` | `"arc-example"` | no |
| <a name="input_region"></a> [region](#input\_region) | AWS region | `string` | `"us-east-1"` | no |
| <a name="input_transit_gateway_id"></a> [transit\_gateway\_id](#input\_transit\_gateway\_id) | ID of the existing Transit Gateway the VPN terminates on | `string` | n/a | yes |
| <a name="input_transit_gateway_route_table_id"></a> [transit\_gateway\_route\_table\_id](#input\_transit\_gateway\_route\_table\_id) | Transit Gateway route table to associate/propagate the VPN attachment with. Leave null to skip TGW routing. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_customer_gateway_id"></a> [customer\_gateway\_id](#output\_customer\_gateway\_id) | Customer Gateway ID |
| <a name="output_site_to_site_vpn_id"></a> [site\_to\_site\_vpn\_id](#output\_site\_to\_site\_vpn\_id) | The site to site vpn ID |
| <a name="output_transit_gateway_attachment_id"></a> [transit\_gateway\_attachment\_id](#output\_transit\_gateway\_attachment\_id) | Transit Gateway attachment ID of the VPN connection |
| <a name="output_tunnel1_address"></a> [tunnel1\_address](#output\_tunnel1\_address) | Public IP of tunnel 1 (configure as remote gateway on the customer device) |
| <a name="output_tunnel2_address"></a> [tunnel2\_address](#output\_tunnel2\_address) | Public IP of tunnel 2 (configure as remote gateway on the customer device) |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
