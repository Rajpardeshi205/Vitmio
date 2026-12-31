variable "project_name" {
  type = string
}

variable "ecs_cluster_name" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "c7i-flex.large"
}

variable "private_app_subnet_ids" {
  type = list(string)
}

variable "ecs_instance_sg_id" {
  type = string
}

variable "iam_instance_profile" {
  type = string
}

variable "key_name" {
  type = string
}

variable "min_size" {
  type    = number
  default = 2
}

variable "desired_capacity" {
  type    = number
  default = 2
}

variable "max_size" {
  type    = number
  default = 4
}

variable "root_volume_size" {
  type    = number
  default = 30
}
