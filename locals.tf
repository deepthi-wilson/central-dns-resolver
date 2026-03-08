##############################################################################
# Computed Local Values
##############################################################################

locals {
  # Common name prefix for all resources
  name_prefix = "${var.project}-${var.environment}"

  # Merge common tags with any caller-supplied extras
  common_tags = merge(
    {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
      Component   = "central-dns"
    },
    var.tags
  )

  # EC2 service domain for the current region
  # e.g. "ec2.eu-west-1.amazonaws.com"
  # This is used directly as the PHZ name — AWS blocks "ec2.amazonaws.com" as reserved.
  ec2_regional_domain = "ec2.${var.aws_region}.amazonaws.com"
}
