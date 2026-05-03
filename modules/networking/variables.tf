variable "project_name" {
  description = "Project name prefix for all resource names."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Two public subnet CIDRs (one per AZ)."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly 2 public subnet CIDRs required."
  }
}

variable "private_subnet_cidrs" {
  description = "Two private subnet CIDRs for EC2/EKS nodes (one per AZ)."
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_cidrs) == 2
    error_message = "Exactly 2 private subnet CIDRs required."
  }
}

variable "intra_subnet_cidrs" {
  description = "Two intra subnet CIDRs for EKS control-plane ENIs (no NAT route)."
  type        = list(string)

  validation {
    condition     = length(var.intra_subnet_cidrs) == 2
    error_message = "Exactly 2 intra subnet CIDRs required."
  }
}

variable "availability_zones" {
  description = "Two AZ names to spread subnets across."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 2
    error_message = "Exactly 2 Availability Zones required."
  }
}

variable "eks_cluster_name" {
  description = "EKS cluster name — used to tag subnets for load-balancer discovery."
  type        = string
}
