resource "aws_security_group" "alb-sg" {
  vpc_id      = data.aws_vpc.vpc.id
  description = "Allow HTTP and HTTPS for World"

  ingress {
    description = "HTTP from the internet to the public load balancer"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from the internet to the public load balancer"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # The load balancer only ever talks to the web tier inside the VPC, so
  # its egress is limited to the VPC range on the web ports. The
  # reference allowed all egress to the world.
  egress {
    description = "HTTP to web-tier targets inside the VPC"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.vpc.cidr_block]
  }

  egress {
    description = "HTTPS to web-tier targets inside the VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.vpc.cidr_block]
  }

  tags = {
    Name = var.alb-sg-name
  }

  depends_on = [data.aws_vpc.vpc]
}


resource "aws_security_group" "web-tier-sg" {
  vpc_id      = data.aws_vpc.vpc.id
  description = "Allow HTTP and HTTPS for ALB Only"
  # FIX: the reference also allowed 80/443 from 0.0.0.0/0 here, which
  # exposed the app tier directly to the internet and defeated the
  # two-tier design. The web tier is reachable ONLY through the ALB.
  ingress {
    description     = "HTTP from the load balancer only"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb-sg.id]
  }

  ingress {
    description     = "HTTPS from the load balancer only"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.alb-sg.id]
  }

  # Web-tier egress is limited to what the instances actually use:
  # package repositories and AWS endpoints (80/443), Aurora inside the
  # VPC (3306), the VPC DNS resolver (53) and the Amazon Time Sync
  # Service (123). The reference allowed all egress to the world.
  egress {
    description = "HTTP for package repositories"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTPS for package repositories and AWS endpoints (SSM, CloudWatch)"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "MySQL/Aurora to the database tier inside the VPC"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.vpc.cidr_block]
  }

  egress {
    description = "DNS (UDP) to the VPC resolver"
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = [data.aws_vpc.vpc.cidr_block]
  }

  egress {
    description = "DNS (TCP) to the VPC resolver"
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.vpc.cidr_block]
  }

  egress {
    description = "NTP to the Amazon Time Sync Service"
    from_port   = 123
    to_port     = 123
    protocol    = "udp"
    cidr_blocks = ["169.254.169.123/32"]
  }

  tags = {
    Name = var.web-sg-name
  }

  depends_on = [aws_security_group.alb-sg]
}


# Creating Security Group for RDS Instances Tier With  only access to App-Tier ALB
resource "aws_security_group" "database-sg" {
  vpc_id      = data.aws_vpc.vpc.id
  description = "Protocol Type MySQL/Aurora"

  ingress {
    description     = "MySQL/Aurora from the web tier only"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web-tier-sg.id]
  }

  # No egress rules on purpose: security groups are stateful, so replies
  # to web-tier connections are allowed without an egress rule, and the
  # database tier never initiates outbound connections. The reference
  # allowed all egress to the world.

  tags = {
    Name = var.db-sg-name
  }

  depends_on = [aws_security_group.web-tier-sg]
}
