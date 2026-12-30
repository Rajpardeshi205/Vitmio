output "bastion_instance_id" {
  value = aws_instance.bastion.id
}

output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "bastion_private_ip" {
  value = aws_instance.bastion.private_ip
}

output "bastion_public_dns" {
  value = aws_instance.bastion.public_dns
}

output "key_name" {
  value = aws_key_pair.main.key_name
}

output "ami_id" {
  value = data.aws_ami.ubuntu.id
}

output "bastion_availability_zone" {
  value = aws_instance.bastion.availability_zone
}
