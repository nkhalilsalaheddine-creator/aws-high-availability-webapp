variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

resource "aws_security_group" "alb" {
  name        = "ha-webapp-alb-sg"
  description = "Allow HTTPS traffic to the ALB"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ha-webapp-alb-sg"
  }
}

resource "aws_security_group" "app" {
  name        = "ha-webapp-app-sg"
  description = "Allow traffic only from the ALB"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Application traffic from ALB"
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
    Name = "ha-webapp-app-sg"
  }
}
resource "aws_security_group" "database" {
  name        = "ha-webapp-db-sg"
  description = "Allow PostgreSQL traffic only from the application"
  vpc_id      = var.vpc_id

  ingress {
    description     = "PostgreSQL from application"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  tags = {
    Name = "ha-webapp-db-sg"
  }
}
