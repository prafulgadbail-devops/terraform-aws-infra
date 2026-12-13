# ---------------------------------------------------------------
# 1. ALB security group - only CloudFront can reach the ALB
#    (the Ingress uses it by name: pgmart-alb-sg)
# ---------------------------------------------------------------

resource "aws_security_group" "alb" {
  name        = "pgmart-alb-sg"
  description = "HTTPS from CloudFront only"
  vpc_id      = data.aws_vpc.shared.id

  tags = { Name = "pgmart-alb-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  prefix_list_id    = data.aws_ec2_managed_prefix_list.cloudfront.id
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_all" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# ---------------------------------------------------------------
# 2. CloudFront - created on the second apply, after the ALB exists
#
#    path          goes to
#    /             frontend bucket (React app)
#    /api/*        ALB  -> gateway-service
#    /covers/*     media bucket (book images)
# ---------------------------------------------------------------

module "cloudfront" {
  source  = "terraform-aws-modules/cloudfront/aws"
  version = "6.8.0"
  count   = var.enable_cloudfront ? 1 : 0

  comment             = "pgmart"
  aliases             = [var.domain_name]
  default_root_object = "index.html"
  price_class         = "PriceClass_200"
  is_ipv6_enabled     = false

  # Lets CloudFront read the private S3 buckets
  origin_access_control = {
    s3 = {
      name             = "pgmart-s3-oac"
      origin_type      = "s3"
      signing_behavior = "always"
      signing_protocol = "sigv4"
    }
  }

  # React pages like /admin are not real files, so send them to index.html
  cloudfront_functions = {
    spa = {
      name    = "pgmart-spa-rewrite"
      publish = true
      code    = <<-JS
        function handler(event) {
          var request = event.request;
          if (!request.uri.split('/').pop().includes('.')) {
            request.uri = '/index.html';
          }
          return request;
        }
      JS
    }
  }

  # ------------------------- Origins: where the content comes from -------------------------
  origin = {
    frontend = {
      domain_name               = module.s3["frontend"].s3_bucket_bucket_regional_domain_name
      origin_access_control_key = "s3"
    }

    media = {
      domain_name               = module.s3["media"].s3_bucket_bucket_regional_domain_name
      origin_access_control_key = "s3"
    }

    alb = {
      domain_name = data.aws_lb.app[0].dns_name
      custom_origin_config = {
        http_port              = 80
        https_port             = 443
        origin_protocol_policy = "https-only"
      }
    }
  }

  # ------------------------- Default behavior: React app -------------------------
  default_cache_behavior = {
    target_origin_id       = "frontend"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cache_policy_name      = "Managed-CachingOptimized"

    function_association = {
      viewer-request = { function_key = "spa" }
    }
  }

  # ------------------------- Other behaviors: by path -------------------------
  ordered_cache_behavior = [
    {
      path_pattern               = "/api/*"
      target_origin_id           = "alb"
      viewer_protocol_policy     = "redirect-to-https"
      allowed_methods            = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
      cache_policy_name          = "Managed-CachingDisabled"
      origin_request_policy_name = "Managed-AllViewer"
    },
    {
      path_pattern           = "/covers/*"
      target_origin_id       = "media"
      viewer_protocol_policy = "redirect-to-https"
      allowed_methods        = ["GET", "HEAD"]
      cache_policy_name      = "Managed-CachingOptimized"
    }
  ]

  viewer_certificate = {
    acm_certificate_arn      = data.aws_acm_certificate.cloudfront.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}

# ---------------------------------------------------------------
# 3. Route 53 - domain points to CloudFront
# ---------------------------------------------------------------

resource "aws_route53_record" "app" {
  count = var.enable_cloudfront ? 1 : 0

  zone_id         = data.aws_route53_zone.main.zone_id
  name            = var.domain_name
  type            = "A"
  allow_overwrite = true

  alias {
    name                   = module.cloudfront[0].cloudfront_distribution_domain_name
    zone_id                = module.cloudfront[0].cloudfront_distribution_hosted_zone_id
    evaluate_target_health = false
  }
}
