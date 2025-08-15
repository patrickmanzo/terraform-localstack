
output "irsa_role_arns" {
  description = "A map of ARNs of the created IAM Roles for Service Accounts (IRSA), keyed by the role name."
  value       = { for k, v in aws_iam_role.irsa_role : k => v.arn }
}

output "custom_policy_arns" {
  description = "A map of ARNs of the created custom IAM policies, keyed by the policy name."
  value       = { for k, v in aws_iam_policy.custom_policy : k => v.arn }
}

output "general_role_arns" {
  description = "A map of ARNs of the created general-purpose IAM roles, keyed by the role name."
  value       = { for k, v in aws_iam_role.general_role : k => v.arn }
}