resource "aws_db_subnet_group" "main" {
  name       = "ha-webapp-db-subnet-group"
  subnet_ids = var.database_subnet_ids

  tags = {
    Name = "ha-webapp-db-subnet-group"
  }
}

resource "aws_db_instance" "main" {
  identifier     = "ha-webapp-postgres"
  engine         = "postgres"
  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp3"

  db_name  = "appdb"
  username = "appadmin"

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.database_security_group_id]
  publicly_accessible    = false

  multi_az                = true
  storage_encrypted       = true
  backup_retention_period = 7

  skip_final_snapshot = true

  tags = {
    Name = "ha-webapp-postgres"
  }
}
resource "aws_secretsmanager_secret" "app" {
  name        = "ha-webapp/database/app"
  description = "Database credentials for the FastAPI application"
}