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
