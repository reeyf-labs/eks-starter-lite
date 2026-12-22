variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "eu-west-2"
}

variable "project" {
  description = "Short project name, used in resource names and tags."
  type        = string
  default     = "eks-starter"
}

variable "environment" {
  description = "Environment name, e.g. dev or prod."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC. A /16 leaves plenty of room for pods."
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of availability zones to spread subnets across (EKS needs at least 2)."
  type        = number
  default     = 3

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "Use 2 or 3 availability zones."
  }
}

variable "single_nat_gateway" {
  description = <<-EOT
    true: one NAT gateway shared by all AZs (about $33/month plus data). Good for dev.
    false: one NAT gateway per AZ (about $33/month each). Survives an AZ outage; use for prod.
  EOT
  type        = bool
  default     = true
}

# ---------- EKS ----------

variable "kubernetes_version" {
  description = <<-EOT
    Kubernetes version, e.g. "1.34". Pin it so upgrades happen when you choose.
    Find EKS's current default with:
      aws eks describe-cluster-versions --default-only --query 'clusterVersions[0].clusterVersion' --output text
    null lets EKS pick its default at creation time.
  EOT
  type        = string
  default     = null
}

variable "admin_cidrs" {
  description = <<-EOT
    IP ranges allowed to reach the public Kubernetes API (for kubectl from your laptop).
    Use your own IP as a /32, e.g. ["203.0.113.10/32"]. Find it with: curl -s https://checkip.amazonaws.com
  EOT
  type        = list(string)

  validation {
    condition     = length(var.admin_cidrs) > 0 && alltrue([for c in var.admin_cidrs : can(cidrhost(c, 0))])
    error_message = "Give at least one valid CIDR, e.g. [\"203.0.113.10/32\"]."
  }
}

variable "node_instance_types" {
  description = "Instance types for the node group. Must be Arm (Graviton) to match the AL2023 ARM AMI."
  type        = list(string)
  default     = ["t4g.medium"]
}

variable "node_min_size" {
  description = "Minimum number of nodes."
  type        = number
  default     = 1
}

variable "node_desired_size" {
  description = "Number of nodes to start with."
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Maximum number of nodes."
  type        = number
  default     = 3
}

variable "enable_control_plane_logs" {
  description = "Send API, audit and authenticator logs to CloudWatch (charged per GB). Recommended for prod."
  type        = bool
  default     = false
}
