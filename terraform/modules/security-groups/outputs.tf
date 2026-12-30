output "bastion_sg_id" {
  value = aws_security_group.bastion.id
}

output "alb_sg_id" {
  value = aws_security_group.alb.id
}

output "ecs_instance_sg_id" {
  value = aws_security_group.ecs_instance.id
}

output "ecs_frontend_sg_id" {
  value = aws_security_group.ecs_frontend.id
}

output "ecs_backend_sg_id" {
  value = aws_security_group.ecs_backend.id
}

output "eks_node_sg_id" {
  value = aws_security_group.eks_node.id
}

output "rds_sg_id" {
  value = aws_security_group.rds.id
}