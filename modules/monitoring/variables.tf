variable "project_name" {
  description = "Short name used as a prefix for all resources and tags."
  type        = string
}

variable "asg_name" {
  description = "Name of the Auto Scaling Group the CPU alarm watches."
  type        = string
}

variable "alb_arn" {
  description = "ARN of the Application Load Balancer for the unhealthy-host alarm dimension."
  type        = string
}

variable "target_group_arn" {
  description = "ARN of the ALB target group for the unhealthy-host alarm dimension."
  type        = string
}

variable "alarm_email" {
  description = "Email address for alarm notifications. Empty means no email subscription is created."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to all resources created by this module."
  type        = map(string)
  default     = {}
}
