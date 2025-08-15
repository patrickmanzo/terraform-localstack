# envs/prod/main.tf

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0" # Always pin your provider versions!
    }
  }

  backend "s3" {
    bucket         = "your-company-terraform-state-prod" # Replace with your actual S3 bucket
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "your-company-terraform-locks-prod" # Create this DynamoDB table for state locking
  }
}

provider "aws" {
  region = var.region
  # No access_key/secret_key. Rely on environment variables, IAM roles, or AWS CLI configuration.
}

# Load global configurations
locals {
  # These values will likely come from `globals/locals.tf` or specific `envs/prod/locals.tf`
  # For prod, you might have specific project names and environments
  project     = var.project
  environment = var.environment
  name_prefix = "${local.project}-${local.environment}"

  common_tags = {
    Project     = local.project
    Environment = local.environment
    ManagedBy   = "Terraform"
    CreatedBy   = "DevOpsTeam"
    CostCenter  = "PROD-APP-XYZ" # Example for production specific tags
    Owner       = "ApplicationTeam"
  }
}

module "vpc" {
  source              = "../../modules/vpc"
  environment         = local.environment
  project             = local.project
  name_prefix         = local.name_prefix
  vpc_cidr_block      = var.vpc_cidr_block
  public_subnet_cidrs = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  common_tags         = local.common_tags
}

module "ec2" {
  source                  = "../../modules/ec2"
  ami_id                  = var.ami_id # Consider providing a specific production-hardened AMI
  instance_name           = "${local.name_prefix}-web-server-01" # More specific naming for prod instances
  instance_type           = "t3.medium" # Production appropriate instance type
  subnet_id               = module.vpc.private_subnet_ids[0] # Typically private for prod apps
  key_name                = var.key_name
  environment             = local.environment
  vpc_id                  = module.vpc.vpc_id
  name_prefix             = local.name_prefix
  common_tags             = local.common_tags
  associate_public_ip_address = false # Production instances usually don't have public IPs
  additional_security_group_ids = [] # Add any additional SGs for specific applications
}