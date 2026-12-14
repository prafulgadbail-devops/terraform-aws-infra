# ------------------------- AWS -------------------------
aws_region = "ap-south-1"

tags = {
  Project     = "pgmart"
  Environment = "dev"
  ManagedBy   = "terraform"
  Owner       = "Praful Gadbail"
}

# ------------------------- EKS -------------------------
eks_cluster_name    = "pgmart-cluster"
eks_cluster_version = "1.37"
enable_irsa         = false

eks_node_instance_types = ["c7i-flex.large"]
eks_node_ami_type       = "AL2023_x86_64_STANDARD"
eks_node_min_size       = 2
eks_node_max_size       = 5
eks_node_desired_size   = 2

# ------------------------- Jenkins (already created) -------------------------
jenkins_role_name = "jenkins-ecr-eks-role"
jenkins_sg_name   = "jenkins-sg"

# ------------------------- RDS -------------------------
rds_identifier            = "pgmart-db"
rds_engine                = "postgres"
rds_engine_version        = "16"
rds_instance_class        = "db.t3.micro"
rds_allocated_storage     = 20
rds_username              = "postgres"
rds_port                  = 5432
rds_backup_retention_days = 1
rds_skip_final_snapshot   = true

# ------------------------- ECR -------------------------
ecr_repository_names = [
  "pgmart/gateway-service",
  "pgmart/user-service",
  "pgmart/catalog-service",
  "pgmart/order-service"
]

# ------------------------- S3 -------------------------
s3_force_destroy = true

s3_buckets = {
  frontend = "pgmart-frontend"
  media    = "pgmart-media"
  logs     = "pgmart-eks-logs"
}

# ------------------------- Domain and CloudFront -------------------------
domain_name      = "pgmart.aws.prafulgadbail.online"
hosted_zone_name = "aws.prafulgadbail.online"
acm_domain_name  = "*.aws.prafulgadbail.online"

# Keep false for the first apply. Set true after the Ingress creates the ALB
enable_cloudfront = false

alb_ingress_stack = "pgmart/pgmart-ingress"
