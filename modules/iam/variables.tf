variable "project_name" {
  description = "Project name prefix."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID — used to scope IAM policy conditions."
  type        = string
}

variable "additional_admin_arns" {
  description = "IAM user/role ARNs to attach AdministratorAccess to."
  type        = list(string)
  default     = []
}
