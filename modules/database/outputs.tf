output "db_endpoint" {
  description = "The connection endpoint for the RDS instance (host:port)."
  value       = aws_db_instance.main.endpoint
  sensitive   = true
}

output "db_host" {
  description = "The hostname of the RDS instance."
  value       = aws_db_instance.main.address
  sensitive   = true
}

output "db_port" {
  description = "The port the RDS instance is listening on."
  value       = aws_db_instance.main.port
}

output "db_name" {
  description = "The name of the database."
  value       = aws_db_instance.main.db_name
}

output "db_security_group_id" {
  description = "The ID of the RDS security group."
  value       = aws_security_group.rds.id
}

output "db_instance_id" {
  description = "The RDS instance identifier."
  value       = aws_db_instance.main.identifier
}

output "db_instance_arn" {
  description = "The ARN of the RDS instance."
  value       = aws_db_instance.main.arn
}
