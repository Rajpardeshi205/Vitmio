variable "project_name" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "public_subnet_id" {
  type = string
}

variable "bastion_sg_id" {
  type = string
}

variable "iam_instance_profile" {
  type = string
}

variable "public_key_path" {
  type = string
}

variable "root_volume_size" {
  type    = number
  default = 20
}
