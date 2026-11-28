terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# AWS provider 6.x is the current major line (latest 6.72.0, Nov 2026).
# This project stays on ~> 5.0 until the 6.x upgrade can be verified
# with a real plan; see the provider version note in README.md.
