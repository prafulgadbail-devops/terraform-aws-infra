# ---------------------------------------------------------------
# Data - things that already exist, Terraform only reads them
# ---------------------------------------------------------------

data "aws_caller_identity" "current" {}

# ------------------------- Network (shared layer) -------------------------
data "aws_vpc" "shared" {
  tags = {
    Name = "shared-vpc"
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.shared.id]
  }
  tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.shared.id]
  }
  tags = {
    "kubernetes.io/role/elb" = "1"
  }
}

# ------------------------- Common EKS roles (shared layer) -------------------------
data "aws_iam_role" "alb_controller" {
  name = "shared-eks-alb-controller-role"
}

data "aws_iam_role" "ebs_csi" {
  name = "shared-eks-ebs-csi-role"
}

data "aws_iam_role" "cluster_autoscaler" {
  name = "shared-eks-cluster-autoscaler-role"
}

# ------------------------- Jenkins -------------------------
data "aws_iam_role" "jenkins" {
  name = var.jenkins_role_name
}

data "aws_security_group" "jenkins" {
  name   = var.jenkins_sg_name
  vpc_id = data.aws_vpc.shared.id
}

# ------------------------- Route 53 -------------------------
data "aws_route53_zone" "main" {
  name = var.hosted_zone_name
}

# ------------------------- ACM -------------------------
# CloudFront certificate must be in us-east-1
data "aws_acm_certificate" "cloudfront" {
  provider    = aws.us_east_1
  domain      = var.acm_domain_name
  statuses    = ["ISSUED"]
  most_recent = true
}

# ALB certificate is in the cluster region
data "aws_acm_certificate" "alb" {
  domain      = var.acm_domain_name
  statuses    = ["ISSUED"]
  most_recent = true
}

# ------------------------- CloudFront IP list -------------------------
# Used by the ALB security group
data "aws_ec2_managed_prefix_list" "cloudfront" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

# ------------------------- ALB (created by the Kubernetes Ingress) -------------------------
data "aws_lb" "app" {
  count = var.enable_cloudfront ? 1 : 0

  tags = {
    "elbv2.k8s.aws/cluster" = var.eks_cluster_name
    "ingress.k8s.aws/stack" = var.alb_ingress_stack
  }
}
