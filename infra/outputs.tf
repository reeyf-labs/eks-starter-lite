output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnets, for EKS nodes and pods."
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "Public subnets, for internet-facing load balancers."
  value       = module.vpc.public_subnets
}

output "nat_public_ips" {
  description = "Public IPs of the NAT gateway(s). Outbound traffic from the cluster comes from these."
  value       = module.vpc.nat_public_ips
}

output "cluster_name" {
  description = "Name the EKS cluster will use (added in the next step)."
  value       = local.cluster_name
}
