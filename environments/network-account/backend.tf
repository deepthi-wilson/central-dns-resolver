##############################################################################
# Remote State Backend – S3 + DynamoDB locking
# Fill in the values below and rename to backend.tf (do NOT commit secrets).
##############################################################################

terraform {
  backend "s3" {
    bucket         = "deetech-terraform-state-bucket"
    key            = "central-dns/network-account/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true

    # If deploying from an external account via role assumption:
    # role_arn = "arn:aws:iam::NETWORK_ACCOUNT_ID:role/TerraformStateRole"
  }
}
