variable "public-subnet-name1" {
  description = "Name tag of public subnet 1, used to look it up by tag."
  type        = string
}

variable "public-subnet-name2" {
  description = "Name tag of public subnet 2, used to look it up by tag."
  type        = string
}

variable "web-alb-sg-name" {
  description = "Name tag of the load balancer security group, used to look it up by tag."
  type        = string
}

variable "alb-name" {
  description = "Name of the Application Load Balancer."
  type        = string
}

variable "tg-name" {
  description = "Name of the target group."
  type        = string
}

variable "vpc-name" {
  description = "Name tag of the VPC, used to look the VPC up by tag."
  type        = string
}
