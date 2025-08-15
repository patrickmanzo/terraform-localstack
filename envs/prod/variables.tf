# envs/prod/variables.tf

variable "region" {
  type        = string
  description = "AWS region for production deployment."
  default     = "us-east-1"
}

variable "environment" {
  type        = string
  default     = "prod"
  description = "The deployment environment."
}

variable "project" {
  type        = string
  default     = "production-core" # More specific project name for prod
  description = "The project name for resource tagging and naming."
}

variable "vpc_cidr_block" {
  type        = string
  default     = "10.100.0.0/16" # Different CIDR for production to avoid conflicts
  description = "CIDR block for the production VPC."
}

variable "public_subnet_cidrs" {
  type        = list(string)
  default     = ["10.100.1.0/24", "10.100.2.0/24", "10.100.3.0/24"] # More AZs for prod
  description = "CIDR blocks for production public subnets."
}

variable "private_subnet_cidrs" {
  type        = list(string)
  default     = ["10.100.11.0/24", "10.100.12.0/24", "10.100.13.0/24"] # More AZs for prod
  description = "CIDR blocks for production private subnets."
}

variable "key_name" {
  type        = string
  description = "Name of the SSH key pair for production instances (ensure it's secure)."
  # No default here for production, force explicit input for security.
}

variable "ami_id" {
  type        = string
  default     = null # Or specify a golden AMI ID for production
  description = "Specific AMI ID to use for EC2 in production. If null, module will find a default."
}