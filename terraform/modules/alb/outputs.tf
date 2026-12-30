output "alb_id" {
  value = aws_lb.main.id
}

output "alb_arn" {
  value = aws_lb.main.arn
}

output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

output "alb_zone_id" {
  value = aws_lb.main.zone_id
}

output "http_listener_arn" {
  value = aws_lb_listener.http.arn
}

output "blue_target_group_arn" {
  value = aws_lb_target_group.main["blue"].arn
}

output "green_target_group_arn" {
  value = aws_lb_target_group.main["green"].arn
}

output "blue_target_group_name" {
  value = aws_lb_target_group.main["blue"].name
}

output "green_target_group_name" {
  value = aws_lb_target_group.main["green"].name
}

output "alb_arn_suffix" {
  value = aws_lb.main.arn_suffix
}

output "blue_target_group_arn_suffix" {
  value = aws_lb_target_group.main["blue"].arn_suffix
}

output "green_target_group_arn_suffix" {
  value = aws_lb_target_group.main["green"].arn_suffix
}

output "test_listener_arn" {
  description = "Blue-green test listener ARN"
  value       = aws_lb_listener.test.arn
}

output "test_url" {
  description = "Blue-green application test URL"
  value       = "http://${aws_lb.main.dns_name}:8080"
}
