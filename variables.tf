# ─────────────────────────────────────────────────────────────────────────────
# Global
# ─────────────────────────────────────────────────────────────────────────────

variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short project identifier used as a prefix on every resource name."
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Deployment environment: dev | staging | prod."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

# ─────────────────────────────────────────────────────────────────────────────
# Networking
# ─────────────────────────────────────────────────────────────────────────────

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Two public subnet CIDRs (one per AZ)."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Two private subnet CIDRs for EC2/EKS nodes (one per AZ)."
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "intra_subnet_cidrs" {
  description = "Two intra (no-NAT) subnet CIDRs for EKS control-plane ENIs (one per AZ)."
  type        = list(string)
  default     = ["10.0.5.0/24", "10.0.6.0/24"]
}

# ─────────────────────────────────────────────────────────────────────────────
# Compute (EC2 / ASG)
# ─────────────────────────────────────────────────────────────────────────────

variable "instance_type" {
  description = "EC2 instance type for the Auto Scaling Group."
  type        = string
  default     = "t3.micro"
}

variable "asg_min_size" {
  description = "ASG minimum instance count."
  type        = number
  default     = 1
}

variable "asg_max_size" {
  description = "ASG maximum instance count."
  type        = number
  default     = 3
}

variable "asg_desired_capacity" {
  description = "ASG desired instance count."
  type        = number
  default     = 2
}

# ─────────────────────────────────────────────────────────────────────────────
# Database (RDS)
# ─────────────────────────────────────────────────────────────────────────────

variable "db_name" {
  description = "Initial database name."
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "RDS master username."
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "RDS master password (min 8 chars)."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 8
    error_message = "db_password must be at least 8 characters."
  }
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "db_engine" {
  description = "Database engine: postgres | mysql."
  type        = string
  default     = "postgres"

  validation {
    condition     = contains(["mysql", "postgres"], var.db_engine)
    error_message = "db_engine must be 'mysql' or 'postgres'."
  }
}

variable "db_multi_az" {
  description = "Enable RDS Multi-AZ. Set true for production."
  type        = bool
  default     = false
}

# ─────────────────────────────────────────────────────────────────────────────
# EKS
# ─────────────────────────────────────────────────────────────────────────────

variable "eks_cluster_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
  default     = "1.29"
}

variable "eks_node_instance_types" {
  description = "EC2 instance types for EKS managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "eks_node_min_size" {
  description = "EKS node group minimum size."
  type        = number
  default     = 1
}

variable "eks_node_max_size" {
  description = "EKS node group maximum size."
  type        = number
  default     = 5
}

variable "eks_node_desired_size" {
  description = "EKS node group desired size."
  type        = number
  default     = 2
}

variable "eks_node_disk_size" {
  description = "EKS node root volume size in GiB."
  type        = number
  default     = 50
}

# ─────────────────────────────────────────────────────────────────────────────
# IAM
# ─────────────────────────────────────────────────────────────────────────────

variable "additional_admin_arns" {
  description = "List of IAM user/role ARNs to grant AdministratorAccess."
  type        = list(string)
  default     = []
}
