variable "project_name" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "cluster_role_arn" {
  type = string
}

variable "node_role_arn" {
  type = string
}

variable "private_app_subnet_ids" {
  type = list(string)
}

variable "eks_node_sg_id" {
  type = string
}

variable "admin_cidr" {
  type = string
}

variable "instance_types" {
  type    = list(string)
  default = ["c7i-flex.large"]
}

variable "min_size" {
  type    = number
  default = 1
}

variable "desired_size" {
  type    = number
  default = 2
}

variable "max_size" {
  type    = number
  default = 4
}

variable "disk_size" {
  type    = number
  default = 30
}

variable "kubernetes_version" {
  type    = string
  default = null
}

variable "s3_access_policy_arn" {
  type = string
}

variable "bastion_role_arn" {
  type = string
}

variable "sns_topic_arn" {
  description = "SNS Topic ARN For Alertmanager Notifications"
  type        = string
}

variable "application_secrets_policy_arn" {
  description = "IAM Policy ARN For Application Secrets Access"
  type        = string
}
