output "ec2_role_arn" {
  description = "ARN of the EC2 IAM role."
  value       = aws_iam_role.ec2.arn
}

output "ec2_instance_profile_name" {
  description = "Name of the EC2 instance profile."
  value       = aws_iam_instance_profile.ec2.name
}

output "ec2_instance_profile_arn" {
  description = "ARN of the EC2 instance profile."
  value       = aws_iam_instance_profile.ec2.arn
}

output "eks_cluster_role_arn" {
  description = "ARN of the EKS cluster IAM role."
  value       = aws_iam_role.eks_cluster.arn
}

output "eks_node_role_arn" {
  description = "ARN of the EKS node group IAM role."
  value       = aws_iam_role.eks_node.arn
}

output "eks_admin_role_arn" {
  description = "ARN of the EKS admin IAM role."
  value       = aws_iam_role.eks_admin.arn
}

output "cicd_role_arn" {
  description = "ARN of the CI/CD deployment IAM role."
  value       = aws_iam_role.cicd.arn
}
