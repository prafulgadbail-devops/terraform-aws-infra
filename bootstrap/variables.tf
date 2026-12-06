# -----------------------------------------------------------------------------
# AWS Region
# -----------------------------------------------------------------------------

variable "aws_region" {
  description = "AWS region for bootstrap resources"
  type        = string
}

# -----------------------------------------------------------------------------
# Terraform State Bucket Name
# -----------------------------------------------------------------------------

variable "state_bucket_name" {
  description = "Globally unique name for the Terraform state S3 bucket"
  type        = string
}
