###############################################################################
# EC2 Instance Role
# Grants SSM access (no SSH keys needed) + read-only S3 for app config
###############################################################################

data "aws_iam_policy_document" "ec2_assume" {
  statement {
    sid     = "EC2AssumeRole"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2" {
  name               = "${var.project_name}-${var.environment}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
  description        = "Role assumed by EC2 instances in the ${var.environment} environment."

  tags = { Name = "${var.project_name}-${var.environment}-ec2-role" }
}

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "ec2_cloudwatch" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# Scoped S3 read policy — replace bucket name with your config bucket
data "aws_iam_policy_document" "ec2_s3_read" {
  statement {
    sid    = "ReadAppConfig"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:ListBucket",
    ]
    resources = [
      "arn:aws:s3:::${var.project_name}-${var.environment}-config",
      "arn:aws:s3:::${var.project_name}-${var.environment}-config/*",
    ]
  }
}

resource "aws_iam_policy" "ec2_s3_read" {
  name        = "${var.project_name}-${var.environment}-ec2-s3-read"
  description = "Allow EC2 instances to read app config from S3."
  policy      = data.aws_iam_policy_document.ec2_s3_read.json
}

resource "aws_iam_role_policy_attachment" "ec2_s3_read" {
  role       = aws_iam_role.ec2.name
  policy_arn = aws_iam_policy.ec2_s3_read.arn
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.project_name}-${var.environment}-ec2-profile"
  role = aws_iam_role.ec2.name
}

###############################################################################
# EKS Cluster Role
###############################################################################

data "aws_iam_policy_document" "eks_cluster_assume" {
  statement {
    sid     = "EKSClusterAssumeRole"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_cluster" {
  name               = "${var.project_name}-${var.environment}-eks-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.eks_cluster_assume.json
  description        = "Role assumed by the EKS control plane."

  tags = { Name = "${var.project_name}-${var.environment}-eks-cluster-role" }
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  role       = aws_iam_role.eks_cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy_attachment" "eks_vpc_resource_controller" {
  role       = aws_iam_role.eks_cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
}

###############################################################################
# EKS Node Group Role
###############################################################################

data "aws_iam_policy_document" "eks_node_assume" {
  statement {
    sid     = "EKSNodeAssumeRole"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_node" {
  name               = "${var.project_name}-${var.environment}-eks-node-role"
  assume_role_policy = data.aws_iam_policy_document.eks_node_assume.json
  description        = "Role assumed by EKS worker nodes."

  tags = { Name = "${var.project_name}-${var.environment}-eks-node-role" }
}

resource "aws_iam_role_policy_attachment" "eks_worker_node_policy" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "eks_ecr_read" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "eks_node_ssm" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

###############################################################################
# EKS Admin Role (for kubectl access via aws-auth / access entries)
###############################################################################

data "aws_iam_policy_document" "eks_admin_assume" {
  statement {
    sid     = "AssumeEKSAdmin"
    actions = ["sts:AssumeRole"]

    # Allow the current account's principals to assume this role
    principals {
      type        = "AWS"
      identifiers = concat(
        ["arn:aws:iam::${var.aws_account_id}:root"],
        var.additional_admin_arns
      )
    }
  }
}

resource "aws_iam_role" "eks_admin" {
  name               = "${var.project_name}-${var.environment}-eks-admin-role"
  assume_role_policy = data.aws_iam_policy_document.eks_admin_assume.json
  description        = "Role for EKS cluster administrators."

  tags = { Name = "${var.project_name}-${var.environment}-eks-admin-role" }
}

data "aws_iam_policy_document" "eks_admin_policy" {
  statement {
    sid    = "EKSFullAccess"
    effect = "Allow"
    actions = [
      "eks:*",
      "ec2:DescribeInstances",
      "ec2:DescribeRouteTables",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeSubnets",
      "ec2:DescribeVolumes",
      "ec2:DescribeVolumesModifications",
      "ec2:DescribeVpcs",
      "iam:ListRoles",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "eks_admin" {
  name        = "${var.project_name}-${var.environment}-eks-admin-policy"
  description = "Grants full EKS management access."
  policy      = data.aws_iam_policy_document.eks_admin_policy.json
}

resource "aws_iam_role_policy_attachment" "eks_admin" {
  role       = aws_iam_role.eks_admin.name
  policy_arn = aws_iam_policy.eks_admin.arn
}

###############################################################################
# CI/CD Deployment Role
# Assumed by GitHub Actions / GitLab CI / Jenkins to deploy infrastructure
###############################################################################

data "aws_iam_policy_document" "cicd_assume" {
  statement {
    sid     = "CICDAssumeRole"
    actions = ["sts:AssumeRole"]

    # Restrict to the same account; add OIDC principal for GitHub Actions here
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.aws_account_id}:root"]
    }

    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values   = ["${var.project_name}-${var.environment}-cicd"]
    }
  }
}

resource "aws_iam_role" "cicd" {
  name               = "${var.project_name}-${var.environment}-cicd-role"
  assume_role_policy = data.aws_iam_policy_document.cicd_assume.json
  description        = "Role assumed by CI/CD pipelines to deploy ${var.project_name}."

  tags = { Name = "${var.project_name}-${var.environment}-cicd-role" }
}

data "aws_iam_policy_document" "cicd_policy" {
  # Terraform state access
  statement {
    sid    = "TerraformStateAccess"
    effect = "Allow"
    actions = [
      "s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket",
    ]
    resources = [
      "arn:aws:s3:::${var.project_name}-terraform-state",
      "arn:aws:s3:::${var.project_name}-terraform-state/*",
    ]
  }

  statement {
    sid    = "TerraformStateLock"
    effect = "Allow"
    actions = [
      "dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:DeleteItem",
    ]
    resources = [
      "arn:aws:dynamodb:*:${var.aws_account_id}:table/terraform-state-lock",
    ]
  }

  # ECR push for container images
  statement {
    sid    = "ECRPush"
    effect = "Allow"
    actions = [
      "ecr:GetAuthorizationToken",
      "ecr:BatchCheckLayerAvailability",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:DescribeRepositories",
    ]
    resources = ["*"]
  }

  # EKS deploy
  statement {
    sid    = "EKSDeploy"
    effect = "Allow"
    actions = [
      "eks:DescribeCluster",
      "eks:ListClusters",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "cicd" {
  name        = "${var.project_name}-${var.environment}-cicd-policy"
  description = "Minimum permissions for CI/CD pipelines."
  policy      = data.aws_iam_policy_document.cicd_policy.json
}

resource "aws_iam_role_policy_attachment" "cicd" {
  role       = aws_iam_role.cicd.name
  policy_arn = aws_iam_policy.cicd.arn
}

###############################################################################
# Password Policy (account-level hardening)
###############################################################################

resource "aws_iam_account_password_policy" "strict" {
  minimum_password_length        = 14
  require_uppercase_characters   = true
  require_lowercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  max_password_age               = 90
  password_reuse_prevention      = 12
  hard_expiry                    = false
}
