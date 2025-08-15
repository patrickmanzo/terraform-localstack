
variable "instance_name" {
  description = "Name of the EC2 instance."
  type        = string
}

variable "instance_type" {
  description = "Type of the EC2 instance."
  type        = string
  default     = "t2.micro" # Good default for dev/testing
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance. If null, it will use a data source to find the latest Amazon Linux 2 AMI."
  type        = string
  default     = null # Allows dynamic lookup by default
}

variable "subnet_id" {
  description = "Subnet ID where the instance will be created."
  type        = string
}

variable "key_name" {
  description = "Name of the SSH key pair to use for the instance."
  type        = string
}

variable "associate_public_ip_address" {
  description = "Whether to assign a public IP address to the instance."
  type        = bool
  default     = true
}

variable "additional_security_group_ids" {
  description = "A list of additional Security Group IDs to associate with the instance."
  type        = list(string)
  default     = []
}

variable "environment" {
  description = "The deployment environment (e.g., dev, prod)."
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC where the EC2 instance will reside."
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