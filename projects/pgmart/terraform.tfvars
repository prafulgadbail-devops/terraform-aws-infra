# ------------------------- AWS -------------------------
aws_region = "ap-south-1"

tags = {
  Project     = "pgmart"
  Environment = "dev"
  ManagedBy   = "terraform"
  Owner       = "Praful Gadbail"
}

# ------------------------- EKS -------------------------
eks_cluster_name        = "pgmart-cluster"
eks_cluster_version     = "1.37"
eks_public_access_cidrs = ["0.0.0.0/0"] # better: ["YOUR_IP/32", "JENKINS_PUBLIC_IP/32"]
enable_irsa             = false

eks_node_instance_types = ["c7i-flex.large"]
eks_node_ami_type       = "AL2023_x86_64_STANDARD"
eks_node_min_size       = 2
eks_node_max_size       = 5
eks_node_desired_size   = 2

# ------------------------- Jenkins -------------------------
# Fill these after the Jenkins server is created inside shared-vpc
jenkins_security_group_id = "sg-019dee56966b39286"
jenkins_role_arn          = "arn:aws:iam::938145531848:role/jenkins-ecr-eks-role"

# ------------------------- RDS -------------------------
rds_identifier            = "pgmart-db"
rds_engine                = "postgres"
rds_engine_version        = "16"
rds_instance_class        = "db.t3.micro"
rds_allocated_storage     = 20
rds_db_name               = "pgmart"
rds_username              = "pgadmin"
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
  frontend = {
    bucket_name  = "pgmart-frontend"
    block_public = true
  }
  media = {
    bucket_name  = "pgmart-media"
    block_public = true
  }
  logs = {
    bucket_name  = "pgmart-eks-logs"
    block_public = true
  }
}