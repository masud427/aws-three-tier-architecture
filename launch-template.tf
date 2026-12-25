resource "aws_launch_template" "app" {
  name_prefix   = "three-tier-app-"
  image_id      = data.aws_ssm_parameter.al2023.value
  instance_type = "t3.micro"

  update_default_version = true

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups = [
      aws_security_group.app.id
    ]
  }

  metadata_options {
    http_tokens = "required"
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 8
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  user_data = base64encode(templatefile(
    "${path.module}/scripts/user-data.sh",
    {
      app_b64          = filebase64("${path.module}/app/app.py")
      requirements_b64 = filebase64("${path.module}/app/requirements.txt")
      db_host          = aws_db_instance.main.address
      db_secret_arn    = aws_db_instance.main.master_user_secret[0].secret_arn
    }
  ))

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "three-tier-asg-app"
    }
  }
}
