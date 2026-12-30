output "launch_template_id" {
  value = aws_launch_template.main.id
}

output "launch_template_name" {
  value = aws_launch_template.main.name
}

output "asg_id" {
  value = aws_autoscaling_group.main.id
}

output "asg_name" {
  value = aws_autoscaling_group.main.name
}

output "asg_arn" {
  value = aws_autoscaling_group.main.arn
}

output "ecs_ami_id" {
  value = data.aws_ssm_parameter.ecs_ami.value
}
