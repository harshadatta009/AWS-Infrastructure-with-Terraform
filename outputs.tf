# ─────────────────────────────────────────────────────────────────────────────
# Networking
# ─────────────────────────────────────────────────────────────────────────────

output "vpc_id" {
  description = "ID of the provisioned VPC."
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.networking.private_subnet_ids
}

output "intra_subnet_ids" {
  description = "IDs of the intra (EKS control-plane) subnets."
  value       = module.networking.intra_subnet_ids
}

# ─────────────────────────────────────────────────────────────────────────────
# Compute
# ─────────────────────────────────────────────────────────────────────────────

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = module.compute.alb_dns_name
}

output "asg_name" {
  description = "Name of the Auto Scaling Group."
  value       = module.compute.asg_name
}

# ─────────────────────────────────────────────────────────────────────────────
# Database
# ─────────────────────────────────────────────────────────────────────────────

output "db_endpoint" {
  description = "RDS connection endpoint."
  value       = module.database.db_endpoint
  sensitive   = true
}

output "db_port" {
  description = "RDS port."
  value       = module.database.db_port
}

# ─────────────────────────────────────────────────────────────────────────────
# EKS
# ─────────────────────────────────────────────────────────────────────────────

output "eks_cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS API server endpoint."
  value       = module.eks.cluster_endpoint
  sensitive   = true
}

output "eks_cluster_version" {
  description = "Kubernetes version running on the EKS cluster."
  value       = module.eks.cluster_version
}

output "eks_node_group_role_arn" {
  description = "IAM role ARN used by EKS worker nodes."
  value       = module.eks.node_group_role_arn
}

output "eks_kubeconfig_command" {
  description = "AWS CLI command to update your local kubeconfig."
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}

# ─────────────────────────────────────────────────────────────────────────────
# IAM
# ─────────────────────────────────────────────────────────────────────────────

output "eks_admin_role_arn" {
  description = "ARN of the IAM role with EKS admin access."
  value       = module.iam.eks_admin_role_arn
}

output "ec2_instance_profile_name" {
  description = "Name of the EC2 IAM instance profile."
  value       = module.iam.ec2_instance_profile_name
}
