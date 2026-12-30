variable "project_name" {
  type = string
}

variable "ecs_cluster_name" {
  type = string
}

variable "asg_arn" {
  type = string
}

variable "target_capacity" {
  type    = number
  default = 80
}

variable "minimum_scaling_step_size" {
  type    = number
  default = 1
}

variable "maximum_scaling_step_size" {
  type    = number
  default = 2
}

variable "instance_warmup_period" {
  type    = number
  default = 300
}
