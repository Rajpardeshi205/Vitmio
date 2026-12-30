output "repository_urls" {
  value = {
    for key, repo in aws_ecr_repository.main :
    key => repo.repository_url
  }
}

output "repository_arns" {
  value = {
    for key, repo in aws_ecr_repository.main :
    key => repo.arn
  }
}

output "repository_names" {
  value = {
    for key, repo in aws_ecr_repository.main :
    key => repo.name
  }
}
