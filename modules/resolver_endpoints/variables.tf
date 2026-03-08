variable "name_prefix" {
  description = "Prefix for resource names."
  type        = string
}

variable "hub_vpc_id" {
  description = "VPC ID where endpoint ENIs will be placed."
  type        = string
}

variable "resolver_subnet_ids" {
  description = "List of subnet IDs (>= 2, different AZs) for endpoint ENIs."
  type        = list(string)
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
