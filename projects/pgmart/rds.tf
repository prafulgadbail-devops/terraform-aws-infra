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
  security_group_id            = aws_security_group.rds.id
  referenced_security_group_id = data.aws_security_group.jenkins.id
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
