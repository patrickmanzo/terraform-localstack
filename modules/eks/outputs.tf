
output "cluster_name" {
  description = "The name of the EKS cluster."
  value       = aws_eks_cluster.this.name
}

output "cluster_arn" {
  description = "The ARN of the EKS cluster."
  value       = aws_eks_cluster.this.arn
}

output "cluster_endpoint" {
  description = "The endpoint for the EKS cluster."
  value       = aws_eks_cluster.this.endpoint
}

output "kubeconfig_certificate_authority_data" {
  description = "The base64 encoded certificate data required to communicate with your cluster."
  value       = aws_eks_cluster.this.certificate_authority[0].data
}

output "cluster_oidc_issuer_url" {
  description = "The URL on the EKS cluster for the OpenID Connect identity provider."
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

output "cluster_oidc_provider_arn" {
  description = "The ARN of the IAM OIDC provider."
  value       = aws_iam_openid_connect_provider.this.arn
}

output "eks_node_group_role_arn" {
  description = "The ARN of the IAM role for the EKS worker nodes."
  value       = aws_iam_role.eks_node_group.arn
}

output "eks_control_plane_security_group_id" {
  description = "The ID of the security group for the EKS control plane."
  value       = aws_security_group.eks_control_plane_sg.id
}

output "eks_node_group_security_group_id" {
  description = "The ID of the security group for the E EKS node group."
  value       = aws_security_group.eks_node_group_sg.id
}