# ---------------------------------------------------------------
# ECR — one repository per service
# ---------------------------------------------------------------

module "ecr" {
  source   = "terraform-aws-modules/ecr/aws"
  version  = "3.2.1"
  for_each = toset(var.ecr_repository_names)

  repository_name                 = each.value
  repository_image_tag_mutability = "IMMUTABLE"
  repository_force_delete         = true

  create_repository_policy = false
  attach_repository_policy = false

  repository_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 10 images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }
        action = {
          type = "expire"
        }
      }
    ]
  })

  tags = var.tags
}
