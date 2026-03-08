##############################################################################
# Environment: network-account
# Variables – these values are provided via terraform.tfvars or CI/CD pipeline
##############################################################################

variable "aws_region" {
  description = "AWS region for deployment."
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "project" {
  description = "Project name prefix."
  type        = string
  default     = "central-dns"
}

variable "hub_vpc_id" {
  description = "VPC ID of the Network Account Hub VPC."
  type        = string
}

variable "resolver_subnet_ids" {
  description = "Subnet IDs for resolver endpoint ENIs (at least 2, in different AZs)."
  type        = list(string)
}

variable "spoke_vpc_ids" {
  description = "Map of spoke VPC name => VPC ID to associate with the PHZ and resolver rules."
  type        = map(string)
  default     = {}
}

variable "ec2_vpc_endpoint_dns_name" {
  description = "DNS name of the VPC Interface Endpoint for EC2 in the hub VPC."
  type        = string
}

variable "on_prem_dns_domains" {
  description = "List of on-premises domain suffixes to forward to on-prem DNS."
  type        = list(string)
  default     = []
}

variable "on_prem_dns_ips" {
  description = "IP addresses of on-premises DNS resolvers."
  type        = list(string)
  default     = []
}

variable "share_resolver_rules_with_org" {
  description = "AWS Organization ARN to share resolver rules with (null to skip)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags to apply to all resources."
  type        = map(string)
  default     = {}
}
