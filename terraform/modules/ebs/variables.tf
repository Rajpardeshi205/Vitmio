variable "project_name" {
  type = string
}

variable "availability_zone" {
  type = string
}

variable "instance_id" {
  type = string
}

variable "volume_size" {
  type    = number
  default = 10
}

variable "volume_type" {
  type    = string
  default = "gp3"
}

variable "device_name" {
  type    = string
  default = "/dev/sdf"
}