# Local state is used by default, so this project works out of the box.
# Nothing is stored remotely and no AWS resources are created by this file.
terraform {
  backend "local" {}
}

# Remote state (optional, recommended for team use):
# 1. Create an S3 bucket and a DynamoDB table for state locking first.
# 2. Uncomment the block below and fill in your own bucket and table names.
# 3. Run `terraform init -migrate-state`.
#
# terraform {
#   backend "s3" {
#     bucket         = "YOUR-TERRAFORM-STATE-BUCKET"
#     key            = "aws-two-tier-infrastructure-terraform/terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "YOUR-TERRAFORM-LOCK-TABLE"
#     encrypt        = true
#   }
# }
#
# NOTE: the reference project configured an S3 backend pointing at a
# bucket and lock table that do not exist in this account
# ("my-ews-baket1" / "Lock-Files"). That was replaced with local state
# so `terraform init` works without any pre-existing AWS resources.
