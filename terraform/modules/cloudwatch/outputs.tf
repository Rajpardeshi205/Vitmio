output "sns_topic_arn" {
  value = aws_sns_topic.alerts.arn
}

output "sns_topic_name" {
  value = aws_sns_topic.alerts.name
}

output "dashboard_name" {
  value = aws_cloudwatch_dashboard.main.dashboard_name
}

output "dashboard_arn" {
  value = aws_cloudwatch_dashboard.main.dashboard_arn
}

output "frontend_log_group_name" {
  value = try(aws_cloudwatch_log_group.application["frontend"].name, null)
}

output "backend_log_group_name" {
  value = try(aws_cloudwatch_log_group.application["backend"].name, null)
}

output "dashboard_url" {
  value = try("https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}", null)
}
