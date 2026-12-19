# Creating Launch template for Web tier AutoScaling Group
resource "aws_launch_template" "Web-LC" {
  name     = var.launch-template-name
  image_id = data.aws_ami.ami.image_id
  # t3.micro replaces the older-generation t2.micro at the same size:
  # better baseline CPU performance for a similar hourly price.
  instance_type = "t3.micro"

  vpc_security_group_ids = [data.aws_security_group.web-sg.id]

  # Require IMDSv2 session tokens: IMDSv1 lets any process (or SSRF bug)
  # read instance credentials with a plain GET. The hop limit of 1 keeps
  # metadata responses on the instance itself.
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  # Encrypt the root volume. The reference left root volumes on the
  # account default, which is unencrypted unless the account opted in.
  block_device_mappings {
    device_name = "/dev/sda1"

    ebs {
      encrypted             = true
      volume_type           = "gp3"
      delete_on_termination = true
    }
  }

  # FIX: the reference created the IAM instance profile but never
  # attached it to the launch template, so instances had no SSM role.
  iam_instance_profile {
    name = var.instance-profile-name
  }

  # FIX: the reference used filebase64("../modules/aws-autoscaling/deploy.sh"),
  # which resolves to a path that does not exist. Use the module's own path.
  user_data = filebase64("${path.module}/deploy.sh")
}


resource "aws_autoscaling_group" "Web-ASG" {
  name                = var.asg-name
  vpc_zone_identifier = [data.aws_subnet.public-subnet1.id, data.aws_subnet.public-subnet2.id]
  launch_template {
    id      = aws_launch_template.Web-LC.id
    version = aws_launch_template.Web-LC.latest_version

  }
  min_size                  = 2
  max_size                  = 4
  health_check_type         = "ELB"
  health_check_grace_period = 300
  target_group_arns         = [data.aws_lb_target_group.tg.arn]
  force_delete              = true

  # Publish ASG group metrics to CloudWatch (in-service/pending/
  # terminating counts). Without them the monitoring module's alarms
  # see instance CPU but nothing about fleet size during scaling
  # events, which is exactly when the numbers matter.
  enabled_metrics = [
    "GroupMinSize",
    "GroupMaxSize",
    "GroupDesiredCapacity",
    "GroupInServiceInstances",
    "GroupPendingInstances",
    "GroupTerminatingInstances",
    "GroupTotalInstances",
  ]

  # Roll instances onto a new launch-template version (new AMI, user
  # data or instance type) instead of leaving old instances running
  # until they happen to be replaced.
  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 50
      instance_warmup        = 300
    }
  }
  tag {
    key                 = "Name"
    value               = "Web-ASG"
    propagate_at_launch = true
  }

}


resource "aws_autoscaling_policy" "web-custom-cpu-policy" {
  name                   = "custom-cpu-policy"
  autoscaling_group_name = aws_autoscaling_group.Web-ASG.id
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = 1
  cooldown               = 60
  policy_type            = "SimpleScaling"
}


resource "aws_cloudwatch_metric_alarm" "web-custom-cpu-alarm" {
  alarm_name          = "custom-cpu-alarm"
  alarm_description   = "alarm when cpu usage increases"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = "70"

  dimensions = {
    "AutoScalingGroupName" : aws_autoscaling_group.Web-ASG.name
  }
  actions_enabled = true

  alarm_actions = [aws_autoscaling_policy.web-custom-cpu-policy.arn]
}


resource "aws_autoscaling_policy" "web-custom-cpu-policy-scaledown" {
  name                   = "custom-cpu-policy-scaledown"
  autoscaling_group_name = aws_autoscaling_group.Web-ASG.id
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = -1
  cooldown               = 60
  policy_type            = "SimpleScaling"
}

resource "aws_cloudwatch_metric_alarm" "web-custom-cpu-alarm-scaledown" {
  alarm_name          = "custom-cpu-alarm-scaledown"
  alarm_description   = "alarm when cpu usage decreases"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = "50"

  dimensions = {
    "AutoScalingGroupName" : aws_autoscaling_group.Web-ASG.name
  }
  actions_enabled = true

  alarm_actions = [aws_autoscaling_policy.web-custom-cpu-policy-scaledown.arn]
}