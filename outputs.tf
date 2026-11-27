output "vpc_id" {
  description = "ID of the VPC created for the two-tier architecture."
  value       = module.vpc.vpc_id
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer. Open this in a browser to reach the application."
  value       = module.alb.alb_dns_name
}

output "target_group_arn" {
  description = "ARN of the ALB target group, for health checks with the AWS CLI."
  value       = module.alb.target_group_arn
}

output "asg_name" {
  description = "Name of the Auto Scaling Group running the web tier."
  value       = module.autoscaling.asg_name
}

output "rds_endpoint" {
  description = "Connection endpoint of the Aurora cluster (host:port)."
  value       = module.rds.rds_endpoint
}

output "rds_cluster_id" {
  description = "ID of the Aurora cluster."
  value       = module.rds.cluster_id
}

output "cloudfront_domain_name" {
  description = "Domain name of the CloudFront distribution, or an empty string when the CDN/WAF module is disabled."
  value       = var.ENABLE-CDN-WAF ? module.route53[0].cloudfront_domain_name : ""
}
