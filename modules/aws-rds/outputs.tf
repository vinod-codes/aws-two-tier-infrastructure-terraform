output "rds_endpoint" {
  description = "Connection endpoint of the Aurora cluster (host:port)."
  value       = aws_rds_cluster.aurora_cluster.endpoint
}

output "cluster_id" {
  description = "ID of the Aurora cluster."
  value       = aws_rds_cluster.aurora_cluster.id
}
