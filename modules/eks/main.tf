# Data source to fetch the current AWS Partition for ARN construction
data "aws_partition" "current" {}

# Data source to get the latest EKS-optimized AMI for the specified Kubernetes version
# and AMI type (e.g., AL2023_x86_64, BOTTLEROCKET_x86_64)
# We'll use this in the launch template if a specific AMI is not provided
data "aws_ami" "eks_optimized" {
  count = var.node_group_ami_id == null ? 1 : 0

  most_recent = true
  owners      = ["amazon"]

  filter {
    name = "name"
    values = [
      var.node_group_ami_type == "AL2_x86_64" ? "amazon-eks-node-${var.kubernetes_version}-v*" :
      var.node_group_ami_type == "AL2023_x86_64_STANDARD" ? "amazon-eks-node-${var.kubernetes_version}-*x86_64-AmazonLinux2023*" : # <--- Ensure this filter aligns
      var.node_group_ami_type == "BOTTLEROCKET_x86_64" ? "bottlerocket-aws-eks-${var.kubernetes_version}-x86_64*" :
      "invalid-ami-type-filter"
    ]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"] # Or "arm64" if using Graviton
  }

  # Add another filter to avoid GPU AMIs if not intended
  filter {
    name   = "description"
    values = ["*EKS*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# --------------------------------------------------------------------------------------
# 1. IAM Role for EKS Cluster Control Plane
# --------------------------------------------------------------------------------------
resource "aws_iam_role" "eks_cluster" {
  name = "${var.name_prefix}-eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = var.common_tags
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster.name
}

resource "aws_iam_role_policy_attachment" "eks_vpc_resource_controller_policy" {
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSVPCResourceController"
  role       = aws_iam_role.eks_cluster.name
}

# --------------------------------------------------------------------------------------
# 2. EKS Cluster
# --------------------------------------------------------------------------------------
resource "aws_eks_cluster" "this" {
  name     = "${var.name_prefix}-cluster"
  role_arn = aws_iam_role.eks_cluster.arn
  version  = var.kubernetes_version

  vpc_config {
    subnet_ids = var.private_subnet_ids
    # This remains, as the cluster depends on the existence of the SG ID
    security_group_ids = [aws_security_group.eks_control_plane_sg.id]

    endpoint_private_access = true
    endpoint_public_access  = var.enable_public_endpoint_access
  }

  enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-cluster"
  })

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy,
    aws_iam_role_policy_attachment.eks_vpc_resource_controller_policy,
  ]
}

# --------------------------------------------------------------------------------------
# Security Group for EKS Control Plane (Definition - NO RULES HERE NOW)
# --------------------------------------------------------------------------------------
resource "aws_security_group" "eks_control_plane_sg" {
  name_prefix = "${var.name_prefix}-eks-cp-sg-"
  vpc_id      = var.vpc_id
  description = "Security group for EKS control plane network interfaces"

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-eks-control-plane-sg"
  })
}

# --------------------------------------------------------------------------------------
# Security Group Rules for EKS Control Plane
# --------------------------------------------------------------------------------------
resource "aws_security_group_rule" "eks_cp_ingress_node_kubelet" {
  type                     = "ingress"
  from_port                = 10250
  to_port                  = 10250
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_control_plane_sg.id
  source_security_group_id = aws_security_group.eks_node_group_sg.id # Reference other SG ID
  description              = "Allow Kubelet from worker nodes"
}

resource "aws_security_group_rule" "eks_cp_ingress_api_vpc" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_control_plane_sg.id
  cidr_blocks              = [var.vpc_cidr_block]
  description              = "Allow Kubernetes API access from within VPC"
}

resource "aws_security_group_rule" "eks_cp_egress_all" {
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.eks_control_plane_sg.id
  cidr_blocks              = ["0.0.0.0/0"]
  description              = "Allow all outbound traffic from Control Plane"
}

# --------------------------------------------------------------------------------------
# 3. IAM Role for EKS Worker Nodes
# --------------------------------------------------------------------------------------
resource "aws_iam_role" "eks_node_group" {
  name = "${var.name_prefix}-eks-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = var.common_tags
}

resource "aws_iam_role_policy_attachment" "eks_worker_node_policy" {
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.eks_node_group.name
}

resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.eks_node_group.name
}

resource "aws_iam_role_policy_attachment" "ecr_read_only_policy" {
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.eks_node_group.name
}

# --------------------------------------------------------------------------------------
# 4. Launch Template for Managed Node Groups (for IMDSv2, EBS customization)
# --------------------------------------------------------------------------------------
resource "aws_launch_template" "eks_node_template" {
  name_prefix = "${var.name_prefix}-eks-node-lt-"

  image_id      = var.node_group_ami_id != null ? var.node_group_ami_id : (var.node_group_ami_type == "BOTTLEROCKET_x86_64" ? "" : data.aws_ami.eks_optimized[0].id)
  instance_type = var.node_group_instance_types[0] # Use the first type if multiple are provided

  # Ensure IMDSv2 is enforced
  metadata_options {
    http_endpoint          = "enabled"
    http_tokens            = "required" # Forces IMDSv2
    http_put_response_hop_limit = 2     # Recommended for pods to access IMDSv2 through the node
  }

  # Root EBS volume customization
  block_device_mappings {
    device_name = "/dev/xvda" # For AL2/AL2023. May vary for Bottlerocket or Windows
    ebs {
      volume_size = var.node_group_disk_size
      volume_type = "gp3" # gp3 is generally recommended for cost/performance
      encrypted   = true  # Always encrypt EBS volumes
    }
  }

  # Associate with the Node Group IAM Role
  iam_instance_profile {
    arn = aws_iam_instance_profile.eks_node_instance_profile.arn
  }

  # Key pair for SSH access (optional, if you enable SSH for troubleshooting)
  key_name = var.ssh_key_name

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-eks-node-lt"
  })
}

# Instance Profile for the EKS Node Group IAM Role
resource "aws_iam_instance_profile" "eks_node_instance_profile" {
  name = "${var.name_prefix}-eks-node-profile"
  role = aws_iam_role.eks_node_group.name

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-eks-node-profile"
  })
}

# --------------------------------------------------------------------------------------
# Security Group for EKS Node Group
# --------------------------------------------------------------------------------------
resource "aws_security_group" "eks_node_group_sg" {
  name_prefix = "${var.name_prefix}-eks-node-sg-"
  vpc_id      = var.vpc_id
  description = "Security group for EKS worker nodes"

  # This tag is crucial for some Kubernetes components.
  # Terraform can evaluate aws_eks_cluster.this.name even if the cluster itself is not yet "created"
  # in the physical sense, as long as its definition is stable.
  tags = merge(var.common_tags, {
    Name                                    = "${var.name_prefix}-eks-node-sg"
    "kubernetes.io/cluster/${aws_eks_cluster.this.name}" = "owned"
  })
}

# --------------------------------------------------------------------------------------
# Security Group Rules for EKS Node Group
# --------------------------------------------------------------------------------------
resource "aws_security_group_rule" "eks_node_ingress_cp_9443" {
  type                     = "ingress"
  from_port                = 9443
  to_port                  = 9443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_node_group_sg.id
  source_security_group_id = aws_security_group.eks_control_plane_sg.id # Reference other SG ID
  description              = "Allow control plane to Node port 9443"
}

resource "aws_security_group_rule" "eks_node_ingress_cp_443" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_node_group_sg.id
  source_security_group_id = aws_security_group.eks_control_plane_sg.id # Reference other SG ID
  description              = "Allow control plane to Node port 443"
}

resource "aws_security_group_rule" "eks_node_ingress_self_all" {
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.eks_node_group_sg.id
  self                     = true
  description              = "Allow all traffic within the node group"
}

resource "aws_security_group_rule" "eks_node_ingress_ssh" {
  type                     = "ingress"
  from_port                = 22
  to_port                  = 22
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_node_group_sg.id
  cidr_blocks              = ["10.120.0.0/16"] # WARNING: RESTRICT THIS FOR PROD!
  description              = "Allow SSH (DEBUG: RESTRICT THIS!)"
}

resource "aws_security_group_rule" "eks_node_egress_all" {
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.eks_node_group_sg.id
  cidr_blocks              = ["0.0.0.0/0"]
  description              = "Allow all outbound traffic from Worker Nodes"
}

# --------------------------------------------------------------------------------------
# 5. EKS Managed Node Group
# --------------------------------------------------------------------------------------
resource "aws_eks_node_group" "this" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "${var.name_prefix}-nodegroup"
  node_role_arn   = aws_iam_role.eks_node_group.arn
  subnet_ids      = var.private_subnet_ids # Deploy nodes in private subnets

  scaling_config {
    desired_size = var.node_group_desired_size
    min_size     = var.node_group_min_size
    max_size     = var.node_group_max_size
  }

  # Associate with the custom Launch Template for IMDSv2 and other settings
  launch_template {
    id      = aws_launch_template.eks_node_template.id
    version = aws_launch_template.eks_node_template.latest_version
  }

  # Use the specified AMI Type (AL2, AL2023, BOTTLEROCKET)
  ami_type = var.node_group_ami_type

  # Update strategy (useful for production upgrades)
  update_config {
    max_unavailable = 1 # Allow one node to be unavailable during update
  }

  # Remote access (SSH) settings for node group. Best practice is to disable direct SSH and use SSM.
  remote_access {
    ec2_ssh_key = var.ssh_key_name # Only if you need SSH
    # source_security_group_ids = [] # Restrict SSH source if enabled
  }

  # This tag is crucial for the Cluster Autoscaler to discover and scale this node group
  tags = merge(var.common_tags, {
    Name                                    = "${var.name_prefix}-nodegroup"
    "kubernetes.io/cluster/${aws_eks_cluster.this.name}" = "owned"
    "eks:cluster-name"                      = aws_eks_cluster.this.name
  })

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.ecr_read_only_policy,
    aws_eks_cluster.this,
  ]
}

# --------------------------------------------------------------------------------------
# 6. EKS Add-ons (Managed by EKS)
# --------------------------------------------------------------------------------------
# Note: EKS typically installs default versions of these.
# Using aws_eks_addon ensures they are managed by EKS and can be updated via EKS API.

resource "aws_eks_addon" "vpc_cni" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "vpc-cni"
  # Replace resolve_conflicts
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
  # version = "v1.XX.X-eksbuild.Y" # Optional: pin to a specific version

  tags = var.common_tags
}

resource "aws_eks_addon" "coredns" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "coredns"
  # Replace resolve_conflicts
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
  # version = "v1.XX.X-eksbuild.Y" # Optional: pin to a specific version

  tags = var.common_tags
}

resource "aws_eks_addon" "kube_proxy" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "kube-proxy"
  # Replace resolve_conflicts
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
  # version = "v1.XX.X-eksbuild.Y" # Optional: pin to a specific version

  tags = var.common_tags
}

resource "aws_eks_addon" "ebs_csi_driver" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "aws-ebs-csi-driver"
  # Replace resolve_conflicts
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
  # version = "v1.XX.X-eksbuild.Y" # Optional: pin to a specific version

  tags = var.common_tags
}

resource "aws_eks_addon" "cloudwatch" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "aws-cloudwatch"
  # Replace resolve_conflicts
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
  # version = "v1.XX.X-eksbuild.Y" # Optional: pin to a specific version

  tags = var.common_tags
}

# --------------------------------------------------------------------------------------
# 7. IAM OIDC Provider for IRSA (IAM Roles for Service Accounts)
# --------------------------------------------------------------------------------------
# This allows Kubernetes service accounts to assume AWS IAM roles directly,
# enabling fine-grained, secure permissions for your pods.

resource "aws_iam_openid_connect_provider" "this" {
  client_id_list  = ["sts.amazonaws.com"]
  # Use the thumbprint from the tls_certificate data source
  thumbprint_list = [data.tls_certificate.eks_cluster_oidc.certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.this.identity[0].oidc[0].issuer

  tags = var.common_tags

  depends_on = [aws_eks_cluster.this] # Ensure cluster is created before OIDC provider
}

# Data source to get the thumbprint for the OIDC provider
# This is usually a static value for the specific public CA that signs the OIDC issuer URL
# For localstack, this may not be available or might need special handling.
# For real AWS, it's typically fetched dynamically or is well-known.

# Data source to get the thumbprint for the OIDC provider
# This is derived from the EKS cluster's OIDC issuer URL.
data "tls_certificate" "eks_cluster_oidc" {
  url = aws_eks_cluster.this.identity[0].oidc[0].issuer
}