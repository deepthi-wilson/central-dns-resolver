output "inbound_endpoint_id" {
  description = "ID of the inbound resolver endpoint."
  value       = aws_route53_resolver_endpoint.inbound.id
}

output "inbound_endpoint_ips" {
  description = "List of IP addresses assigned to inbound endpoint ENIs."
  value = [
    for ip in aws_route53_resolver_endpoint.inbound.ip_address : ip.ip
  ]
}

output "outbound_endpoint_id" {
  description = "ID of the outbound resolver endpoint."
  value       = aws_route53_resolver_endpoint.outbound.id
}

output "outbound_endpoint_ips" {
  description = "List of IP addresses assigned to outbound endpoint ENIs."
  value = [
    for ip in aws_route53_resolver_endpoint.outbound.ip_address : ip.ip
  ]
}

output "inbound_sg_id" {
  description = "Security Group ID attached to the inbound resolver endpoint."
  value       = aws_security_group.inbound_resolver.id
}

output "outbound_sg_id" {
  description = "Security Group ID attached to the outbound resolver endpoint."
  value       = aws_security_group.outbound_resolver.id
}
