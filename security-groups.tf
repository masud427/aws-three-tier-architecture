
# Load Balancer Security Group
resource "aws_security_group" "alb" {
  name        = "three-tier-alb-sg"
  description = "Allow public HTTP traffic"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "three-tier-alb-sg"
  }
}

# Application Security Group
resource "aws_security_group" "app" {
  name        = "three-tier-app-sg"
  description = "Allow application traffic from ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Flask traffic from ALB"
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "three-tier-app-sg"
  }
}

# Database Security Group
resource "aws_security_group" "db" {
  name        = "three-tier-db-sg"
  description = "Allow PostgreSQL from application"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "PostgreSQL from application"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  tags = {
    Name = "three-tier-db-sg"
  }
}

