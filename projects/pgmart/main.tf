# ---------------------------------------------------------------
# Shared VPC — created by the shared/ layer (apply it first)
# ---------------------------------------------------------------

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

data "aws_caller_identity" "current" {}

# ---------------------------------------------------------------
# EKS
# ---------------------------------------------------------------

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  name               = var.eks_cluster_name
  kubernetes_version = var.eks_cluster_version

  vpc_id     = data.aws_vpc.shared.id
  subnet_ids = data.aws_subnets.public.ids

  # ------------------------- Access -------------------------
  endpoint_public_access                   = true
  endpoint_public_access_cidrs             = var.eks_public_access_cidrs
  enable_cluster_creator_admin_permissions = true

  access_entries = {
    for arn in compact([var.jenkins_role_arn]) : "jenkins" => {
      principal_arn = arn
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }

  security_group_additional_rules = {
    for id in compact([var.jenkins_security_group_id]) : "jenkins_https" => {
      description              = "Jenkins to EKS API"
      from_port                = 443
      to_port                  = 443
      source_security_group_id = id
    }
  }

  # ------------------------- Switched-off defaults -------------------------
  enable_irsa                 = var.enable_irsa
  create_kms_key              = false
  encryption_config           = null
  create_cloudwatch_log_group = false
  enabled_log_types           = []

  upgrade_policy = {
    support_type = "STANDARD"
  }

  # ------------------------- Add-ons -------------------------
  addons = {
    coredns    = {}
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
    eks-pod-identity-agent = {
      before_compute = true
    }
  }

  # ------------------------- Node group -------------------------
  eks_managed_node_groups = {
    pgmart-ng = {
      instance_types = var.eks_node_instance_types
      ami_type       = var.eks_node_ami_type
      min_size       = var.eks_node_min_size
      max_size       = var.eks_node_max_size
      desired_size   = var.eks_node_desired_size

      metadata_options = {
        http_endpoint               = "enabled"
        http_tokens                 = "required"
        http_put_response_hop_limit = 2
      }
    }
  }

  tags = var.tags
}

# ---------------------------------------------------------------
# RDS — Security Group
# ---------------------------------------------------------------

resource "aws_security_group" "rds" {
  name        = "${var.rds_identifier}-sg"
  description = "Security group for RDS"
  vpc_id      = data.aws_vpc.shared.id
  tags        = var.tags
}

resource "aws_vpc_security_group_ingress_rule" "rds_from_eks" {
  security_group_id            = aws_security_group.rds.id
  referenced_security_group_id = module.eks.node_security_group_id
  description                  = "PostgreSQL from EKS nodes"
  from_port                    = var.rds_port
  to_port                      = var.rds_port
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "rds_from_jenkins" {
  count = var.jenkins_security_group_id == "" ? 0 : 1

  security_group_id            = aws_security_group.rds.id
  referenced_security_group_id = var.jenkins_security_group_id
  description                  = "PostgreSQL from Jenkins server (create databases)"
  from_port                    = var.rds_port
  to_port                      = var.rds_port
  ip_protocol                  = "tcp"
}

# ---------------------------------------------------------------
# RDS
# ---------------------------------------------------------------

module "rds" {
  source  = "terraform-aws-modules/rds/aws"
  version = "7.2.2"

  identifier               = var.rds_identifier
  engine                   = var.rds_engine
  engine_version           = var.rds_engine_version
  instance_class           = var.rds_instance_class
  allocated_storage        = var.rds_allocated_storage
  engine_lifecycle_support = "open-source-rds-extended-support-disabled"

  db_name  = var.rds_db_name
  username = var.rds_username
  port     = var.rds_port

  vpc_security_group_ids = [aws_security_group.rds.id]
  create_db_subnet_group = true
  subnet_ids             = data.aws_subnets.private.ids

  create_db_parameter_group = false

  backup_retention_period = var.rds_backup_retention_days
  skip_final_snapshot     = var.rds_skip_final_snapshot

  tags = var.tags
}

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

# ---------------------------------------------------------------
# S3 — frontend, media, logs
# Account ID suffix keeps bucket names globally unique
# ---------------------------------------------------------------

module "s3" {
  source   = "terraform-aws-modules/s3-bucket/aws"
  version  = "5.18.0"
  for_each = var.s3_buckets

  bucket        = "${each.value.bucket_name}-${data.aws_caller_identity.current.account_id}"
  force_destroy = var.s3_force_destroy

  block_public_acls       = each.value.block_public
  block_public_policy     = each.value.block_public
  ignore_public_acls      = each.value.block_public
  restrict_public_buckets = each.value.block_public

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  tags = var.tags
}