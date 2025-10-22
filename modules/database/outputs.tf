output "db_endpoint" {
  description = "RDS cluster endpoint"
  value       = try(module.rds_cluster.cluster_endpoint, "")
  sensitive   = true
}

output "db_reader_endpoint" {
  description = "RDS cluster reader endpoint"
  value       = try(module.rds_cluster.cluster_reader_endpoint, "")
}

output "db_port" {
  description = "RDS cluster port"
  value       = try(module.rds_cluster.cluster_port, 3306)
}

output "db_name" {
  description = "Database name"
  value       = try(module.rds_cluster.cluster_database_name, "")
}

output "db_username" {
  description = "Database master username"
  value       = try(module.rds_cluster.cluster_master_username, "")
  sensitive   = true
}

output "db_cluster_identifier" {
  description = "RDS cluster identifier"
  value       = try(module.rds_cluster.cluster_id, "")
}

output "db_instance_ids" {
  description = "List of RDS instance IDs"
  value       = try(module.rds_cluster.cluster_members, [])
}

output "db_instance_endpoints" {
  description = "List of RDS instance endpoints"
  value       = try(module.rds_cluster.cluster_instance_endpoints, [])
}

output "db_subnet_group_name" {
  description = "Database subnet group name"
  value       = aws_db_subnet_group.main.name
}

output "db_subnet_group_id" {
  description = "Database subnet group ID"
  value       = aws_db_subnet_group.main.id
}

output "db_cluster_resource_id" {
  description = "RDS cluster resource ID"
  value       = try(module.rds_cluster.cluster_resource_id, "")
}

output "db_instance_resource_ids" {
  description = "List of RDS instance resource IDs"
  value       = try(module.rds_cluster.cluster_instance_resource_ids, [])
}

output "db_security_group_ids" {
  description = "Database security group IDs"
  value       = try(module.rds_cluster.security_group_id, "")
}
