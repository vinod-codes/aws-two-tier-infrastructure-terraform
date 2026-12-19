# 8 Creating DB subnet group for RDS Instances
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = var.sg-name
  subnet_ids = [data.aws_subnet.private-subnet1.id, data.aws_subnet.private-subnet2.id]
}


# Creating Aurora RDS Cluster. The master password arrives through the
# sensitive rds-pwd variable (no default, length-validated in the root
# variables.tf); supply it with TF_VAR_RDS-PWD or a local, uncommitted
# terraform.tfvars — never commit a real value.
resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier = "aurora-cluster"
  engine             = "aurora-mysql"
  # 8.0.mysql_aurora.3.02.2 (used in the reference) is no longer
  # supported by Amazon RDS. 3.10 is the Aurora MySQL LTS release,
  # supported until 30 April 2028 (MySQL 8.0.42 compatible).
  engine_version          = "8.0.mysql_aurora.3.10.6"
  master_username         = var.rds-username
  master_password         = var.rds-pwd
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  # Maintenance (minor upgrades, patches) runs in a fixed weekly
  # window instead of whenever AWS picks, and never overlaps the
  # backup window above.
  preferred_maintenance_window = "sun:09:30-sun:10:30"
  # Demo teardown stays one command: deletion protection defaults
  # off and no final snapshot is taken, so `terraform destroy` never
  # blocks on this cluster. Set deletion-protection = true (and
  # reconsider skip_final_snapshot) before using this module for
  # data you care about.
  deletion_protection = var.deletion-protection
  skip_final_snapshot = true
  # Allow IAM-based database authentication alongside the master
  # password, so application users can be issued short-lived tokens
  # instead of shared static credentials.
  iam_database_authentication_enabled = true
  # Ship the error and slow-query logs to CloudWatch so database
  # problems are visible next to the ALB/ASG alarms. (The audit log is
  # left off: it needs a cluster parameter group with advanced auditing
  # enabled, which this module does not create.)
  enabled_cloudwatch_logs_exports = ["error", "slowquery"]
  copy_tags_to_snapshot           = true
  database_name                   = var.db-name
  port                            = 3306
  db_subnet_group_name            = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids          = [data.aws_security_group.db-sg.id]
  # FIX: encryption at rest was not enabled in the reference.
  storage_encrypted = true
  tags = {
    Name = var.rds-name
  }
}

# Creating RDS Cluster instance
resource "aws_rds_cluster_instance" "primary_instance" {
  cluster_identifier = aws_rds_cluster.aurora_cluster.id
  identifier         = "primary-instance"
  # FIX: the reference used db.r5.large (~$212/month per instance,
  # ~$420/month for writer + replica).
  # db.t3.medium keeps the same Aurora architecture at roughly a third of
  # the cost. See README "Estimated AWS Costs".
  instance_class = "db.t3.medium"
  engine         = aws_rds_cluster.aurora_cluster.engine
  engine_version = aws_rds_cluster.aurora_cluster.engine_version
  # Take minor engine upgrades automatically in the maintenance window
  # instead of drifting behind on security patches.
  auto_minor_version_upgrade = true
}

# Creating RDS Read Replica Instance
resource "aws_rds_cluster_instance" "read_replica_instance" {
  count                      = 1
  cluster_identifier         = aws_rds_cluster.aurora_cluster.id
  identifier                 = "read-replica-instance-${count.index}"
  instance_class             = "db.t3.medium"
  engine                     = aws_rds_cluster.aurora_cluster.engine
  auto_minor_version_upgrade = true

  depends_on = [aws_rds_cluster_instance.primary_instance]
}