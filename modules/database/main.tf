# RDS Subnet Group
resource "aws_db_subnet_group" "main" {
  name       = "${var.environment}-db-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = var.common_tags
}

# RDS Cluster
resource "aws_rds_cluster" "main" {
  cluster_identifier      = "${var.environment}-lamp-cluster"
  engine                  = "aurora-mysql"
  engine_version          = "5.7.mysql_aurora.2.07.2"
  database_name           = "lampdb"
  master_username         = var.db_username
  master_password         = var.db_password
  backup_retention_period = var.environment == "prod" ? 35 : 7
  preferred_backup_window = "02:00-03:00"
  deletion_protection     = var.environment == "prod" ? true : false
  storage_encrypted       = true
  kms_key_id              = var.kms_key_id
  vpc_security_group_ids  = [var.db_security_group_id]
  db_subnet_group_name    = aws_db_subnet_group.main.name
  skip_final_snapshot     = var.environment == "prod" ? false : true

  tags = var.common_tags
}

# RDS Cluster Instances
resource "aws_rds_cluster_instance" "main" {
  count               = var.multi_az ? 2 : 1
  identifier          = "${var.environment}-lamp-instance-${count.index}"
  cluster_identifier  = aws_rds_cluster.main.id
  instance_class      = var.db_instance_class
  engine              = aws_rds_cluster.main.engine
  engine_version      = aws_rds_cluster.main.engine_version
  publicly_accessible = false

  tags = var.common_tags
}
