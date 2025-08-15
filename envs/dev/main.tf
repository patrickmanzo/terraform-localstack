# Terraform block (if you added S3 backend for real AWS, it would go here)
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.20" # Always pin your provider versions!
    }
  }
  # No backend here for LocalStack dev environment
}

# Data source to fetch the current AWS Partition for ARN construction
# This needs to be in the root module if you reference it here.
data "aws_partition" "current" {}

# LocalStack Provider
provider "aws" {
  region                      = var.region
  access_key                  = var.access_key
  secret_key                  = var.secret_key
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
  s3_use_path_style           = true # LocalStack requires path-style access for S3 

  endpoints {
    s3             = "http://localhost:4566"
    ec2            = "http://localhost:4566"
    eks            = "http://localhost:4566"
    rds            = "http://localhost:4566"
    iam            = "http://localhost:4566"
    dynamodb       = "http://localhost:4566"
    secretsmanager = "http://localhost:4566"
  }
}

# AWS Provider (for real AWS dev account, if used in parallel with LocalStack for some resources)
# provider "aws" {
#   region = var.region
# }

# --------------------------------------------------------------------------------------
# LocalStack specific variables
locals {
  project     = var.project
  environment = var.environment
  account_id = "var.account_id" # LocalStack doesn't use real account IDs, but you can set a dummy value
  name_prefix = "${local.project}-${local.environment}"

  common_tags = {
    Project     = local.project
    Environment = local.environment
    ManagedBy   = "Terraform"
    CreatedBy   = "DevOpsTeam"
    Terraform   = "True"
    Owner         = "ApplicationTeam"
    CostCenter    = "DEV-APP-XYZ"
    SecurityLevel = var.security_level
  }
}

# --------------------------------------------------------------------------------------
// VPC Module
module "vpc" {
  source               = "../../modules/vpc"
  environment          = local.environment
  project              = local.project    
  name_prefix          = local.name_prefix
  vpc_cidr_block       = var.vpc_cidr_block
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  common_tags          = local.common_tags
}

# --------------------------------------------------------------------------------------
# // EKS Module
#module "eks" {
#  source                    = "../../modules/eks"
#  environment               = local.environment
#  project                   = local.project
#  name_prefix               = local.name_prefix
#  common_tags               = local.common_tags
#
#  vpc_id                    = module.vpc.vpc_id
#  private_subnet_ids        = module.vpc.private_subnet_ids
#  public_subnet_ids         = module.vpc.public_subnet_ids # Useful for ALB/NLB in public subnets
#
#  kubernetes_version        = var.eks_kubernetes_version # Use a variable for flexibility
#  cluster_name              = "${local.name_prefix}-cluster"
#
#  # Node Group Configuration
#  node_group_instance_types = var.eks_node_group_instance_types
#  node_group_min_size       = var.eks_node_group_min_size
#  node_group_max_size       = var.eks_node_group_max_size
#  node_group_desired_size   = var.eks_node_group_desired_size
#  node_group_ami_type       = var.eks_node_group_ami_type
#  node_group_ami_id         = var.eks_node_group_ami_id
#  node_group_disk_size      = var.eks_node_group_disk_size
#  ssh_key_name              = var.key_name # If you want SSH to nodes, ensure key is created/managed
#  enable_public_endpoint_access = false # For dev LocalStack, it's typically fine, but for real AWS dev, consider false.
#  vpc_cidr_block            = var.vpc_cidr_block # Pass VPC CIDR for Control Plane SG
#}

# --------------------------------------------------------------------------------------
# EC2 Module
module "ec2" {
  source                  = "../../modules/ec2"
  ami_id                  = var.ami_id
  instance_name           = "${local.name_prefix}-ec2-instance"
  subnet_id               = module.vpc.public_subnet_ids[0]
  key_name                = var.key_name
  environment             = var.environment
  vpc_id                  = module.vpc.vpc_id
  common_tags             = local.common_tags
  name_prefix             = local.name_prefix
  # additional_security_group_ids = [] # Only if needed
}

# --------------------------------------------------------------------------------------
#// RDS Module
# PostgreSQL Instance
#module "rds_postgres" {
#  source                     = "../../modules/rds"
#  environment                = local.environment
#  project                    = local.project
#  name_prefix                = local.name_prefix
#  common_tags                = local.common_tags
#
#  vpc_id                     = module.vpc.vpc_id
#  private_subnet_ids         = module.vpc.private_subnet_ids
#  # IMPORTANT: Allow access from your EKS Node Group Security Group
#  db_sg_source_security_group_ids = [module.eks.eks_node_group_security_group_id]
#
#  db_name                    = "appdb"
#  db_username                = "appuser"
#  # Best practice: Fetch password from a secure source or generate randomly.
#  # For dev, a simple string is fine, but mark as sensitive.
#  db_password                = var.app_db_password # Marked sensitive in envs/dev/variables.tf
#
#  db_engine                  = "postgres"
#  db_engine_version          = "15.4" # Latest recommended stable PostgreSQL version
#  db_instance_class          = "db.t3.micro" # Small instance for dev
#  db_allocated_storage       = 20
#
#  db_port                    = 5432 # Default for Postgres
#
#  multi_az                   = false # True for production
#  skip_final_snapshot        = true  # True for dev, false for production (to take snapshot)
#  backup_retention_period    = 0     # 0 for dev, non-zero for production
#  enable_deletion_protection = false # False for dev, true for production
#}
#
## Oracle Instance
#module "rds_oracle" {
#  source                     = "../../modules/rds"
#  environment                = local.environment
#  project                    = local.project
#  name_prefix                = local.name_prefix
#  common_tags                = local.common_tags
#
#  vpc_id                     = module.vpc.vpc_id
#  private_subnet_ids         = module.vpc.private_subnet_ids
#  # IMPORTANT: Allow access from your EKS Node Group Security Group
#  db_sg_source_security_group_ids = [module.eks.eks_node_group_security_group_id]
#
#  db_name                    = "oracledb"
#  db_username                = "oracleadmin"
#  db_password                = var.oracle_db_password # Marked sensitive in envs/dev/variables.tf
#
#  db_engine                  = "oracle-se2" # Or "oracle-ee" based on license/features
#  db_engine_version          = "19.0.0.0.ru-2023-10.rur-2023-10.r1" # Specific Oracle version
#  db_instance_class          = "db.t3.medium" # Slightly larger for Oracle
#  db_allocated_storage       = 50
#
#  db_port                    = 1521 # Default for Oracle
#
#  multi_az                   = false # True for production
#  skip_final_snapshot        = true  # True for dev, false for production
#  backup_retention_period    = 0     # 0 for dev, non-zero for production
#  enable_deletion_protection = false # False for dev, true for production
#
#  # Oracle-specific configurations
#  oracle_license_model       = "license-included" # Or "bring-your-own-license"
#  oracle_character_set_name  = "AL32UTF8"
#  oracle_nchar_character_set_name = "AL16UTF16"
#  # db_option_group_name     = "your-oracle-option-group" # If you need specific Oracle options
#}

# --------------------------------------------------------------------------------------
// S3 Module
# First, define a bucket for S3 access logs. It's best practice to log to a *separate* bucket.
resource "aws_s3_bucket" "access_log_bucket" {
  bucket        = "${local.name_prefix}-s3-access-logs"
  force_destroy = true # OK for dev
  tags          = local.common_tags
}

resource "aws_s3_bucket_acl" "access_log_bucket_acl" {
  bucket = aws_s3_bucket.access_log_bucket.id
  acl    = "log-delivery-write" # Special ACL for log delivery
}

resource "aws_s3_bucket_public_access_block" "access_log_bucket_public_access_block" {
  bucket = aws_s3_bucket.access_log_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "access_log_bucket_encryption" {
  bucket = aws_s3_bucket.access_log_bucket.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Application/data bucket
module "s3_app_data_bucket" {
  source                     = "../../modules/s3"
  bucket_name                = "${local.name_prefix}-app-data" # Globally unique name
  environment                = local.environment
  project                    = local.project
  name_prefix                = local.name_prefix
  common_tags                = local.common_tags

  # S3 Best Practices - Enabled by default in module vars, but explicit here for clarity
  force_destroy_on_delete    = true # True for dev, change to false for prod
  block_public_access        = true
  sse_algorithm              = "AES256" # Or "aws:kms" if you set up KMS
  enable_versioning          = true
  enable_access_logging      = true
  log_bucket_name            = aws_s3_bucket.access_log_bucket.id # Send logs to dedicated bucket

  # Example lifecycle rule (optional)
  lifecycle_rules = [
    {
      id     = "archive_old_objects"
      status = "Enabled"
      transitions = [
        {
          days          = 30
          storage_class = "STANDARD_IA"
        },
        {
          days          = 90
          storage_class = "GLACIER"
        }
      ]
      expiration = [
        {
          days = 365
        }
      ]
    }
  ]
}

# --------------------------------------------------------------------------------------
#// IAM Module
module "iam_config" {
  source                  = "../../modules/iam"
  environment             = local.environment
  project                 = local.project
  name_prefix             = local.name_prefix
  common_tags             = local.common_tags

  # Provide OIDC details from EKS module output for IRSA roles (set to empty string if not using EKS)
  eks_cluster_oidc_issuer_url  = ""
  eks_cluster_oidc_provider_arn = ""

  ## Example IRSA Role: A role for a Kubernetes Service Account to read from the S3 app data bucket
  #irsa_roles = [
  #  {
  #    name                 = "s3-app-reader"
  #    namespace            = "default" # Or your application namespace
  #    service_account_name = "s3-reader-sa"
  #    policies = [
  #      # You can attach AWS Managed Policies directly, or custom policies (defined below)
  #      "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonS3ReadOnlyAccess"
  #      # Or, if you define a custom policy in this module:
  #      # module.iam_config.custom_policy_arns["your-custom-s3-read-policy"]
  #    ]
  #  },
  #  # Add more IRSA roles as needed for other services (e.g., ALB Ingress Controller, Cert-Manager)
  #  {
  #    name                 = "alb-ingress-controller"
  #    namespace            = "kube-system"
  #    service_account_name = "alb-ingress-controller"
  #    policies             = ["arn:${data.aws_partition.current.partition}:iam::aws:policy/AWSLoadBalancerControllerIAMPolicy"] # AWS Managed Policy for ALB Controller
  #  },
  #]

  # Example Custom IAM Policy: A policy allowing specific read/write access to a specific S3 bucket
  custom_iam_policies = [
    {
      name        = "app-data-s3-rw"
      description = "Policy for application read/write access to the app data S3 bucket"
      policy_document_json = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Effect = "Allow"
            Action = [
              "s3:GetObject",
              "s3:PutObject",
              "s3:DeleteObject"
            ]
            Resource = [
              "${module.s3_app_data_bucket.bucket_arn}/*", # Access to objects within the bucket
            ]
          },
          {
            Effect = "Allow"
            Action = [
              "s3:ListBucket"
            ]
            Resource = module.s3_app_data_bucket.bucket_arn # Access to the bucket itself
          },
        ]
      })
    },
  ]
}