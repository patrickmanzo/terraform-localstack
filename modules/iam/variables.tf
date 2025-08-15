
variable "eks_cluster_oidc_issuer_url" {
  description = "The URL of the EKS cluster's OpenID Connect identity provider."
  type        = string
  # No default, this must be provided from the EKS module output
}

variable "eks_cluster_oidc_provider_arn" {
  description = "The ARN of the EKS cluster's OpenID Connect identity provider."
  type        = string
  # No default, this must be provided from the EKS module output
}

variable "irsa_roles" {
  description = "A list of objects defining IAM roles to be associated with Kubernetes Service Accounts (IRSA)."
  type = list(object({
    name                 = string # Unique name for this role (e.g., "s3-reader")
    namespace            = string # Kubernetes namespace (e.g., "default", "kube-system")
    service_account_name = string # Kubernetes Service Account name (e.g., "s3-reader-sa")
    policies             = list(string) # List of IAM policy ARNs to attach (e.g., ["arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"])
  }))
  default = []
}

variable "custom_iam_policies" {
  description = "A list of objects defining custom IAM policies to create."
  type = list(object({
    name             = string # Unique name for this policy
    description      = string # Description of the policy
    policy_document_json = string # The IAM policy document in JSON format
  }))
  default = []
}

variable "general_iam_roles" {
  description = "A list of objects defining general-purpose IAM roles (non-IRSA)."
  type = list(object({
    name                    = string # Unique name for this role
    assume_role_policy_json = string # The AssumeRole policy document in JSON format
    policies                = list(string) # List of IAM policy ARNs to attach
    description             = optional(string) # Optional description
  }))
  default = []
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