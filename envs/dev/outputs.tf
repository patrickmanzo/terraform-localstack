# VPC Outputs (useful for general network information)
output "vpc_id" {
  description = "The ID of the main VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.vpc.private_subnet_ids
}


# EC2 Outputs (if you have a bastion or key EC2 instance)
output "ec2_bastion_public_ip" {
  description = "Public IP of the bastion EC2 instance (if deployed)."
  # Directly reference the output.
  # If you want to ensure it's null if no public IP is assigned,
  # you'd need the EC2 module to output null in that case.
  value       = module.ec2.public_ip
}

## EKS Cluster Outputs
#output "eks_cluster_name" {
#  description = "The name of the EKS Kubernetes cluster."
#  value       = module.eks.cluster_name
#}
#
#output "eks_cluster_endpoint" {
#  description = "The endpoint URL for the EKS Kubernetes API server."
#  value       = module.eks.cluster_endpoint
#}
#
#output "eks_kubeconfig_certificate_authority_data" {
#  description = "Base64 encoded certificate data for Kubeconfig."
#  value       = module.eks.kubeconfig_certificate_authority_data
#  sensitive   = true # Mark sensitive as it's a security credential
#}
#
#output "eks_oidc_provider_arn" {
#  description = "The ARN of the EKS OIDC identity provider for IRSA."
#  value       = module.eks.cluster_oidc_provider_arn
#}

# S3 Outputs
output "s3_app_data_bucket_name" {
  description = "The name of the application data S3 bucket."
  value       = module.s3_app_data_bucket.bucket_id
}

output "s3_app_data_bucket_arn" {
  description = "The ARN of the application data S3 bucket."
  value       = module.s3_app_data_bucket.bucket_arn
}


## RDS Outputs
#output "postgres_db_endpoint" {
#  description = "The connection endpoint address for the PostgreSQL database."
#  value       = module.rds_postgres.db_instance_address
#}
#
#output "postgres_db_port" {
#  description = "The connection port for the PostgreSQL database."
#  value       = module.rds_postgres.db_instance_port
#}
#
#output "postgres_db_secret_arn" {
#  description = "The ARN of the Secrets Manager secret containing the PostgreSQL database credentials."
#  value       = module.rds_postgres.db_password_secret_arn
#}
#
#output "oracle_db_endpoint" {
#  description = "The connection endpoint address for the Oracle database."
#  value       = module.rds_oracle.db_instance_address
#}
#
#output "oracle_db_port" {
#  description = "The connection port for the Oracle database."
#  value       = module.rds_oracle.db_instance_port
#}
#
#output "oracle_db_secret_arn" {
#  description = "The ARN of the Secrets Manager secret containing the Oracle database credentials."
#  value       = module.rds_oracle.db_password_secret_arn
#}

# IAM Outputs (ARNs of key roles/policies that might be consumed elsewhere)
#output "irsa_s3_app_reader_role_arn" {
#  description = "ARN of the IAM Role for S3 App Reader Service Account."
#  value       = module.iam_config.irsa_role_arns["s3-app-reader"] # Match key from your IAM module call
#}

output "custom_app_data_s3_rw_policy_arn" {
  description = "ARN of the custom IAM policy for S3 App Data read/write."
  value       = module.iam_config.custom_policy_arns["app-data-s3-rw"] # Match key from your IAM module call
}