output "ecs_instance_role_arn" {
  value = aws_iam_role.ecs_instance.arn
}

output "ecs_instance_profile_name" {
  value = aws_iam_instance_profile.ecs_instance.name
}

output "ecs_execution_role_arn" {
  value = aws_iam_role.ecs_execution.arn
}

output "ecs_task_role_arn" {
  value = aws_iam_role.ecs_task.arn
}

output "eks_cluster_role_arn" {
  value = aws_iam_role.eks_cluster.arn

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster
  ]
}

output "eks_node_role_arn" {
  value = aws_iam_role.eks_node.arn

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker,
    aws_iam_role_policy_attachment.eks_cni,
    aws_iam_role_policy_attachment.eks_ecr
  ]
}

output "bastion_instance_profile_name" {
  value = aws_iam_instance_profile.bastion.name
}

output "s3_access_policy_arn" {
  value = aws_iam_policy.s3_access.arn
}

output "bastion_role_arn" {
  value = aws_iam_role.bastion.arn
}

output "application_secrets_policy_arn" {
  description = "Application Secrets IAM Policy ARN"
  value       = aws_iam_policy.application_secrets.arn
}
