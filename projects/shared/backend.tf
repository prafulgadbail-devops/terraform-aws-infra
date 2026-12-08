# ---------------------------------------------------------------
# Remote State Backend — S3 with native locking
# Bucket created in bootstrap layer: praful-terraform-state-2026
# ---------------------------------------------------------------

terraform {
  backend "s3" {
    bucket       = "praful-terraform-state-2026"
    key          = "shared/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}