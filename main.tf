###############################################################################
# Data Sources
###############################################################################

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

###############################################################################
# Networking
###############################################################################

module "networking" {
  source = "./modules/networking"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  intra_subnet_cidrs   = var.intra_subnet_cidrs
  availability_zones   = slice(data.aws_availability_zones.available.names, 0, 2)
  eks_cluster_name     = "${var.project_name}-${var.environment}-eks"
}

###############################################################################
# IAM
###############################################################################

module "iam" {
  source = "./modules/iam"

  project_name          = var.project_name
  environment           = var.environment
  aws_account_id        = data.aws_caller_identity.current.account_id
  additional_admin_arns = var.additional_admin_arns
}

###############################################################################
# Compute (EC2 + ALB + ASG)
###############################################################################

module "compute" {
  source = "./modules/compute"

  project_name              = var.project_name
  environment               = var.environment
  vpc_id                    = module.networking.vpc_id
  public_subnet_ids         = module.networking.public_subnet_ids
  private_subnet_ids        = module.networking.private_subnet_ids
  instance_type             = var.instance_type
  asg_min_size              = var.asg_min_size
  asg_max_size              = var.asg_max_size
  asg_desired_capacity      = var.asg_desired_capacity
  ec2_instance_profile_name = module.iam.ec2_instance_profile_name
}

###############################################################################
# Database (RDS)
###############################################################################

module "database" {
  source = "./modules/database"

  project_name          = var.project_name
  environment           = var.environment
  vpc_id                = module.networking.vpc_id
  private_subnet_ids    = module.networking.private_subnet_ids
  ec2_security_group_id = module.compute.ec2_security_group_id
  db_name               = var.db_name
  db_username           = var.db_username
  db_password           = var.db_password
  db_instance_class     = var.db_instance_class
  db_engine             = var.db_engine
  db_multi_az           = var.db_multi_az
}

###############################################################################
# EKS
###############################################################################

module "eks" {
  source = "./modules/eks"

  project_name            = var.project_name
  environment             = var.environment
  vpc_id                  = module.networking.vpc_id
  private_subnet_ids      = module.networking.private_subnet_ids
  intra_subnet_ids        = module.networking.intra_subnet_ids
  eks_cluster_version     = var.eks_cluster_version
  eks_node_instance_types = var.eks_node_instance_types
  eks_node_min_size       = var.eks_node_min_size
  eks_node_max_size       = var.eks_node_max_size
  eks_node_desired_size   = var.eks_node_desired_size
  eks_node_disk_size      = var.eks_node_disk_size
  aws_account_id          = data.aws_caller_identity.current.account_id
  aws_region              = var.aws_region
  eks_admin_role_arn      = module.iam.eks_admin_role_arn
}
