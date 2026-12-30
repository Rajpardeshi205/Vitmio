resource "aws_ebs_volume" "main" {
  availability_zone = var.availability_zone

  size = var.volume_size
  type = var.volume_type

  encrypted = true

  tags = {
    Name    = "${var.project_name}-data-volume"
    Project = var.project_name
  }
}

resource "aws_volume_attachment" "main" {
  device_name = var.device_name

  volume_id   = aws_ebs_volume.main.id
  instance_id = var.instance_id

  force_detach = false
}
