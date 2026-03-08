##############################################################################
# Environment outputs – expose module outputs at the environment level
##############################################################################

output "inbound_endpoint_id" {
  description = "Route53 Resolver inbound endpoint ID."
  value       = module.central_dns.inbound_endpoint_id
}

output "inbound_endpoint_ips" {
  description = "IP addresses of the inbound resolver endpoint ENIs (configure on your on-prem DNS forwarder)."
  value       = module.central_dns.inbound_endpoint_ips
}

output "outbound_endpoint_id" {
  description = "Route53 Resolver outbound endpoint ID."
  value       = module.central_dns.outbound_endpoint_id
}

output "ec2_phz_id" {
  description = "Route53 Zone ID for the ec2.amazonaws.com Private Hosted Zone."
  value       = module.central_dns.ec2_phz_id
}

output "resolver_rule_ids" {
  description = "Resolver forwarding rule IDs (keyed by domain)."
  value       = module.central_dns.resolver_rule_ids
}

output "ram_share_arn" {
  description = "RAM Resource Share ARN (if sharing is enabled)."
  value       = module.central_dns.ram_share_arn
}
