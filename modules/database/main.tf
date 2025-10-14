module "rds_cluster" {
  source  = "terraform-aws-modules/rds-aurora/aws"
  version = "~> 8.0"

  name           = "${var.environment}-lamp"
  engine         = "aurora-mysql"
  engine_version = "5.7.mysql_aurora.2.07.2"

  instance_class = var.db_instance_class
  instances = {
    one = {}
    two = var.multi_az ? {} : null
  }

  database_name   = var.db_name
  master_username = var.db_username
  master_password = var.db_password

  vpc_security_group_ids = [var.db_security_group_id]
  db_subnet_group_name   = aws_db_subnet_group.main.name

  backup_retention_period = var.backup_retention_period
  skip_final_snapshot     = var.skip_final_snapshot
  deletion_protection     = var.deletion_protection

  storage_encrypted = true
  kms_key_id        = var.kms_key_id

  apply_immediately   = true
  monitoring_interval = 60

  tags = var.common_tags
}

# DB Subnet Group using VPC module
resource "aws_db_subnet_group" "main" {
  name       = "${var.environment}-db-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = var.common_tags
}
