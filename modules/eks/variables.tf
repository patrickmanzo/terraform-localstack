
variable "vpc_id" {
  description = "The ID of the VPC where the EKS cluster will be deployed."
  type        = string
}

variable "private_subnet_ids" {
  description = "A list of private subnet IDs for the EKS worker nodes and cluster ENIs."
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "A list of public subnet IDs (optional, mainly for Load Balancers or public facing services)."
  type        = list(string)
  default     = []
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster (e.g., '1.32')."
  type        = string
  default     = "1.32" # Latest recommended stable
}

variable "cluster_name" {
  description = "Name for the EKS cluster."
  type        = string
}

variable "node_group_instance_types" {
  description = "List of instance types for the EKS managed node group."
  type        = list(string)
  default     = ["t3.medium"] # Good for dev, adjust for prod
}

variable "node_group_min_size" {
  description = "Minimum size of the node group."
  type        = number
  default     = 1
}

variable "node_group_max_size" {
  description = "Maximum size of the node group."
  type        = number
  default     = 3
}

variable "node_group_desired_size" {
  description = "Desired size of the node group."
  type        = number
  default     = 1
}

variable "node_group_ami_type" {
  description = "AMI type for the node group (e.g., AL2_x86_64, AL2023_x86_64, BOTTLEROCKET_x86_64)."
  type        = string
  default     = "AL2023_x86_64_STANDARD" # Recommended new standard for general purpose
}

variable "node_group_ami_id" {
  description = "Optional: Specific AMI ID for the node group. If null, module will use EKS-optimized AMI data source."
  type        = string
  default     = null
}

variable "node_group_disk_size" {
  description = "Disk size (GB) for the EKS worker nodes' root volume."
  type        = number
  default     = 20
}

variable "ssh_key_name" {
  description = "The name of the SSH Key Pair to use for EC2 instances in the node group (optional)."
  type        = string
  default     = null # Best practice: disable direct SSH or use SSM
}

variable "enable_public_endpoint_access" {
  description = "Whether to enable public access to the EKS cluster endpoint."
  type        = bool
  default     = false # Recommended for production (private only)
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

variable "vpc_cidr_block" {
  description = "The CIDR block of the VPC (needed for Control Plane SG ingress)."
  type        = string
}