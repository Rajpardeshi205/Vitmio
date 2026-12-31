output "s3_bucket_name" {
  value = module.s3.bucket_name
}

output "s3_bucket_arn" {
  value = module.s3.bucket_arn
}

output "frontend_ecr_url" {
  value = try(module.ecr.repository_urls["frontend"], null)
}

output "backend_ecr_url" {
  value = try(module.ecr.repository_urls["backend"], null)
}

output "rds_endpoint" {
  value = module.rds.db_endpoint
}

output "rds_address" {
  value = module.rds.db_address
}

output "rds_port" {
  value = module.rds.db_port
}

output "rds_database_name" {
  value = module.rds.db_name
}

output "rds_secret_arn" {
  value = module.rds.db_secret_arn
}

output "bastion_public_ip" {
  value = module.ec2.bastion_public_ip
}

output "bastion_instance_id" {
  value = module.ec2.bastion_instance_id
}

output "bastion_private_ip" {
  value = module.ec2.bastion_private_ip
}

output "ec2_key_name" {
  value = module.ec2.key_name
}

output "ebs_volume_id" {
  value = module.ebs.volume_id
}

output "ebs_volume_size" {
  value = module.ebs.volume_size
}

output "ebs_availability_zone" {
  value = module.ebs.availability_zone
}

output "ecs_asg_name" {
  value = module.asg.asg_name
}

output "ecs_asg_arn" {
  value = module.asg.asg_arn
}

output "ecs_launch_template_id" {
  value = module.asg.launch_template_id
}

output "ecs_optimized_ami_id" {
  value = nonsensitive(module.asg.ecs_ami_id)
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "alb_url" {
  value = try("http://${module.alb.alb_dns_name}", null)
}

output "alb_arn" {
  value = module.alb.alb_arn
}

output "alb_listener_arn" {
  value = module.alb.http_listener_arn
}

output "blue_target_group_arn" {
  value = module.alb.blue_target_group_arn
}

output "green_target_group_arn" {
  value = module.alb.green_target_group_arn
}

output "ecs_cluster_name" {
  value = module.ecs.cluster_name
}

output "ecs_cluster_arn" {
  value = module.ecs.cluster_arn
}

output "ecs_capacity_provider_name" {
  value = module.ecs.capacity_provider_name
}

output "ecs_capacity_provider_arn" {
  value = module.ecs.capacity_provider_arn
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "eks_cluster_arn" {
  value = module.eks.cluster_arn
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "eks_cluster_version" {
  value = module.eks.cluster_version
}

output "eks_node_group_name" {
  value = module.eks.node_group_name
}

output "eks_node_group_asg_names" {
  value = module.eks.node_group_asg_names
}

output "eks_backend_pod_role_arn" {
  value = module.eks.backend_pod_role_arn
}

output "cloudwatch_dashboard_name" {
  value = module.cloudwatch.dashboard_name
}

output "cloudwatch_dashboard_url" {
  value = module.cloudwatch.dashboard_url
}

output "sns_topic_arn" {
  value = module.cloudwatch.sns_topic_arn
}

output "frontend_log_group_name" {
  value = module.cloudwatch.frontend_log_group_name
}

output "backend_log_group_name" {
  value = module.cloudwatch.backend_log_group_name
}

output "ecs_execution_role_arn" {
  value = module.iam.ecs_execution_role_arn
}

output "ecs_task_role_arn" {
  value = module.iam.ecs_task_role_arn
}

# VPC Configuration
output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_app_subnet_ids" {
  value = module.vpc.private_app_subnet_ids
}

# ECS Security Groups
output "ecs_frontend_sg_id" {
  value = module.security_groups.ecs_frontend_sg_id
}

output "ecs_backend_sg_id" {
  value = module.security_groups.ecs_backend_sg_id
}

output "eks_alb_controller_role_arn" {
  value = module.eks.alb_controller_role_arn
}

output "alb_test_listener_arn" {
  description = "ALB test listener ARN"
  value       = module.alb.test_listener_arn
}

output "alb_test_url" {
  description = "ALB blue-green test URL"
  value       = module.alb.test_url
}

output "grafana_role_arn" {
  value = module.eks.grafana_role_arn
}

output "grafana_pod_identity_id" {
  value = module.eks.grafana_pod_identity_id
}

output "alertmanager_role_arn" {
  value = module.eks.alertmanager_role_arn
}
