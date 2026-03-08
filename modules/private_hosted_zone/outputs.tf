output "phz_id" {
  description = "Route53 Zone ID of the Private Hosted Zone."
  value       = aws_route53_zone.ec2_phz.zone_id
}

output "phz_name_servers" {
  description = "Name servers associated with the Private Hosted Zone."
  value       = aws_route53_zone.ec2_phz.name_servers
}

output "phz_arn" {
  description = "ARN of the Private Hosted Zone."
  value       = aws_route53_zone.ec2_phz.arn
}

output "ec2_cname_fqdn" {
  description = "The FQDN of the regional EC2 CNAME record created in the PHZ."
  value       = aws_route53_record.ec2_regional_cname.fqdn
}

output "spoke_vpc_association_ids" {
  description = "Map of spoke VPC name => Route53 zone association ID."
  value       = { for k, v in aws_route53_zone_association.spoke_vpcs : k => v.id }
}
