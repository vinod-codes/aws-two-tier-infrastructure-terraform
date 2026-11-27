# NOTE: the reference declared an "ami_name" variable that was never used
# (the AMI is looked up by name filter in gather.tf). It was removed.

variable "launch-template-name" {
  description = "Name of the launch template for the web tier."
  type        = string
}

variable "web-sg-name" {
  description = "Name tag of the web tier security group, used to look it up by tag."
  type        = string
}

variable "tg-name" {
  description = "Name tag of the target group, used to look it up by tag."
  type        = string
}

variable "iam-role" {
  description = "Name of the IAM role for the EC2 instances (kept for compatibility; the instance profile is attached by name)."
  type        = string
}

variable "public-subnet-name1" {
  description = "Name tag of public subnet 1, used to look it up by tag."
  type        = string
}

variable "public-subnet-name2" {
  description = "Name tag of public subnet 2, used to look it up by tag."
  type        = string
}

variable "instance-profile-name" {
  description = "Name of the IAM instance profile attached to the EC2 instances."
  type        = string
}

variable "asg-name" {
  description = "Name of the Auto Scaling Group."
  type        = string
}
