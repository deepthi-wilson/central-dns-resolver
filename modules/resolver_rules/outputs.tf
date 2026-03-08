output "resolver_rule_ids" {
  description = "Map of domain => resolver rule ID for all created forwarding rules."
  value       = { for k, v in aws_route53_resolver_rule.forward : k => v.id }
}

output "resolver_rule_arns" {
  description = "Map of domain => resolver rule ARN."
  value       = { for k, v in aws_route53_resolver_rule.forward : k => v.arn }
}

output "ram_share_arn" {
  description = "ARN of the RAM Resource Share (null if not created)."
  value       = length(aws_ram_resource_share.resolver_rules) > 0 ? aws_ram_resource_share.resolver_rules[0].arn : null
}

