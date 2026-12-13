terraform {
  # Floor is 1.11: the documented S3 backend in backend.tf uses the
  # native lockfile (use_lockfile), which older releases do not support.
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# AWS provider 6.x is the current major line (latest 6.75.0, 3 Dec 2026;
# Terraform CLI is at 1.17.3). This project stays on ~> 5.0 until the
# 6.x upgrade can be verified with a real plan; see the provider
# version note in README.md.
#
# HashiCorp bulletin HCSEC-2026-64 (7 Dec 2026) advises pausing
# automatic upgrades of Terraform and providers while its CI
# investigation runs. Do not bump the provider constraint or run
# `terraform init -upgrade` until HashiCorp clears it; the committed
# lock file keeps installs reproducible in the meantime.
