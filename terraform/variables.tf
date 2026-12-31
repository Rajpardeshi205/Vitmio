variable "admin_cidr" {
  description = "Administrator Public IP In CIDR Format"
  type        = string
}

variable "bucket_name" {
  description = "S3 Bucket Name For Vitmio Product Images"
  type        = string
}
variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_instance_class" {
  type = string
}

variable "bastion_instance_type" {
  type = string
}

variable "public_key_path" {
  type = string
}

variable "ebs_volume_size" {
  type    = number
  default = 10
}

variable "ecs_cluster_name" {
  type    = string
  default = "vitmio-ecs-cluster"
}

variable "ecs_instance_type" {
  type    = string
  default = "c7i-flex.large"
}

variable "ecs_min_size" {
  type    = number
  default = 2
}

variable "ecs_desired_capacity" {
  type    = number
  default = 2
}

variable "ecs_max_size" {
  type    = number
  default = 4
}

variable "eks_cluster_name" {
  type    = string
  default = "vitmio-eks-cluster"
}

variable "eks_instance_types" {
  type    = list(string)
  default = ["c7i-flex.large"]
}

variable "eks_min_size" {
  type    = number
  default = 1
}

variable "eks_desired_size" {
  type    = number
  default = 2
}

variable "eks_max_size" {
  type    = number
  default = 4
}

variable "eks_disk_size" {
  type    = number
  default = 30
}

variable "alert_email" {
  type        = string
  description = "Email address for CloudWatch alerts"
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
