data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_launch_template" "app" {
  name_prefix   = "ha-webapp-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  user_data = base64encode(templatefile("${path.module}/user_data.sh.tftpl", {
    app_secret_arn = var.app_secret_arn
    aws_region     = "eu-west-1"
  }))

  vpc_security_group_ids = [
    var.app_security_group_id
  ]

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "ha-webapp-instance"
    }
  }
  iam_instance_profile {
    name = aws_iam_instance_profile.app.name
  }

}
resource "aws_autoscaling_group" "app" {
  name                = "ha-webapp-asg"
  min_size            = 0
  max_size            = 4
  desired_capacity    = 0
  target_group_arns   = [aws_lb_target_group.app.arn]
  vpc_zone_identifier = var.app_subnet_ids

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"

  }

  tag {
    key                 = "Name"
    value               = "ha-webapp-instance"
    propagate_at_launch = true
  }


}


