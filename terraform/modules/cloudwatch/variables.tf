variable "project_name" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "alert_email" {
  type = string
}

variable "bastion_instance_id" {
  type = string
}

variable "ecs_cluster_name" {
  type = string
}

variable "eks_cluster_name" {
  type = string
}

variable "rds_instance_id" {
  type = string
}

variable "alb_arn_suffix" {
  type = string
}

variable "blue_target_group_arn_suffix" {
  type = string
}

variable "green_target_group_arn_suffix" {
  type = string
}

variable "log_retention_days" {
  type    = number
  default = 7
}

variable "cpu_threshold" {
  type    = number
  default = 80
}

variable "memory_threshold" {
  type    = number
  default = 80
}
