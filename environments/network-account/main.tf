##############################################################################
# Environment: network-account
# Full entrypoint configuration.
# docker-compose mounts root locals.tf / variables.tf / outputs.tf / modules/
# directly into /workspace alongside these environment files, but does NOT
# mount the root main.tf (would conflict). So the provider + module calls
# live here instead.
##############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }

  # Remote state backend is configured in backend.tf
}

##############################################################################
# Provider
##############################################################################

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

##############################################################################
# Module: Route53 Resolver Endpoints (Inbound + Outbound)
##############################################################################

module "resolver_endpoints" {
  source = "./modules/resolver_endpoints"

  name_prefix         = local.name_prefix
  hub_vpc_id          = var.hub_vpc_id
  resolver_subnet_ids = var.resolver_subnet_ids
  tags                = local.common_tags
}

##############################################################################
# Module: Private Hosted Zone – ec2.<region>.amazonaws.com
##############################################################################

module "ec2_private_hosted_zone" {
  source = "./modules/private_hosted_zone"

  ec2_regional_domain       = local.ec2_regional_domain
  aws_region                = var.aws_region
  ec2_vpc_endpoint_dns_name = var.ec2_vpc_endpoint_dns_name
  hub_vpc_id                = var.hub_vpc_id
  spoke_vpc_ids             = var.spoke_vpc_ids
  tags                      = local.common_tags
}

##############################################################################
# Module: Resolver Rules (Forwarding + RAM sharing)
##############################################################################

module "resolver_rules" {
  source = "./modules/resolver_rules"

  name_prefix                   = local.name_prefix
  outbound_endpoint_id          = module.resolver_endpoints.outbound_endpoint_id
  on_prem_dns_domains           = var.on_prem_dns_domains
  on_prem_dns_ips               = var.on_prem_dns_ips
  share_resolver_rules_with_org = var.share_resolver_rules_with_org
  tags                          = local.common_tags
}

