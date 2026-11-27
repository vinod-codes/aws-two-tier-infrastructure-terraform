variable "vpc-name" {
  description = "Name tag of the VPC, used to look the VPC up by tag."
  type        = string
}

variable "alb-sg-name" {
  description = "Name tag for the load balancer security group."
  type        = string
}

variable "web-sg-name" {
  description = "Name tag for the web tier security group."
  type        = string
}

variable "db-sg-name" {
  description = "Name tag for the database security group."
  type        = string
}
