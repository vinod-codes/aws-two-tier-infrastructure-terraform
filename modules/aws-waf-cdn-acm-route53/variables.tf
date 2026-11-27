variable "domain-name" {
  description = "Registered domain name for CloudFront, ACM and Route 53. Must have a Route 53 hosted zone in this account."
  type        = string
}

variable "cdn-name" {
  description = "Name tag for the CloudFront distribution."
  type        = string
}

variable "alb-name" {
  description = "Name of the Application Load Balancer that CloudFront uses as its origin."
  type        = string
}

variable "web_acl_name" {
  description = "Name of the WAF web ACL attached to CloudFront."
  type        = string
}
