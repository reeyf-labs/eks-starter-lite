# Network for the EKS cluster.
#
# Layout (default 10.0.0.0/16, 3 AZs):
#   private subnets: 10.0.0.0/19, 10.0.32.0/19, 10.0.64.0/19   (nodes and pods, ~8k IPs each)
#   public subnets:  10.0.96.0/24, 10.0.97.0/24, 10.0.98.0/24  (load balancers and NAT only)
#
# Private subnets are large on purpose: with the default VPC CNI every pod takes a VPC IP.

data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

locals {
  name         = "${var.project}-${var.environment}"
  cluster_name = local.name
  azs          = slice(data.aws_availability_zones.available.names, 0, var.az_count)

  private_subnets = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 3, i)]
  public_subnets  = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, 96 + i)]
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = local.name
  cidr = var.vpc_cidr
  azs  = local.azs

  private_subnets = local.private_subnets
  public_subnets  = local.public_subnets

  # Cost: one NAT gateway in dev, one per AZ in prod (see var.single_nat_gateway).
  enable_nat_gateway     = true
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = !var.single_nat_gateway

  enable_dns_hostnames = true
  enable_dns_support   = true

  # Nothing launched in a public subnet gets a public IP unless asked.
  # Public IPv4 addresses cost $0.005/hour each.
  map_public_ip_on_launch = false

  # Tags the AWS Load Balancer Controller uses to find subnets.
  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = 1
    # Lets Karpenter find subnets for new nodes.
    "karpenter.sh/discovery" = local.cluster_name
  }
}

# S3 gateway endpoint: free, and keeps S3 traffic (including ECR image layers)
# off the NAT gateway, which charges $0.045 per GB.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = module.vpc.vpc_id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = module.vpc.private_route_table_ids

  tags = {
    Name = "${local.name}-s3"
  }
}
