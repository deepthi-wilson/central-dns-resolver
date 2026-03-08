##############################################################################
# Root Outputs
##############################################################################

output "inbound_endpoint_id" {
  description = "ID of the Route53 Resolver inbound endpoint."
  value       = module.resolver_endpoints.inbound_endpoint_id
}

output "inbound_endpoint_ips" {
  description = "List of IP addresses assigned to the inbound resolver endpoint ENIs."
  value       = module.resolver_endpoints.inbound_endpoint_ips
}

output "outbound_endpoint_id" {
  description = "ID of the Route53 Resolver outbound endpoint."
  value       = module.resolver_endpoints.outbound_endpoint_id
}

output "ec2_phz_id" {
  description = "Route53 Zone ID of the ec2.amazonaws.com Private Hosted Zone."
  value       = module.ec2_private_hosted_zone.phz_id
}

output "ec2_phz_name_servers" {
  description = "Name servers of the Private Hosted Zone (informational only – PHZs use VPC DNS)."
  value       = module.ec2_private_hosted_zone.phz_name_servers
}

output "resolver_rule_ids" {
  description = "Map of domain => resolver rule ID for all outbound forwarding rules."
  value       = module.resolver_rules.resolver_rule_ids
}

output "ram_share_arn" {
  description = "ARN of the RAM Resource Share for outbound resolver rules (if created)."
  value       = module.resolver_rules.ram_share_arn
}
