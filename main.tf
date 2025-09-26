# # 🔹 Get default VPC
# data "aws_vpc" "default" {
#   default = true
# }

# # 🔹 Get subnets only in ap-south-1a and ap-south-1b
# data "aws_subnets" "selected" {
#   filter {
#     name   = "vpc-id"
#     values = [data.aws_vpc.default.id]
#   }

#   filter {
#     name   = "availability-zone"
#     values = ["ap-south-1a", "ap-south-1b"]
#   }
# }

# # 🔹 Security Group
# resource "aws_security_group" "web_sg" {
#   name        = "web-sg"
#   description = "Allow HTTP and SSH"
#   vpc_id      = data.aws_vpc.default.id

#   ingress {
#     description = "HTTP"
#     from_port   = 80
#     to_port     = 80
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   ingress {
#     description = "SSH"
#     from_port   = 22
#     to_port     = 22
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
# }

# # 🔹 Launch Template
# resource "aws_launch_template" "web_lt" {
#   name_prefix   = "web-server-"
#   image_id      = "ami-02d26659fd82cf299"
#   instance_type = "t2.micro"
#   key_name      = "ebsinstancekry"

#   network_interfaces {
#     associate_public_ip_address = true
#     security_groups             = [aws_security_group.web_sg.id]
#   }

#   user_data = base64encode(<<-EOT
#               #!/bin/bash
#               apt-get update -y
#               apt-get install -y apache2
#               systemctl start apache2
#               systemctl enable apache2
#               echo "<h1>Hello from Auto Scaling Group instance</h1>" > /var/www/html/index.html
#               EOT
#   )
# }

# # 🔹 Auto Scaling Group
# resource "aws_autoscaling_group" "web_asg" {
#   desired_capacity    = 2
#   max_size            = 3
#   min_size            = 1
#   vpc_zone_identifier = data.aws_subnets.selected.ids

#   launch_template {
#     id      = aws_launch_template.web_lt.id
#     version = "$Latest"
#   }

#   tag {
#     key                 = "Name"
#     value               = "web-asg-instance"
#     propagate_at_launch = true
#   }
# }

# # 🔹 Output
# output "asg_name" {
#   value = aws_autoscaling_group.web_asg.name
# }


# 🔹 Get default VPC
data "aws_vpc" "default" {
  default = true
}

# 🔹 Get subnets only in ap-south-1a and ap-south-1b
data "aws_subnets" "selected" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "availability-zone"
    values = ["ap-south-1a", "ap-south-1b"]
  }
}

# 🔹 Security Group
resource "aws_security_group" "web_sg" {
  name        = "web-sg"
  description = "Allow HTTP and SSH"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 🔹 Launch Template
resource "aws_launch_template" "web_lt" {
  name_prefix   = "web-server-"
  image_id      = "ami-02d26659fd82cf299"
  instance_type = "t2.micro"
  key_name      = "ebsinstancekry"

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.web_sg.id]
  }

  user_data = base64encode(<<-EOT
              #!/bin/bash
              apt-get update -y
              apt-get install -y apache2
              systemctl start apache2
              systemctl enable apache2
              echo "<h1>Hello from Auto Scaling Group instance</h1>" > /var/www/html/index.html
              EOT
  )
}

# 🔹 Auto Scaling Group
resource "aws_autoscaling_group" "web_asg" {
  desired_capacity    = 1
  max_size            = 3
  min_size            = 1
  vpc_zone_identifier = data.aws_subnets.selected.ids

  launch_template {
    id      = aws_launch_template.web_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "web-asg-instance"
    propagate_at_launch = true
  }
}

# 🔹 Auto Scaling policies
resource "aws_autoscaling_policy" "scale_out" {
  name                   = "cpu-scale-out"
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = 1
  cooldown               = 120
  autoscaling_group_name = aws_autoscaling_group.web_asg.name
}

resource "aws_autoscaling_policy" "scale_in" {
  name                   = "cpu-scale-in"
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = -1
  cooldown               = 120
  autoscaling_group_name = aws_autoscaling_group.web_asg.name
}

# 🔹 CloudWatch CPU alarms linked directly to scaling policies
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "cpu-high-alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 60

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.web_asg.name
  }

  alarm_description = "Scale out if CPU > 60% for 2 minutes"
  alarm_actions     = [aws_autoscaling_policy.scale_out.arn]
}

resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "cpu-low-alarm"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 20

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.web_asg.name
  }

  alarm_description = "Scale in if CPU < 20% for 2 minutes"
  alarm_actions     = [aws_autoscaling_policy.scale_in.arn]
}

# 🔹 Output ASG name
output "asg_name" {
  value = aws_autoscaling_group.web_asg.name
}

# 🔹 Output all public IPs of ASG instances
data "aws_instances" "asg_instances" {
  filter {
    name   = "tag:Name"
    values = ["web-asg-instance"]
  }
}

data "aws_instance" "asg_instance_data" {
  for_each    = toset(data.aws_instances.asg_instances.ids)
  instance_id = each.value
}

# output "asg_instance_public_ips" {
#   description = "Public IP addresses of all ASG instances"
#   value       = [for i in data.aws_instance.asg_instance_data : i.value.public_ip]
# }
