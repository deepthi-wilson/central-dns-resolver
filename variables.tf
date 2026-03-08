##############################################################################
# Global / Shared Variables
##############################################################################

variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Deployment environment label (e.g. prod, staging)."
  type        = string
  default     = "prod"
}

variable "project" {
  description = "Project or team name used as a prefix in resource names and tags."
  type        = string
  default     = "central-dns"
}

variable "tags" {
  description = "Additional tags to apply to every resource."
  type        = map(string)
  default     = {}
}

##############################################################################
# Network Account VPC & Subnets (Hub VPC)
##############################################################################

variable "hub_vpc_id" {
  description = "VPC ID in the Network Account where resolver endpoints will be deployed."
  type        = string
}

variable "resolver_subnet_ids" {
  description = <<-EOT
    List of subnet IDs (at least 2, in different AZs) where Route53 Resolver
    endpoint ENIs will be placed. These subnets must be in hub_vpc_id.
  EOT
  type        = list(string)
  validation {
    condition     = length(var.resolver_subnet_ids) >= 2
    error_message = "At least 2 subnets in different AZs are required for resolver endpoints."
  }
}

##############################################################################
# Spoke VPCs
##############################################################################

variable "spoke_vpc_ids" {
  description = <<-EOT
    Map of spoke VPC name => VPC ID.
    These VPCs will be:
      - Associated with the ec2.amazonaws.com Private Hosted Zone
      - Associated with the outbound resolver forwarding rule via RAM
  EOT
  type        = map(string)
  default     = {}

  # Example:
  # {
  #   "workloads-prod-vpc"    = "vpc-0abc123"
  #   "workloads-staging-vpc" = "vpc-0def456"
  # }
}

##############################################################################
# EC2 PrivateLink (VPC Interface Endpoint for EC2 API)
##############################################################################

variable "ec2_vpc_endpoint_dns_name" {
  description = <<-EOT
    The primary regional DNS name of the VPC Interface Endpoint for the EC2 service
    (com.amazonaws.<region>.ec2) deployed in the Network Account VPC.
    Example: "vpce-0abc123.ec2.eu-west-1.vpce.amazonaws.com"
    This is used as the CNAME target in the PHZ record.
  EOT
  type        = string
}

##############################################################################
# DNS Forwarding (Outbound) – On-premises domains
##############################################################################

variable "on_prem_dns_domains" {
  description = <<-EOT
    List of DNS domain suffixes that should be forwarded to on-premises resolvers.
    Each entry creates a separate Route53 Resolver FORWARD rule.
    Example: ["corp.example.com", "internal.example.com"]
  EOT
  type        = list(string)
  default     = []
}

variable "on_prem_dns_ips" {
  description = <<-EOT
    List of on-premises DNS server IP addresses used as targets for outbound
    forwarding rules. At least 2 are recommended for redundancy.
    Example: ["10.0.0.2", "10.0.0.3"]
  EOT
  type        = list(string)
  default     = []
}

##############################################################################
# RAM – Resource Access Manager sharing
##############################################################################

variable "share_resolver_rules_with_org" {
  description = <<-EOT
    ARN of the AWS Organization root or Organizational Unit to share the
    outbound resolver rule(s) with. Set to null to skip RAM sharing.
    Example: "arn:aws:organizations::123456789012:organization/o-abc123"
  EOT
  type        = string
  default     = null
}
