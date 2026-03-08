variable "name_prefix" {
  description = "Prefix for resource names."
  type        = string
}

variable "outbound_endpoint_id" {
  description = "ID of the Route53 Resolver outbound endpoint to attach forwarding rules to."
  type        = string
}

variable "on_prem_dns_domains" {
  description = "List of domain suffixes to forward to on-premises DNS resolvers."
  type        = list(string)
  default     = []
}

variable "on_prem_dns_ips" {
  description = "IP addresses of on-premises DNS servers (targets for forwarding rules)."
  type        = list(string)
  default     = []
}



variable "share_resolver_rules_with_org" {
  description = "ARN of the AWS Organization or OU to share resolver rules with via RAM. Null to skip."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
