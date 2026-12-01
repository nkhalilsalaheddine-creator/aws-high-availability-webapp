output "vpc_id" {
  description = "ID of the main VPC"
  value       = aws_vpc.main.id
}
output "app_subnet_ids" {
  description = "Private application subnet IDs"
  value = [
    aws_subnet.app_a.id,
    aws_subnet.app_b.id
  ]
}
output "public_subnet_ids" {
  description = "Public subnet IDs for the ALB"
  value = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]
}
output "database_subnet_ids" {
  description = "Private database subnet IDs"
  value = [
    aws_subnet.database_a.id,
    aws_subnet.database_b.id
  ]
}