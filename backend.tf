# Local state is used by default, so this project works out of the box.
# Nothing is stored remotely and no AWS resources are created by this file.
terraform {
  backend "local" {}
}

# Remote state (optional, recommended for team use):
# 1. Create an S3 bucket for state first.
# 2. Uncomment the block below and fill in your own bucket name.
# 3. Run `terraform init -migrate-state`.
#
# terraform {
#   backend "s3" {
#     bucket       = "YOUR-TERRAFORM-STATE-BUCKET"
#     key          = "aws-two-tier-infrastructure-terraform/terraform.tfstate"
#     region       = "us-east-1"
#     use_lockfile = true
#     encrypt      = true
#   }
# }
#
# NOTE: state locking now uses the S3 native lockfile
# (`use_lockfile = true`). The old DynamoDB lock table
# (`dynamodb_table`) is deprecated since Terraform 1.11 and will be
# removed in a future minor version, so do not create one.
#
# NOTE: the reference project configured an S3 backend pointing at a
# bucket that does not exist in this account
# ("my-ews-baket1"). That was replaced with local state
# so `terraform init` works without any pre-existing AWS resources.
