output "volume_id" {
  value = aws_ebs_volume.main.id
}

output "volume_arn" {
  value = aws_ebs_volume.main.arn
}

output "volume_size" {
  value = aws_ebs_volume.main.size
}

output "availability_zone" {
  value = aws_ebs_volume.main.availability_zone
}

output "device_name" {
  value = aws_volume_attachment.main.device_name
}
