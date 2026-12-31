output "cluster_name" {
  value = aws_eks_cluster.main.name
}

output "cluster_arn" {
  value = aws_eks_cluster.main.arn
}

output "cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}

output "cluster_version" {
  value = aws_eks_cluster.main.version
}

output "cluster_security_group_id" {
  value = try(
    aws_eks_cluster.main.vpc_config[0].cluster_security_group_id,
    null
  )
}

output "node_group_name" {
  value = aws_eks_node_group.main.node_group_name
}

output "node_group_arn" {
  value = aws_eks_node_group.main.arn
}

output "node_group_asg_names" {
  value = try(flatten([
    for resource in aws_eks_node_group.main.resources :
    resource.autoscaling_groups[*].name
  ]), [])
}

output "backend_pod_role_arn" {
  value = aws_iam_role.backend_pod.arn
}

output "pod_identity_association_id" {
  value = aws_eks_pod_identity_association.backend.association_id
}

output "alb_controller_role_arn" {
  value = aws_iam_role.alb_controller.arn
}

output "grafana_role_arn" {
  description = "Grafana Pod Identity IAM Role ARN"
  value       = aws_iam_role.grafana.arn
}

output "grafana_pod_identity_id" {
  description = "Grafana Pod Identity Association ID"
  value       = aws_eks_pod_identity_association.grafana.association_id
}

output "alertmanager_role_arn" {
  description = "Alertmanager IAM Role ARN"
  value       = aws_iam_role.alertmanager.arn
}
