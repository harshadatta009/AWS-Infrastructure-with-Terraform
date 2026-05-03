variable "aws_region" {
  description = "AWS region for the state backend resources."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name — used to name the S3 bucket and DynamoDB table."
  type        = string
  default     = "myapp"
}

variable "aws_account_id" {
  description = "AWS account ID — appended to bucket names for global uniqueness."
  type        = string
}
