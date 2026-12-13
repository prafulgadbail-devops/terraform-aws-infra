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
  enable_cluster_creator_admin_permissions = true
  # API endpoint: public for now (so kubectl/terraform can reach it from outside the VPC)
  endpoint_public_access       = true
  endpoint_public_access_cidrs = ["0.0.0.0/0"]

  # Jenkins deploys to the cluster with its existing IAM role
  access_entries = {
    jenkins = {
      principal_arn = data.aws_iam_role.jenkins.arn
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }

  security_group_additional_rules = {
    jenkins_https = {
      description              = "Jenkins to EKS API"
      from_port                = 443
      to_port                  = 443
      source_security_group_id = data.aws_security_group.jenkins.id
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
