# VPC flow logs: without them there is no record of what traffic the
# VPC accepted or rejected, which makes debugging security-group rules
# guesswork. Logs go to a CloudWatch log group (no S3 bucket needed)
# with a 30-day retention by default so the demo stack does not
# accumulate log storage forever.

resource "aws_cloudwatch_log_group" "vpc-flow-logs" {
  count = var.enable-vpc-flow-logs ? 1 : 0

  name              = "/aws/vpc/flow-logs/${var.vpc-name}"
  retention_in_days = var.flow-log-retention-days

  tags = {
    Name = "${var.vpc-name}-flow-logs"
  }
}

# Flow logs publish through an IAM role that the VPC flow logs service
# assumes. The policy is scoped to this module's log group only.
resource "aws_iam_role" "vpc-flow-logs" {
  count = var.enable-vpc-flow-logs ? 1 : 0

  name = "${var.vpc-name}-vpc-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "vpc-flow-logs.amazonaws.com" }
    }]
  })

  tags = {
    Name = "${var.vpc-name}-vpc-flow-logs-role"
  }
}

resource "aws_iam_role_policy" "vpc-flow-logs" {
  count = var.enable-vpc-flow-logs ? 1 : 0

  name = "${var.vpc-name}-vpc-flow-logs-policy"
  role = aws_iam_role.vpc-flow-logs[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams",
      ]
      Effect   = "Allow"
      Resource = "${aws_cloudwatch_log_group.vpc-flow-logs[0].arn}:*"
    }]
  })
}

resource "aws_flow_log" "vpc" {
  count = var.enable-vpc-flow-logs ? 1 : 0

  vpc_id               = aws_vpc.vpc.id
  traffic_type         = var.flow-log-traffic-type
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.vpc-flow-logs[0].arn
  iam_role_arn         = aws_iam_role.vpc-flow-logs[0].arn
  # 60-second aggregation (the minimum) keeps the demo's logs close to
  # real time; the 600-second default delays troubleshooting by up to
  # ten minutes.
  max_aggregation_interval = 60

  tags = {
    Name = "${var.vpc-name}-flow-log"
  }
}
