variable "vpc-name" {
  description = "Name tag for the VPC."
  type        = string
}

variable "vpc-cidr" {
  description = "CIDR block for the VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc-cidr, 0))
    error_message = "vpc-cidr must be a valid CIDR block, for example 10.0.0.0/16."
  }
}

variable "igw-name" {
  description = "Name tag for the Internet Gateway."
  type        = string
}

variable "public-cidr1" {
  description = "CIDR block for public subnet 1."
  type        = string

  validation {
    condition     = can(cidrhost(var.public-cidr1, 0))
    error_message = "public-cidr1 must be a valid CIDR block, for example 10.0.0.0/16."
  }
}

variable "public-subnet1" {
  description = "Name tag for public subnet 1."
  type        = string
}

variable "public-cidr2" {
  description = "CIDR block for public subnet 2."
  type        = string

  validation {
    condition     = can(cidrhost(var.public-cidr2, 0))
    error_message = "public-cidr2 must be a valid CIDR block, for example 10.0.0.0/16."
  }
}

variable "public-subnet2" {
  description = "Name tag for public subnet 2."
  type        = string
}

variable "private-cidr1" {
  description = "CIDR block for private subnet 1."
  type        = string

  validation {
    condition     = can(cidrhost(var.private-cidr1, 0))
    error_message = "private-cidr1 must be a valid CIDR block, for example 10.0.0.0/16."
  }
}

variable "private-subnet1" {
  description = "Name tag for private subnet 1."
  type        = string
}

variable "private-cidr2" {
  description = "CIDR block for private subnet 2."
  type        = string

  validation {
    condition     = can(cidrhost(var.private-cidr2, 0))
    error_message = "private-cidr2 must be a valid CIDR block, for example 10.0.0.0/16."
  }
}

variable "private-subnet2" {
  description = "Name tag for private subnet 2."
  type        = string
}

variable "eip-name1" {
  description = "Name tag for the Elastic IP of NAT Gateway 1."
  type        = string
}

variable "eip-name2" {
  description = "Name tag for the Elastic IP of NAT Gateway 2."
  type        = string
}

variable "ngw-name1" {
  description = "Name tag for NAT Gateway 1."
  type        = string
}

variable "ngw-name2" {
  description = "Name tag for NAT Gateway 2."
  type        = string
}

variable "public-rt-name1" {
  description = "Name tag for public route table 1."
  type        = string
}

variable "public-rt-name2" {
  description = "Name tag for public route table 2."
  type        = string
}

variable "private-rt-name1" {
  description = "Name tag for private route table 1."
  type        = string
}

variable "private-rt-name2" {
  description = "Name tag for private route table 2."
  type        = string
}

variable "enable-vpc-flow-logs" {
  description = "Create VPC flow logs (CloudWatch log group, IAM role and flow log). On by default; set false to skip them."
  type        = bool
  default     = true
}

variable "flow-log-retention-days" {
  description = "Days to keep VPC flow logs in CloudWatch before they expire."
  type        = number
  default     = 30

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.flow-log-retention-days)
    error_message = "flow-log-retention-days must be a retention value CloudWatch Logs accepts (1, 3, 5, 7, 14, 30, 60, 90, ...)."
  }
}

variable "flow-log-traffic-type" {
  description = "Which traffic the flow log records: ALL, ACCEPT or REJECT."
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ALL", "ACCEPT", "REJECT"], var.flow-log-traffic-type)
    error_message = "flow-log-traffic-type must be ALL, ACCEPT or REJECT."
  }
}
