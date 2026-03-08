##############################################################################
# Module: resolver_rules
#
# Creates Route53 Resolver FORWARD rules for on-premises domain(s), shares
# them via AWS RAM, and associates them with spoke VPCs.
#
# Additionally creates the system rule associations for spoke VPCs so they
# use the correct resolver endpoint for outbound forwarding.
##############################################################################

##############################################################################
# Resolver FORWARD Rules – one per on-premises domain
##############################################################################

resource "aws_route53_resolver_rule" "forward" {
  for_each = toset(var.on_prem_dns_domains)

  name                 = "${var.name_prefix}-fwd-${replace(each.value, ".", "-")}"
  rule_type            = "FORWARD"
  domain_name          = each.value
  resolver_endpoint_id = var.outbound_endpoint_id

  dynamic "target_ip" {
    for_each = var.on_prem_dns_ips
    content {
      ip   = target_ip.value
      port = 53
    }
  }

  tags = merge(var.tags, {
    Name   = "${var.name_prefix}-fwd-${replace(each.value, ".", "-")}"
    Domain = each.value
  })
}


##############################################################################
# RAM Resource Share – share the resolver rule(s) with the entire Organization
# (or a specific OU). Spoke accounts can then accept and associate the rule.
##############################################################################

resource "aws_ram_resource_share" "resolver_rules" {
  count = var.share_resolver_rules_with_org != null ? 1 : 0

  name                      = "${var.name_prefix}-resolver-rules-share"
  allow_external_principals = false   # Only allow within the same AWS Organization

  tags = merge(var.tags, { Name = "${var.name_prefix}-resolver-rules-share" })
}

resource "aws_ram_resource_association" "resolver_rules" {
  for_each = var.share_resolver_rules_with_org != null ? aws_route53_resolver_rule.forward : {}

  resource_share_arn = aws_ram_resource_share.resolver_rules[0].arn
  resource_arn       = each.value.arn
}

resource "aws_ram_principal_association" "org" {
  count = var.share_resolver_rules_with_org != null ? 1 : 0

  resource_share_arn = aws_ram_resource_share.resolver_rules[0].arn
  principal          = var.share_resolver_rules_with_org
}
