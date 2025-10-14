output "db_endpoint" {
  description = "RDS cluster endpoint"
  value       = aws_rds_cluster.main.endpoint
  sensitive   = true
}

output "db_reader_endpoint" {
  description = "RDS cluster reader endpoint"
  value       = aws_rds_cluster.main.reader_endpoint
}

output "db_port" {
  description = "RDS cluster port"
  value       = aws_rds_cluster.main.port
}

output "db_name" {
  description = "Database name"
  value       = aws_rds_cluster.main.database_name
}

output "db_username" {
  description = "Database master username"
  value       = aws_rds_cluster.main.master_username
  sensitive   = true
}

output "db_cluster_identifier" {
  description = "RDS cluster identifier"
  value       = aws_rds_cluster.main.cluster_identifier
}

output "db_instance_ids" {
  description = "List of RDS instance IDs"
  value       = aws_rds_cluster_instance.main[*].id
}

output "db_subnet_group_name" {
  description = "Database subnet group name"
  value       = aws_db_subnet_group.main.name
}

output "db_security_group_ids" {
  description = "Database security group IDs"
  value       = aws_rds_cluster.main.vpc_security_group_ids
}
