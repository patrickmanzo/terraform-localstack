# --------------------------------------------------------------------------------------
# VPC Variables                                                                        #
# --------------------------------------------------------------------------------------
variable "region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region for deployment."
}

# LocalStack specific credentials - do NOT use for real AWS
variable "access_key" {
  type    = string
  default = "test"
}

variable "secret_key" {
  type    = string
  default = "test"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "project" {
  type    = string
  default = "localstack"
  description = "The project name for resource tagging and naming."
}

variable "vpc_cidr_block" {
  type    = string
  default = "10.120.0.0/16"
  description = "CIDR block for the VPC."
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.120.1.0/24", "10.120.2.0/24", "10.120.3.0/24"]
  description = "CIDR blocks for public subnets."
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.120.11.0/24", "10.120.12.0/24", "10.120.13.0/24"]
  description = "CIDR blocks for private subnets."
}

variable "key_name" {
  type    = string
  default = "localstack-key" # This key must exist in LocalStack/AWS
  description = "Name of the SSH key pair."
}

variable "ami_id" {
  type    = string
  default = null # Let the module decide, or specify if needed for specific tests
  description = "Optional: Specific AMI ID to use for EC2. If null, module will find a default."
}

variable "security_level" {
  type    = string
  default = "High" # Default security level for dev environment
  description = "Security level for tagging and resource management."
}

variable "account_id" {
  type        = string
  default     = "123456789012" # Dummy value for LocalStack, not used in real AWS
  description = "Account ID for tagging purposes."
}

# --------------------------------------------------------------------------------------
# EKS Variables                                                                        #
# --------------------------------------------------------------------------------------
#variable "eks_kubernetes_version" {
#  description = "Kubernetes version for the EKS cluster."
#  type        = string
#  default     = "1.33"
#}
#
#variable "eks_node_group_instance_types" {
#  description = "List of instance types for the EKS managed node group."
#  type        = list(string)
#  default     = ["t3.medium"]
#}
#
#variable "eks_node_group_min_size" {
#  description = "Minimum size of the EKS node group."
#  type        = number
#  default     = 1
#}
#
#variable "eks_node_group_max_size" {
#  description = "Maximum size of the EKS node group."
#  type        = number
#  default     = 2 # Start small for dev
#}
#
#variable "eks_node_group_desired_size" {
#  description = "Desired size of the EKS node group."
#  type        = number
#  default     = 1
#}
#
#variable "eks_node_group_ami_type" {
#  description = "AMI type for the EKS node group (e.g., AL2_x86_64, AL2023_x86_64, BOTTLEROCKET_x86_64)."
#  type        = string
#  default     = "AL2_x86_64" # Recommended new standard
#}
#
#variable "eks_node_group_ami_id" {
#  description = "Optional: Specific AMI ID for the EKS node group. If null, module will use EKS-optimized AMI data source."
#  type        = string
#  # For LocalStack, you can use a dummy AMI here if the data source fails.
#  # For example, "ami-0abcdef1234567890" or any string LocalStack accepts.
#  default     = "ami-0abcdef1234567890"
#}
#
#variable "eks_node_group_disk_size" {
#  description = "Disk size (GB) for the EKS worker nodes' root volume."
#  type        = number
#  default     = 80
#}
#
# --------------------------------------------------------------------------------------
# RDS Variables                                                                        #
# --------------------------------------------------------------------------------------
# RDS Database Passwords (Marked as sensitive)
#variable "app_db_password" {
#  description = "Master password for the application PostgreSQL database."
#  type        = string
#  sensitive   = true
#  default     = "DevPassword123!" # Use a strong, random password for dev, but NOT for prod.
#}
#
#variable "oracle_db_password" {
#  description = "Master password for the Oracle database."
#  type        = string
#  sensitive   = true
#  default     = "OracleDevPass456!" # Use a strong, random password for dev, but NOT for prod.
#}