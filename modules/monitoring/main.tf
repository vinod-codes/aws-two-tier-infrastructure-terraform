# Monitoring: a CloudWatch log group for application logs, an SNS topic
# for alarm notifications, and two alarms - high CPU on the Auto Scaling
# Group and unhealthy targets behind the load balancer.

resource "aws_cloudwatch_log_group" "app" {
  name              = "/aws/ec2/${var.project_name}"
  retention_in_days = 14

  tags = merge(var.tags, { Name = "${var.project_name}-logs" })
}

resource "aws_sns_topic" "alerts" {
  name = "${var.project_name}-alerts"

  tags = merge(var.tags, { Name = "${var.project_name}-alerts" })
}

# The email subscription is created only when an address is given.
# Subscribing by email requires the recipient to confirm the subscription
# from the email AWS sends; alarms send nothing until then.
resource "aws_sns_topic_subscription" "email" {
  count     = var.alarm_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "${var.project_name}-asg-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 70
  alarm_description   = "Average CPU across the Auto Scaling Group is above 70% for 10 minutes."
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    AutoScalingGroupName = var.asg_name
  }

  tags = merge(var.tags, { Name = "${var.project_name}-asg-high-cpu" })
}

locals {
  # CloudWatch dimensions need the ARN suffixes, not the full ARNs.
  # ALB ARN: arn:aws:elasticloadbalancing:<region>:<account>:loadbalancer/app/<name>/<id>
  #   -> suffix is "app/<name>/<id>".
  # Target group ARN: arn:aws:elasticloadbalancing:<region>:<account>:targetgroup/<name>/<id>
  #   -> suffix is "targetgroup/<name>/<id>".
  alb_arn_suffix = join("/", slice(split("/", var.alb_arn), 1, 4))
  tg_arn_suffix  = "targetgroup/${join("/", slice(split("/", var.target_group_arn), 1, 3))}"
}

resource "aws_cloudwatch_metric_alarm" "unhealthy_hosts" {
  alarm_name          = "${var.project_name}-alb-unhealthy-hosts"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Maximum"
  threshold           = 1
  alarm_description   = "At least one target behind the load balancer is failing health checks."
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    LoadBalancer = local.alb_arn_suffix
    TargetGroup  = local.tg_arn_suffix
  }

  tags = merge(var.tags, { Name = "${var.project_name}-alb-unhealthy-hosts" })
}
