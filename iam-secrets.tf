resource "aws_iam_role_policy" "secrets_access" {
  name = "three-tier-secrets-access"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "secretsmanager:GetSecretValue"
        ]

        Resource = aws_db_instance.main.master_user_secret[0].secret_arn
      }
    ]
  })
}
