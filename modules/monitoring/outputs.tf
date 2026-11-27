output "log_group_name" {
  description = "Name of the CloudWatch log group for application logs."
  value       = aws_cloudwatch_log_group.app.name
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic used by CloudWatch alarms."
  value       = aws_sns_topic.alerts.arn
}

output "high_cpu_alarm_name" {
  description = "Name of the high-CPU CloudWatch alarm."
  value       = aws_cloudwatch_metric_alarm.high_cpu.alarm_name
}

output "unhealthy_hosts_alarm_name" {
  description = "Name of the unhealthy-hosts CloudWatch alarm."
  value       = aws_cloudwatch_metric_alarm.unhealthy_hosts.alarm_name
}
