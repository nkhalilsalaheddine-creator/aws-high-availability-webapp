variable "asg_name" {
  description = "Application Auto Scaling Group name"
  type        = string
}

variable "alb_arn_suffix" {
  description = "Application Load Balancer ARN suffix"
  type        = string
}

variable "target_group_arn_suffix" {
  description = "ALB target group ARN suffix"
  type        = string
}