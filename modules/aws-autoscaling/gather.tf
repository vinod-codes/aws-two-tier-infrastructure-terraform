data "aws_ami" "ami" {
  most_recent = true

  # Ubuntu 24.04 LTS (Noble). The reference used 22.04; 24.04 is the
  # current LTS line and its images use the hvm-ssd-gp3 name prefix.
  # The owners restriction to Canonical (099720109477) is what stops
  # most_recent from ever selecting a look-alike public image.
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"]
}

data "aws_security_group" "web-sg" {
  filter {
    name   = "tag:Name"
    values = [var.web-sg-name]
  }
}

data "aws_subnet" "public-subnet1" {
  filter {
    name   = "tag:Name"
    values = [var.public-subnet-name1]
  }
}

data "aws_subnet" "public-subnet2" {
  filter {
    name   = "tag:Name"
    values = [var.public-subnet-name2]
  }
}

data "aws_lb_target_group" "tg" {
  tags = {
    Name = var.tg-name
  }
}

data "aws_iam_instance_profile" "instance-profile" {
  name = var.instance-profile-name
}