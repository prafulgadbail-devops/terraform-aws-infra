# ---------------------------------------------------------------
# S3 - frontend, media, logs
# Public access is blocked by default in this module
# ---------------------------------------------------------------

module "s3" {
  source   = "terraform-aws-modules/s3-bucket/aws"
  version  = "5.18.0"
  for_each = var.s3_buckets

  bucket        = each.value
  force_destroy = var.s3_force_destroy
}

# ---------------------------------------------------------------
# Bucket policy - only our CloudFront can read
# frontend: all files, media: only covers/
# (logs needs no policy, Loki uses its IAM role)
# ---------------------------------------------------------------

locals {
  cloudfront_read = {
    frontend = "*"
    media    = "covers/*"
  }
}

data "aws_iam_policy_document" "cloudfront_read" {
  for_each = { for bucket, path in local.cloudfront_read : bucket => path if var.enable_cloudfront }

  statement {
    actions   = ["s3:GetObject"]
    resources = ["${module.s3[each.key].s3_bucket_arn}/${each.value}"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [module.cloudfront[0].cloudfront_distribution_arn]
    }
  }
}

resource "aws_s3_bucket_policy" "cloudfront_read" {
  for_each = data.aws_iam_policy_document.cloudfront_read

  bucket = module.s3[each.key].s3_bucket_id
  policy = each.value.json
}

# ---------------------------------------------------------------
# CORS - admin's browser uploads book covers to the media bucket
# ---------------------------------------------------------------

resource "aws_s3_bucket_cors_configuration" "media" {
  bucket = module.s3["media"].s3_bucket_id

  cors_rule {
    allowed_origins = ["https://${var.domain_name}"]
    allowed_methods = ["PUT"]
    allowed_headers = ["*"]
  }
}
