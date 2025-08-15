
variable "vpc_id" {
  description = "The ID of the VPC where the RDS instance will be deployed."
  type        = string
}

variable "private_subnet_ids" {
  description = "A list of private subnet IDs for the RDS DB Subnet Group."
  type        = list(string)
}

variable "db_sg_source_security_group_ids" {
  description = "A list of Security Group IDs that are allowed to connect to the database."
  type        = list(string)
  default     = [] # Should be explicitly provided by calling module (e.g., EKS Node Group SG)
}

variable "db_name" {
  description = "The name of the database to create inside the RDS instance."
  type        = string
}

variable "db_username" {
  description = "Master username for the database."
  type        = string
}

variable "db_password" {
  description = "Master password for the database. SHOULD BE MARKED SENSITIVE IN ROOT MODULE."
  type        = string
  sensitive   = true # Mark as sensitive in the module, but root caller also needs sensitive = true
}

variable "db_engine" {
  description = "The database engine to use (e.g., postgres, oracle-ee, mysql)."
  type        = string
  validation {
    condition = contains(["postgres", "oracle-ee", "oracle-se2", "mysql"], var.db_engine)
    error_message = "Supported engines are postgres, oracle-ee, oracle-se2, mysql."
  }
}

variable "db_engine_version" {
  description = "The engine version to use."
  type        = string
}

variable "db_instance_class" {
  description = "The size of the DB instance."
  type        = string
}

variable "db_allocated_storage" {
  description = "The allocated storage in GB."
  type        = number
}

variable "db_port" {
  description = "The port on which the DB accepts connections."
  type        = number
  default     = 5432 # Default for PostgreSQL, override for Oracle (1521)
}

variable "multi_az" {
  description = "Specifies if the DB instance is a Multi-AZ deployment. Recommended for production."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Determines whether a final DB snapshot is created before the DB instance is deleted. Set to false for production."
  type        = bool
  default     = true
}

variable "backup_retention_period" {
  description = "The number of days to retain automated backups."
  type        = number
  default     = 7 # Recommended for production, 0 for dev (no backups)
}

variable "enable_deletion_protection" {
  description = "Set to true to enable deletion protection for the DB instance. HIGHLY RECOMMENDED for production."
  type        = bool
  default     = false
}

variable "db_parameter_group_name" {
  description = "Name of the DB parameter group to associate with the instance."
  type        = string
  default     = null
}

variable "db_option_group_name" {
  description = "Name of the DB option group to associate with the instance (often used for Oracle features)."
  type        = string
  default     = null
}

variable "db_kms_key_arn" {
  description = "ARN of the KMS key to use for encrypting the database storage. Optional."
  type        = string
  default     = null # Use default AWS-managed key if not provided
}

# Oracle-specific variables (only apply if db_engine is Oracle)
variable "oracle_license_model" {
  description = "License model for Oracle DB instance (e.g., license-included, bring-your-own-license)."
  type        = string
  default     = "license-included"
}

variable "oracle_character_set_name" {
  description = "The character set name to use for Oracle DB instance."
  type        = string
  default     = "AL32UTF8" # Common default
}

variable "oracle_nchar_character_set_name" {
  description = "The NCHAR character set name to use for Oracle DB instance."
  type        = string
  default     = "AL16UTF16" # Common default
}

variable "environment" {
  description = "The deployment environment (e.g., dev, prod)."
  type        = string
}

variable "project" {
  description = "The project name."
  type        = string
}

variable "name_prefix" {
  description = "Prefix for all resource names (e.g., project-environment)."
  type        = string
}

variable "common_tags" {
  description = "A map of common tags to apply to all resources."
  type        = map(string)
  default     = {}
}