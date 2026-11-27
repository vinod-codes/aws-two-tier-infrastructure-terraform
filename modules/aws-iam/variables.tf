variable "iam-role" {
  description = "Name of the IAM role for the EC2 instances."
  type        = string
}

variable "iam-policy" {
  description = "Name of the IAM policy attached to the EC2 role."
  type        = string
}

variable "instance-profile-name" {
  description = "Name of the IAM instance profile attached to the EC2 instances."
  type        = string
}
