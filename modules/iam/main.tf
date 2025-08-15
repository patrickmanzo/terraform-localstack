# Data source to fetch the current AWS Partition for ARN construction
data "aws_partition" "current" {}

# --------------------------------------------------------------------------------------
# Locals to flatten policy attachment data for for_each
# --------------------------------------------------------------------------------------
locals {
  # Convert var.irsa_roles list into a map keyed by role.name for easier lookup
  irsa_roles_map = { for role in var.irsa_roles : role.name => role }
  general_roles_map = { for role in var.general_iam_roles : role.name => role }


  # Flatten IRSA roles and their policies into a list of attachment objects
  irsa_policy_attachments = flatten([
    for role_name, role_data in aws_iam_role.irsa_role : [
      for policy_arn_item in local.irsa_roles_map[role_name].policies : {
        key        = "${role_name}-${replace(policy_arn_item, ":", "-")}"
        role_arn   = role_data.arn
        policy_arn = policy_arn_item
      }
    ]
  ])

  # Flatten general roles and their policies similarly
  general_policy_attachments = flatten([
    for role_name, role_data in aws_iam_role.general_role : [
      for policy_arn_item in local.general_roles_map[role_name].policies : {
        key        = "${role_name}-${replace(policy_arn_item, ":", "-")}"
        role_arn   = role_data.arn
        policy_arn = policy_arn_item
        role_name  = role_name
      }
    ]
  ])
}

# --------------------------------------------------------------------------------------
# 1. IAM Roles for Service Accounts (IRSA)
# --------------------------------------------------------------------------------------
resource "aws_iam_role" "irsa_role" {
  for_each = { for role in var.irsa_roles : role.name => role }

  name = "${var.name_prefix}-${each.value.name}-irsa-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.eks_cluster_oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.eks_cluster_oidc_issuer_url, "https://", "")}:sub" : "system:serviceaccount:${each.value.namespace}:${each.value.service_account_name}"
          }
        }
      }
    ]
  })

  description = "IAM Role for Kubernetes Service Account: ${each.value.namespace}/${each.value.service_account_name}"

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-${each.value.name}-irsa-role"
    # Tag required by AWS for EKS service accounts to associate role
    "eks.amazonaws.com/role-name" = "${var.name_prefix}-${each.value.name}-irsa-role"
  })
}

# --------------------------------------------------------------------------------------
# 2. Attach Policies to IRSA Roles
# --------------------------------------------------------------------------------------
resource "aws_iam_role_policy_attachment" "irsa_role_policy_attachment" {
  # Iterate over the flattened local list of attachments
  for_each   = { for attachment in local.irsa_policy_attachments : attachment.key => attachment }

  policy_arn = each.value.policy_arn
  role       = each.value.role_arn
}

# --------------------------------------------------------------------------------------
# 3. Custom IAM Policies
# --------------------------------------------------------------------------------------
resource "aws_iam_policy" "custom_policy" {
  for_each = { for policy in var.custom_iam_policies : policy.name => policy }

  name        = "${var.name_prefix}-${each.value.name}-policy"
  description = each.value.description
  policy      = each.value.policy_document_json # Policy document in JSON format

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-${each.value.name}-policy"
  })
}


# --------------------------------------------------------------------------------------
# 4. General IAM Roles (Non-IRSA, if needed, e.g., for CodeBuild, Lambda)
# --------------------------------------------------------------------------------------
resource "aws_iam_role" "general_role" {
  for_each = { for role in var.general_iam_roles : role.name => role }

  name               = "${var.name_prefix}-${each.value.name}-role"
  assume_role_policy = each.value.assume_role_policy_json # Assume role policy in JSON

  description = lookup(each.value, "description", null) # Optional description

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-${each.value.name}-role"
  })
}

# --------------------------------------------------------------------------------------
# Attach policies to general IAM roles
# --------------------------------------------------------------------------------------
resource "aws_iam_role_policy_attachment" "general_role_policy_attachment" {
  # Iterate over the flattened local list of attachments
  for_each   = { for attachment in local.general_policy_attachments : attachment.key => attachment }

  policy_arn = each.value.policy_arn
  role       = each.value.role_arn
}