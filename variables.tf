# Variable names keep the reference project's UPPER-CASE style so the
# copied modules work unchanged. Every variable has a type and a
# description. Defaults match the reference project's example values.
# The database password (RDS-PWD) has no default on purpose: it must be
# supplied in terraform.tfvars, never committed.

# General
variable "AWS-REGION" {
  description = "AWS region where all resources are created."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.AWS-REGION))
    error_message = "AWS-REGION must look like an AWS region name, for example us-east-1 or ap-south-1; a typo here fails only when the provider first calls AWS."
  }
}

variable "ENABLE-CDN-WAF" {
  description = "Create the Route 53 + CloudFront + WAF + ACM resources. Requires a real registered domain with a Route 53 hosted zone in this account. Off by default so the core two-tier stack works without a domain."
  type        = bool
  default     = false
}

variable "ALARM-EMAIL" {
  description = "Email address for CloudWatch alarm notifications. Leave empty to skip the email subscription."
  type        = string
  default     = ""

  validation {
    condition     = var.ALARM-EMAIL == "" || (length(var.ALARM-EMAIL) <= 254 && can(regex("^[A-Za-z0-9_%+-]+(\\.[A-Za-z0-9_%+-]+)*@[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?(\\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)*\\.[A-Za-z]{2,}$", var.ALARM-EMAIL)))
    error_message = "ALARM-EMAIL must be empty or a valid email address of at most 254 characters, with no leading, trailing or doubled dots and no hyphen-edge domain labels; a malformed address would only fail when SNS tries to create the subscription."
  }
}

# VPC
variable "VPC-NAME" {
  description = "Name tag for the VPC."
  type        = string
  default     = "Two-Tier-VPC"
}

variable "VPC-CIDR" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.VPC-CIDR, 0)) && cidrhost(var.VPC-CIDR, 0) == split("/", var.VPC-CIDR)[0] && tonumber(split("/", var.VPC-CIDR)[1]) >= 16 && tonumber(split("/", var.VPC-CIDR)[1]) <= 28
    error_message = "VPC-CIDR must be a valid IPv4 network CIDR with a /16 to /28 prefix and no host bits set, for example 10.0.0.0/16 (AWS VPC rule); a malformed CIDR otherwise fails only when AWS creates the VPC."
  }
}

variable "IGW-NAME" {
  description = "Name tag for the Internet Gateway."
  type        = string
  default     = "Two-Tier-Internet-Gateway"
}

variable "PUBLIC-CIDR1" {
  description = "CIDR block for public subnet 1 (us-east-1a)."
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(cidrhost(var.PUBLIC-CIDR1, 0)) && cidrhost(var.PUBLIC-CIDR1, 0) == split("/", var.PUBLIC-CIDR1)[0] && tonumber(split("/", var.PUBLIC-CIDR1)[1]) >= 16 && tonumber(split("/", var.PUBLIC-CIDR1)[1]) <= 28
    error_message = "PUBLIC-CIDR1 must be a valid IPv4 network CIDR with a /16 to /28 prefix and no host bits set, for example 10.0.1.0/24 (AWS subnet rule); a malformed CIDR otherwise fails only when AWS creates the subnet."
  }
}

variable "PUBLIC-SUBNET1" {
  description = "Name tag for public subnet 1."
  type        = string
  default     = "Two-Tier-Public-Subnet1"
}

variable "PUBLIC-CIDR2" {
  description = "CIDR block for public subnet 2 (us-east-1b)."
  type        = string
  default     = "10.0.2.0/24"

  validation {
    condition     = can(cidrhost(var.PUBLIC-CIDR2, 0)) && cidrhost(var.PUBLIC-CIDR2, 0) == split("/", var.PUBLIC-CIDR2)[0] && tonumber(split("/", var.PUBLIC-CIDR2)[1]) >= 16 && tonumber(split("/", var.PUBLIC-CIDR2)[1]) <= 28
    error_message = "PUBLIC-CIDR2 must be a valid IPv4 network CIDR with a /16 to /28 prefix and no host bits set, for example 10.0.1.0/24 (AWS subnet rule); a malformed CIDR otherwise fails only when AWS creates the subnet."
  }
}

variable "PUBLIC-SUBNET2" {
  description = "Name tag for public subnet 2."
  type        = string
  default     = "Two-Tier-Public-Subnet2"
}

variable "PRIVATE-CIDR1" {
  description = "CIDR block for private subnet 1 (us-east-1a)."
  type        = string
  default     = "10.0.3.0/24"

  validation {
    condition     = can(cidrhost(var.PRIVATE-CIDR1, 0)) && cidrhost(var.PRIVATE-CIDR1, 0) == split("/", var.PRIVATE-CIDR1)[0] && tonumber(split("/", var.PRIVATE-CIDR1)[1]) >= 16 && tonumber(split("/", var.PRIVATE-CIDR1)[1]) <= 28
    error_message = "PRIVATE-CIDR1 must be a valid IPv4 network CIDR with a /16 to /28 prefix and no host bits set, for example 10.0.1.0/24 (AWS subnet rule); a malformed CIDR otherwise fails only when AWS creates the subnet."
  }
}

variable "PRIVATE-SUBNET1" {
  description = "Name tag for private subnet 1."
  type        = string
  default     = "Two-Tier-Private-Subnet1"
}

variable "PRIVATE-CIDR2" {
  description = "CIDR block for private subnet 2 (us-east-1b)."
  type        = string
  default     = "10.0.4.0/24"

  validation {
    condition     = can(cidrhost(var.PRIVATE-CIDR2, 0)) && cidrhost(var.PRIVATE-CIDR2, 0) == split("/", var.PRIVATE-CIDR2)[0] && tonumber(split("/", var.PRIVATE-CIDR2)[1]) >= 16 && tonumber(split("/", var.PRIVATE-CIDR2)[1]) <= 28
    error_message = "PRIVATE-CIDR2 must be a valid IPv4 network CIDR with a /16 to /28 prefix and no host bits set, for example 10.0.1.0/24 (AWS subnet rule); a malformed CIDR otherwise fails only when AWS creates the subnet."
  }
}

variable "PRIVATE-SUBNET2" {
  description = "Name tag for private subnet 2."
  type        = string
  default     = "Two-Tier-Private-Subnet2"
}

variable "EIP-NAME1" {
  description = "Name tag for the Elastic IP of NAT Gateway 1."
  type        = string
  default     = "Two-Tier-Elastic-IP1"
}

variable "EIP-NAME2" {
  description = "Name tag for the Elastic IP of NAT Gateway 2."
  type        = string
  default     = "Two-Tier-Elastic-IP2"
}

variable "NGW-NAME1" {
  description = "Name tag for NAT Gateway 1."
  type        = string
  default     = "Two-Tier-NAT1"
}

variable "NGW-NAME2" {
  description = "Name tag for NAT Gateway 2."
  type        = string
  default     = "Two-Tier-NAT2"
}

variable "PUBLIC-RT-NAME1" {
  description = "Name tag for public route table 1."
  type        = string
  default     = "Two-Tier-Public-Route-Table1"
}

variable "PUBLIC-RT-NAME2" {
  description = "Name tag for public route table 2."
  type        = string
  default     = "Two-Tier-Public-Route-Table2"
}

variable "PRIVATE-RT-NAME1" {
  description = "Name tag for private route table 1."
  type        = string
  default     = "Two-Tier-Private-Route-Table1"
}

variable "PRIVATE-RT-NAME2" {
  description = "Name tag for private route table 2."
  type        = string
  default     = "Two-Tier-Private-Route-Table2"
}

# Security groups
variable "ALB-SG-NAME" {
  description = "Name tag for the load balancer security group."
  type        = string
  default     = "Two-Tier-alb-sg"
}

variable "WEB-SG-NAME" {
  description = "Name tag for the web tier security group."
  type        = string
  default     = "Two-Tier-web-sg"
}

variable "DB-SG-NAME" {
  description = "Name tag for the database security group."
  type        = string
  default     = "Two-Tier-db-sg"
}

# RDS
variable "SG-NAME" {
  description = "Name for the DB subnet group."
  type        = string
  default     = "two-tier-rds-sg"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9._ -]{0,254}$", var.SG-NAME)) && lower(var.SG-NAME) != "default"
    error_message = "SG-NAME must start with a letter, be 1-255 letters, numbers, periods, underscores, spaces or hyphens, and must not be \"default\" (AWS DB subnet group naming rule); anything else fails only when RDS creates the subnet group."
  }
}

variable "RDS-USERNAME" {
  description = "Master username for the Aurora cluster."
  type        = string
  default     = "admin"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9]{0,15}$", var.RDS-USERNAME))
    error_message = "RDS-USERNAME must start with a letter and be 1-16 alphanumeric characters (Aurora MySQL requirement)."
  }
}

variable "RDS-PWD" {
  description = "Master password for the Aurora cluster. Supply it in terraform.tfvars or with TF_VAR_RDS-PWD. Never commit a real value."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[ -~]{8,41}$", var.RDS-PWD)) && !strcontains(var.RDS-PWD, "/") && !strcontains(var.RDS-PWD, "\"") && !strcontains(var.RDS-PWD, "@")
    error_message = "RDS-PWD must be 8-41 printable ASCII characters and must not contain /, \" or @ (Aurora MySQL master password rule). A bad password fails the apply after ~15 minutes of cluster creation, so it is checked here instead."
  }
}

variable "DB-NAME" {
  description = "Name of the initial database created on the Aurora cluster."
  type        = string
  default     = "mydb"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,63}$", var.DB-NAME))
    error_message = "DB-NAME must start with a letter and be 1-64 letters, numbers or underscores (Aurora MySQL initial database name); hyphens and spaces fail only when the cluster is created."
  }
}

variable "RDS-NAME" {
  description = "Name tag for the Aurora cluster."
  type        = string
  default     = "Two-Tier-RDS"
}

# Load balancer
variable "TG-NAME" {
  description = "Name of the ALB target group."
  type        = string
  default     = "Web-TG"

  validation {
    condition     = can(regex("^[a-zA-Z0-9]([a-zA-Z0-9-]{0,30}[a-zA-Z0-9])?$", var.TG-NAME))
    error_message = "TG-NAME must be 1-32 alphanumeric characters or hyphens and must not begin or end with a hyphen (AWS target group naming rule)."
  }
}

variable "ALB-NAME" {
  description = "Name of the Application Load Balancer."
  type        = string
  default     = "Web-elb"

  validation {
    condition     = can(regex("^[a-zA-Z0-9]([a-zA-Z0-9-]{0,30}[a-zA-Z0-9])?$", var.ALB-NAME)) && !startswith(lower(var.ALB-NAME), "internal-")
    error_message = "ALB-NAME must be 1-32 alphanumeric characters or hyphens, must not begin or end with a hyphen, and must not begin with \"internal-\" (AWS load balancer naming rule)."
  }
}

# IAM
variable "IAM-ROLE" {
  description = "Name of the IAM role for the EC2 instances (SSM access)."
  type        = string
  default     = "iam-role-for-ec2-SSM"

  validation {
    condition     = can(regex("^[\\w+=,.@-]{1,64}$", var.IAM-ROLE))
    error_message = "IAM-ROLE must be 1-64 characters using only letters, numbers and _+=,.@- (IAM role naming rule)."
  }
}

variable "IAM-POLICY" {
  description = "Name of the IAM policy attached to the EC2 role."
  type        = string
  default     = "iam-policy-for-ec2-SSM"

  validation {
    condition     = can(regex("^[\\w+=,.@-]{1,128}$", var.IAM-POLICY))
    error_message = "IAM-POLICY must be 1-128 characters using only letters, numbers and _+=,.@- (IAM policy naming rule)."
  }
}

variable "INSTANCE-PROFILE-NAME" {
  description = "Name of the IAM instance profile attached to the EC2 instances."
  type        = string
  default     = "iam-instance-profile-for-ec2-SSM"

  validation {
    condition     = can(regex("^[\\w+=,.@-]{1,128}$", var.INSTANCE-PROFILE-NAME))
    error_message = "INSTANCE-PROFILE-NAME must be 1-128 characters using only letters, numbers and _+=,.@- (IAM instance profile naming rule)."
  }
}

# Auto Scaling
variable "LAUNCH-TEMPLATE-NAME" {
  description = "Name of the launch template for the web tier."
  type        = string
  default     = "Web-template"

  validation {
    condition     = can(regex("^[a-zA-Z0-9()./_-]{3,128}$", var.LAUNCH-TEMPLATE-NAME))
    error_message = "LAUNCH-TEMPLATE-NAME must be 3-128 characters using only letters, numbers and ()./_- (EC2 launch template naming rule); spaces or other characters fail only when AWS creates the template."
  }
}

variable "ASG-NAME" {
  description = "Name of the Auto Scaling Group."
  type        = string
  default     = "Two-Tier-ASG"

  validation {
    condition     = length(var.ASG-NAME) >= 1 && length(var.ASG-NAME) <= 255 && !strcontains(var.ASG-NAME, ":") && can(regex("^[!-~]+( [!-~]+)*$", var.ASG-NAME))
    error_message = "ASG-NAME must be 1-255 printable ASCII characters (spaces only between words) and must not contain a colon (AWS Auto Scaling group naming rule); anything else fails only when AWS creates the group."
  }
}

# CloudFront / Route 53 / WAF (only used when ENABLE-CDN-WAF is true)
variable "DOMAIN-NAME" {
  description = "Registered domain name for CloudFront, ACM and Route 53. Only used when ENABLE-CDN-WAF is true. Must have a Route 53 hosted zone in this account."
  type        = string
  default     = ""

  validation {
    condition     = var.DOMAIN-NAME == "" || can(regex("^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(\\.[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$", var.DOMAIN-NAME))
    error_message = "DOMAIN-NAME must be empty or a plain domain name like example.com (no scheme, no trailing dot, labels 1-63 characters and not starting or ending with a hyphen); ACM and Route 53 reject anything else late in the apply."
  }
}

variable "CDN-NAME" {
  description = "Name tag for the CloudFront distribution."
  type        = string
  default     = "Two-Tier-CDN"
}

variable "WEB-ACL-NAME" {
  description = "Name of the WAF web ACL attached to CloudFront."
  type        = string
  default     = "Two-Tier-WAF"

  validation {
    condition     = can(regex("^[a-zA-Z0-9_-]{1,128}$", var.WEB-ACL-NAME))
    error_message = "WEB-ACL-NAME must be 1-128 characters using only letters, numbers, hyphens and underscores (AWS WAF web ACL naming rule); anything else fails only when WAF creates the ACL."
  }
}
