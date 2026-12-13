# ------------------------- EKS -------------------------
output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "eks_node_security_group_id" {
  value = module.eks.node_security_group_id
}

# ------------------------- RDS -------------------------
output "rds_address" {
  description = "Hostname only — use as DB_HOST"
  value       = module.rds.db_instance_address
}

output "rds_port" {
  value = module.rds.db_instance_port
}

output "rds_master_secret_arn" {
  description = "Secrets Manager secret holding the master password"
  value       = module.rds.db_instance_master_user_secret_arn
}

# ------------------------- ECR -------------------------
output "ecr_repository_urls" {
  value = { for name, repo in module.ecr : name => repo.repository_url }
}

# ------------------------- S3 -------------------------
output "s3_bucket_names" {
  value = { for key, bucket in module.s3 : key => bucket.s3_bucket_id }
}

output "s3_bucket_arns" {
  value = { for key, bucket in module.s3 : key => bucket.s3_bucket_arn }
}

# ------------------------- IAM -------------------------
output "loki_role_arn" {
  value = aws_iam_role.loki.arn
}

output "eso_role_arn" {
  value = aws_iam_role.eso.arn
}

output "catalog_role_arn" {
  value = aws_iam_role.catalog.arn
}

# ------------------------- Edge -------------------------
output "alb_certificate_arn" {
  description = "Use in the Ingress certificate-arn annotation"
  value       = data.aws_acm_certificate.alb.arn
}

output "cloudfront_distribution_id" {
  description = "Use in frontend/Jenkinsfile"
  value       = try(module.cloudfront[0].cloudfront_distribution_id, null)
}
