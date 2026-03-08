
variable "ec2_regional_domain" {
  description = "Exact regional EC2 domain to create a CNAME record for (e.g. 'ec2.eu-west-1.amazonaws.com')."
  type        = string
}

variable "aws_region" {
  description = "AWS region (used for documentation/naming context)."
  type        = string
}

variable "ec2_vpc_endpoint_dns_name" {
  description = "DNS name of the VPC Interface Endpoint for EC2 (CNAME target)."
  type        = string
}

variable "hub_vpc_id" {
  description = "Hub VPC ID associated with the PHZ at creation time."
  type        = string
}

variable "spoke_vpc_ids" {
  description = "Map of spoke VPC name => VPC ID to associate with the PHZ."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
