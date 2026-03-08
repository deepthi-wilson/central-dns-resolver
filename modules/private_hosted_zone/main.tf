##############################################################################
# Module: private_hosted_zone
#
# Creates a Private Hosted Zone (PHZ) for "ec2.<region>.amazonaws.com" and
# adds Route53 records so that all VPCs associated with this PHZ resolve the
# EC2 API regional endpoint to the VPC Interface Endpoint (PrivateLink) DNS.
#
# WHY NOT ec2.amazonaws.com?
#   AWS reserves "ec2.amazonaws.com" and blocks PHZ creation on it.
#   Using the regional subdomain (e.g. ec2.us-east-1.amazonaws.com) is both
#   allowed AND sufficient — all AWS SDKs and CLI call the regional endpoint,
#   so intercepting this specific subdomain is all that is needed.
#
# DNS Resolution Flow (inside an associated VPC):
#
#   nslookup ec2.us-east-1.amazonaws.com
#    → hits Route53 Resolver (VPC's .2 resolver / AmazonProvidedDNS)
#    → matches PHZ "ec2.<region>.amazonaws.com"  ← private, takes priority
#    → returns CNAME → <vpce-id>.ec2.<region>.vpce.amazonaws.com
#    → client resolves CNAME → PrivateLink ENI private IP
#    → traffic stays inside AWS backbone
#
# Records created:
#   ec2.<region>.amazonaws.com  CNAME  <vpce_dns_name>   (zone apex record)
#   *.ec2.<region>.amazonaws.com CNAME <vpce_dns_name>   (wildcard for SDK variants)
##############################################################################

##############################################################################
# Private Hosted Zone
##############################################################################

resource "aws_route53_zone" "ec2_phz" {
  # Use the regional subdomain — AWS blocks "ec2.amazonaws.com" as reserved.
  # e.g. "ec2.us-east-1.amazonaws.com"  — all SDKs call this regional endpoint.
  name    = var.ec2_regional_domain
  comment = "PHZ overriding ${var.ec2_regional_domain} for EC2 PrivateLink resolution"

  # Associate the Hub VPC at zone creation time
  # (additional spoke VPCs are associated separately below)
  vpc {
    vpc_id = var.hub_vpc_id
  }

  # Prevent accidental destruction – this PHZ is critical for PrivateLink
  lifecycle {
    prevent_destroy = false # set to true in production
  }

  tags = merge(var.tags, { Name = "phz-${var.ec2_regional_domain}" })
}

##############################################################################
# PHZ Record – Zone apex CNAME
#
# The zone name IS the regional domain (e.g. ec2.us-east-1.amazonaws.com),
# so we create an apex record pointing to the VPC endpoint DNS name.
#
# e.g. ec2.us-east-1.amazonaws.com → <vpce>.ec2.us-east-1.vpce.amazonaws.com
#
# Why CNAME and not Alias?
#   Route53 Alias records only work for AWS resources in the same account.
#   VPC endpoint DNS names are not a supported Alias target in a PHZ,
#   so we use a CNAME — the client performs a second resolution for it.
##############################################################################

resource "aws_route53_record" "ec2_regional_cname" {
  zone_id = aws_route53_zone.ec2_phz.zone_id
  name    = var.ec2_regional_domain   # zone apex, e.g. "ec2.us-east-1.amazonaws.com"
  type    = "CNAME"
  ttl     = 300

  records = [var.ec2_vpc_endpoint_dns_name]
}

##############################################################################
# PHZ Record – Wildcard CNAME
#
# Catches any subdomains of the regional endpoint that SDKs may call.
# Scoped tightly to *.ec2.<region>.amazonaws.com to avoid over-capturing.
##############################################################################

resource "aws_route53_record" "ec2_wildcard_cname" {
  zone_id = aws_route53_zone.ec2_phz.zone_id
  name    = "*.${var.ec2_regional_domain}"
  type    = "CNAME"
  ttl     = 300

  records = [var.ec2_vpc_endpoint_dns_name]
}

##############################################################################
# Route53 Zone Association – Hub VPC is already attached via the resource above.
# Associate each additional spoke VPC with this PHZ.
#
# NOTE: Cross-account zone associations (spoke VPCs in different AWS accounts)
#       require an authorization step (aws_route53_vpc_association_authorization)
#       which must be performed from the zone owner account (this account) AND
#       the association resource must be applied from the spoke account.
#       For same-account spoke VPCs, association is direct.
##############################################################################

resource "aws_route53_zone_association" "spoke_vpcs" {
  for_each = var.spoke_vpc_ids

  zone_id = aws_route53_zone.ec2_phz.zone_id
  vpc_id  = each.value
  # vpc_region defaults to the provider region; override if cross-region
}
