output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.vpc.id
}

output "public_subnet_ids" {
  description = "IDs of the two public subnets."
  value       = [aws_subnet.public-subnet1.id, aws_subnet.public-subnet2.id]
}

output "private_subnet_ids" {
  description = "IDs of the two private subnets."
  value       = [aws_subnet.private-subnet1.id, aws_subnet.private-subnet2.id]
}

output "flow_log_group_name" {
  description = "Name of the CloudWatch log group receiving VPC flow logs, or null when flow logs are disabled."
  value       = var.enable-vpc-flow-logs ? aws_cloudwatch_log_group.vpc-flow-logs[0].name : null
}
