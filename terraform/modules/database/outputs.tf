output "database_endpoint" {
  value = aws_db_instance.main.address
}

output "database_port" {
  value = aws_db_instance.main.port
}

output "master_secret_arn" {
  value = aws_db_instance.main.master_user_secret[0].secret_arn
}

output "app_secret_arn" {
  description = "ARN of the application database credentials secret"
  value       = aws_secretsmanager_secret.app.arn
}