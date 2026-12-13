variable "app_subnet_ids" {
  description = "Private application subnet IDs"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Application security group ID"
  type        = string
}
variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "ALB security group ID"
  type        = string
}
variable "vpc_id" {
  description = "VPC ID for the ALB target group"
  type        = string
}
variable "app_secret_arn" {
  description = "ARN of the application database credentials secret"
  type        = string
}