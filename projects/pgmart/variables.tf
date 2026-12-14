# ------------------------- AWS -------------------------
variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
}

# ------------------------- EKS -------------------------
variable "eks_cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "eks_cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
}

variable "enable_irsa" {
  description = "Create the OIDC provider for IRSA (not needed with Pod Identity)"
  type        = bool
  default     = false
}

variable "eks_node_instance_types" {
  description = "Instance types for the node group"
  type        = list(string)
}

variable "eks_node_ami_type" {
  description = "AMI type for the node group"
  type        = string
}

variable "eks_node_min_size" {
  description = "Minimum number of nodes"
  type        = number
}

variable "eks_node_max_size" {
  description = "Maximum number of nodes"
  type        = number
}

variable "eks_node_desired_size" {
  description = "Desired number of nodes (used only at creation)"
  type        = number
}

# ------------------------- Jenkins (already created) -------------------------
variable "jenkins_role_name" {
  description = "IAM role name attached to the Jenkins agent"
  type        = string
}

variable "jenkins_sg_name" {
  description = "Security group name of the Jenkins agent"
  type        = string
}

# ------------------------- RDS -------------------------
variable "rds_identifier" {
  description = "Identifier for the RDS instance"
  type        = string
}

variable "rds_engine" {
  description = "Database engine"
  type        = string
}

variable "rds_engine_version" {
  description = "Engine version"
  type        = string
}

variable "rds_instance_class" {
  description = "RDS instance class"
  type        = string
}

variable "rds_allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
}


variable "rds_username" {
  description = "Master username"
  type        = string
}

variable "rds_port" {
  description = "Database port"
  type        = number
}

variable "rds_backup_retention_days" {
  description = "Days to keep automated backups"
  type        = number
}

variable "rds_skip_final_snapshot" {
  description = "Skip the final snapshot on destroy"
  type        = bool
}

# ------------------------- ECR -------------------------
variable "ecr_repository_names" {
  description = "ECR repository names (one per service)"
  type        = list(string)
}

# ------------------------- S3 -------------------------
variable "s3_buckets" {
  description = "Bucket names (must be globally unique)"
  type        = map(string)
}

variable "s3_force_destroy" {
  description = "Delete non-empty buckets on destroy"
  type        = bool
}

# ------------------------- Domain and CloudFront -------------------------
variable "domain_name" {
  description = "Public name of the application"
  type        = string
}

variable "hosted_zone_name" {
  description = "Existing Route 53 hosted zone"
  type        = string
}

variable "acm_domain_name" {
  description = "Domain name on the existing ACM certificates"
  type        = string
}

variable "enable_cloudfront" {
  description = "Set true after the Ingress has created the ALB"
  type        = bool
}

# ---------- Ingress stack tag of the ALB used as CloudFront origin ----------
variable "alb_ingress_stack" {
  type = string
}
