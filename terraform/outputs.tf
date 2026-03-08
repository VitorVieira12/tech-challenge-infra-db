output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.tech_challenge.endpoint
}

output "rds_address" {
  description = "RDS instance address (without port)"
  value       = aws_db_instance.tech_challenge.address
}

output "rds_port" {
  description = "RDS instance port"
  value       = aws_db_instance.tech_challenge.port
}

output "rds_database_name" {
  description = "RDS database name"
  value       = aws_db_instance.tech_challenge.db_name
}

output "rds_security_group_id" {
  description = "Security group ID for RDS"
  value       = aws_security_group.rds.id
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "connection_string" {
  description = "Database connection string"
  value       = "postgresql://${var.db_username}:****@${aws_db_instance.tech_challenge.endpoint}/${aws_db_instance.tech_challenge.db_name}"
  sensitive   = true
}


