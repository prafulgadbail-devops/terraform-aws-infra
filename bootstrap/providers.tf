# -----------------------------------------------------------------------------
# AWS Provider Configuration
# -----------------------------------------------------------------------------

provider "aws" {
  region = var.aws_region

  # ---------------------------------------------------------------------------
  # Default Tags - applied automatically to every taggable resource
  # ---------------------------------------------------------------------------
  default_tags {
    tags = {
      Project   = "terraform-aws-infra"
      Owner     = "Praful Gadbail"
      Layer     = "bootstrap"
      ManagedBy = "terraform"
    }
  }
}
