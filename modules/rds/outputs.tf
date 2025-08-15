
output "db_instance_address" {
  description = "The connection endpoint address of the RDS instance."
  value       = aws_db_instance.this.address
}

output "db_instance_port" {
  description = "The connection port of the RDS instance."
  value       = aws_db_instance.this.port
}

output "db_instance_arn" {
  description = "The ARN of the RDS instance."
  value       = aws_db_instance.this.arn
}

output "db_instance_id" {
  description = "The ID of the RDS instance."
  value       = aws_db_instance.this.id
}

output "db_security_group_id" {
  description = "The ID of the security group attached to the RDS instance."
  value       = aws_security_group.db_sg.id
}

output "db_password_secret_arn" {
  description = "The ARN of the Secrets Manager secret storing the DB master password."
  value       = aws_secretsmanager_secret.db_password.arn
}

output "db_username" {
  description = "The master username for the database."
  value       = aws_db_instance.this.username
}