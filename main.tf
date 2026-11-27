# Two-tier AWS infrastructure: VPC, security groups, Aurora RDS,
# Application Load Balancer, IAM role for EC2/SSM, Auto Scaling Group,
# and (optionally) Route 53 + CloudFront + WAF + ACM for a custom domain.
#
# FIXES APPLIED TO THE REFERENCE CODE (see README for the full list):
# - Module sources were "../modules/..." in the reference, which does not
#   exist. Fixed to "./modules/...".
# - The reference had no provider block. One is added here (region comes
#   from var.AWS-REGION).
# - The Route 53 / CloudFront / WAF module needs a real registered domain
#   with a Route 53 hosted zone. It is off by default
#   (ENABLE-CDN-WAF = false) so the core two-tier stack works without one.
# - The monitoring module is an addition: CloudWatch alarms and an SNS
#   topic for the Auto Scaling Group and the load balancer.

provider "aws" {
  region = var.AWS-REGION

  default_tags {
    tags = {
      Project   = "two-tier-app"
      ManagedBy = "Terraform"
    }
  }
}

module "vpc" {
  source = "./modules/aws-vpc"

  vpc-name         = var.VPC-NAME
  vpc-cidr         = var.VPC-CIDR
  igw-name         = var.IGW-NAME
  public-cidr1     = var.PUBLIC-CIDR1
  public-subnet1   = var.PUBLIC-SUBNET1
  public-cidr2     = var.PUBLIC-CIDR2
  public-subnet2   = var.PUBLIC-SUBNET2
  private-cidr1    = var.PRIVATE-CIDR1
  private-subnet1  = var.PRIVATE-SUBNET1
  private-cidr2    = var.PRIVATE-CIDR2
  private-subnet2  = var.PRIVATE-SUBNET2
  eip-name1        = var.EIP-NAME1
  eip-name2        = var.EIP-NAME2
  ngw-name1        = var.NGW-NAME1
  ngw-name2        = var.NGW-NAME2
  public-rt-name1  = var.PUBLIC-RT-NAME1
  public-rt-name2  = var.PUBLIC-RT-NAME2
  private-rt-name1 = var.PRIVATE-RT-NAME1
  private-rt-name2 = var.PRIVATE-RT-NAME2
}

module "security-group" {
  source = "./modules/security-group"

  vpc-name    = var.VPC-NAME
  alb-sg-name = var.ALB-SG-NAME
  web-sg-name = var.WEB-SG-NAME
  db-sg-name  = var.DB-SG-NAME

  depends_on = [module.vpc]
}

module "rds" {
  source = "./modules/aws-rds"

  sg-name              = var.SG-NAME
  private-subnet-name1 = var.PRIVATE-SUBNET1
  private-subnet-name2 = var.PRIVATE-SUBNET2
  db-sg-name           = var.DB-SG-NAME
  rds-username         = var.RDS-USERNAME
  rds-pwd              = var.RDS-PWD
  db-name              = var.DB-NAME
  rds-name             = var.RDS-NAME

  depends_on = [module.security-group]
}

module "alb" {
  source = "./modules/alb-tg"

  public-subnet-name1 = var.PUBLIC-SUBNET1
  public-subnet-name2 = var.PUBLIC-SUBNET2
  web-alb-sg-name     = var.ALB-SG-NAME
  alb-name            = var.ALB-NAME
  tg-name             = var.TG-NAME
  vpc-name            = var.VPC-NAME

  depends_on = [module.rds]
}

module "iam" {
  source = "./modules/aws-iam"

  iam-role              = var.IAM-ROLE
  iam-policy            = var.IAM-POLICY
  instance-profile-name = var.INSTANCE-PROFILE-NAME

  depends_on = [module.alb]
}

module "autoscaling" {
  source = "./modules/aws-autoscaling"

  launch-template-name  = var.LAUNCH-TEMPLATE-NAME
  instance-profile-name = var.INSTANCE-PROFILE-NAME
  web-sg-name           = var.WEB-SG-NAME
  tg-name               = var.TG-NAME
  iam-role              = var.IAM-ROLE
  public-subnet-name1   = var.PUBLIC-SUBNET1
  public-subnet-name2   = var.PUBLIC-SUBNET2
  asg-name              = var.ASG-NAME

  depends_on = [module.iam]
}

module "monitoring" {
  source = "./modules/monitoring"

  project_name     = "two-tier-app"
  asg_name         = module.autoscaling.asg_name
  alb_arn          = module.alb.alb_arn
  target_group_arn = module.alb.target_group_arn
  alarm_email      = var.ALARM-EMAIL

  depends_on = [module.autoscaling]
}

# Optional: Route 53 + CloudFront + WAF + ACM. Requires a real registered
# domain with a Route 53 hosted zone in this account. Disabled by default.
module "route53" {
  source = "./modules/aws-waf-cdn-acm-route53"
  count  = var.ENABLE-CDN-WAF ? 1 : 0

  domain-name  = var.DOMAIN-NAME
  cdn-name     = var.CDN-NAME
  alb-name     = var.ALB-NAME
  web_acl_name = var.WEB-ACL-NAME

  depends_on = [module.autoscaling]
}
