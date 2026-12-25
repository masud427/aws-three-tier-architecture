# IAM role for EC2
resource "aws_iam_role" "ec2_role" {
  name = "three-tier-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach Systems Manager permissions
resource "aws_iam_role_policy_attachment" "ssm" {
  role = aws_iam_role.ec2_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Connect the IAM role to EC2
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "three-tier-ec2-profile"
  role = aws_iam_role.ec2_role.name
}
