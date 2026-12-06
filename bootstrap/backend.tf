# -----------------------------------------------------------------------------
# Remote State Backend (S3 with native locking)
# -----------------------------------------------------------------------------
# NOTE: Backend blocks do not support variables, so values are written directly.

terraform {
  backend "s3" {

    # ------------------------- State Location -------------------------
    bucket = "praful-terraform-state-2026"
    key    = "bootstrap/terraform.tfstate"
    region = "ap-south-1"

    # ------------------------- Security and Locking -------------------------
    encrypt      = true
    use_lockfile = true
  }
}
