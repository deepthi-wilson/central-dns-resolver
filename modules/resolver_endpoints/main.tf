##############################################################################
# Module: resolver_endpoints
# Creates inbound AND outbound Route53 Resolver Endpoints with their
# dedicated Security Groups.
#
# AWS Requirements:
#   - Minimum 2 IP addresses (in different AZs) per endpoint
#   - Endpoint ENIs are placed in the subnets you supply
##############################################################################

##############################################################################
# Security Group – Inbound Resolver Endpoint
##############################################################################

resource "aws_security_group" "inbound_resolver" {
  name        = "${var.name_prefix}-r53-inbound-ep"
  description = "Allow DNS (UDP/TCP 53) inbound to Route53 Resolver inbound endpoint"
  vpc_id      = var.hub_vpc_id
  tags        = merge(var.tags, { Name = "${var.name_prefix}-r53-inbound-ep" })
}

resource "aws_vpc_security_group_ingress_rule" "inbound_dns_udp" {
  security_group_id = aws_security_group.inbound_resolver.id
  description       = "DNS over UDP from on-premises / all VPCs"
  from_port         = 53
  to_port           = 53
  ip_protocol       = "udp"
  cidr_ipv4         = "0.0.0.0/0" # Restrict to your on-prem CIDR in production
}

resource "aws_vpc_security_group_ingress_rule" "inbound_dns_tcp" {
  security_group_id = aws_security_group.inbound_resolver.id
  description       = "DNS over TCP from on-premises / all VPCs"
  from_port         = 53
  to_port           = 53
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "inbound_resolver_egress" {
  security_group_id = aws_security_group.inbound_resolver.id
  description       = "Allow all outbound"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

##############################################################################
# Security Group – Outbound Resolver Endpoint
##############################################################################

resource "aws_security_group" "outbound_resolver" {
  name        = "${var.name_prefix}-r53-outbound-ep"
  description = "Allow DNS (UDP/TCP 53) outbound from Route53 Resolver outbound endpoint"
  vpc_id      = var.hub_vpc_id
  tags        = merge(var.tags, { Name = "${var.name_prefix}-r53-outbound-ep" })
}

resource "aws_vpc_security_group_egress_rule" "outbound_dns_udp" {
  security_group_id = aws_security_group.outbound_resolver.id
  description       = "DNS over UDP to on-premises DNS servers"
  from_port         = 53
  to_port           = 53
  ip_protocol       = "udp"
  cidr_ipv4         = "0.0.0.0/0" # Restrict to on-prem DNS server CIDRs in production
}

resource "aws_vpc_security_group_egress_rule" "outbound_dns_tcp" {
  security_group_id = aws_security_group.outbound_resolver.id
  description       = "DNS over TCP to on-premises DNS servers"
  from_port         = 53
  to_port           = 53
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "outbound_resolver_ingress" {
  security_group_id = aws_security_group.outbound_resolver.id
  description       = "Allow inbound responses from on-premises DNS"
  from_port         = 53
  to_port           = 53
  ip_protocol       = "udp"
  cidr_ipv4         = "0.0.0.0/0"
}

##############################################################################
# Route53 Resolver – INBOUND Endpoint
#
# Inbound endpoints receive DNS queries FROM on-premises (forwarded by
# on-prem resolvers) and answer them using Route53 PHZs and public DNS.
##############################################################################

resource "aws_route53_resolver_endpoint" "inbound" {
  name      = "${var.name_prefix}-inbound"
  direction = "INBOUND"

  security_group_ids = [aws_security_group.inbound_resolver.id]

  # Create one IP address per subnet (each in a different AZ)
  dynamic "ip_address" {
    for_each = var.resolver_subnet_ids
    content {
      subnet_id = ip_address.value
      # ip = ""  # Omit to let AWS auto-assign from the subnet CIDR
    }
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-inbound" })
}

##############################################################################
# Route53 Resolver – OUTBOUND Endpoint
#
# Outbound endpoints forward DNS queries FROM VPCs TO on-premises DNS
# (or any custom resolver). Paired with Resolver FORWARD rules.
##############################################################################

resource "aws_route53_resolver_endpoint" "outbound" {
  name      = "${var.name_prefix}-outbound"
  direction = "OUTBOUND"

  security_group_ids = [aws_security_group.outbound_resolver.id]

  dynamic "ip_address" {
    for_each = var.resolver_subnet_ids
    content {
      subnet_id = ip_address.value
    }
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-outbound" })
}
