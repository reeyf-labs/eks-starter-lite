# EKS cluster with a small Graviton (Arm) managed node group.
#
# Cost-aware defaults for dev:
#   - Control plane: $0.10/hour (~$73/month). Stay on a supported version to avoid
#     extended support at $0.60/hour.
#   - Nodes: 2 x t4g.medium Graviton, cheaper than the x86 equivalent.
#   - Nodes reach the API over the PRIVATE endpoint, so that traffic never pays NAT data charges.
#   - Public endpoint stays on for kubectl from your laptop, but only for the CIDRs in var.admin_cidrs.
#   - No customer-managed KMS key ($1/month each): EKS already encrypts Kubernetes
#     secrets with an AWS-owned key by default.
#   - Control plane logs off by default (CloudWatch charges per GB). Turn on with enable_control_plane_logs.

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = local.cluster_name
  kubernetes_version = var.kubernetes_version

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # API access
  endpoint_private_access      = true
  endpoint_public_access       = true
  endpoint_public_access_cidrs = var.admin_cidrs

  # Gives whoever runs `terraform apply` cluster-admin, so kubectl works straight away.
  enable_cluster_creator_admin_permissions = true

  # Encryption: use EKS's default AWS-owned key instead of a paid KMS key.
  create_kms_key    = false
  encryption_config = null

  # Logging
  enabled_log_types                      = var.enable_control_plane_logs ? ["api", "audit", "authenticator"] : []
  create_cloudwatch_log_group            = var.enable_control_plane_logs
  cloudwatch_log_group_retention_in_days = 14

  addons = {
    vpc-cni = {
      before_compute = true
    }
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy = {}
    coredns    = {}
  }

  eks_managed_node_groups = {
    default = {
      ami_type       = "AL2023_ARM_64_STANDARD"
      instance_types = var.node_instance_types
      capacity_type  = "ON_DEMAND"

      min_size     = var.node_min_size
      desired_size = var.node_desired_size
      max_size     = var.node_max_size

      labels = {
        role = "general"
      }
    }
  }
}
