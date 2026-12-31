resource "aws_ecr_repository" "main" {
  for_each = var.repositories

  name                 = "${var.project_name}/${each.key}"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = false

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name    = "${var.project_name}-${each.key}-ecr"
    Project = var.project_name
  }
}

resource "aws_ecr_lifecycle_policy" "main" {
  for_each   = var.repositories
  repository = aws_ecr_repository.main[each.key].name
  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Remove Untagged Images After 7 Days"

        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 7
        }

        action = {
          type = "expire"
        }
      }
    ]
  })
}
