variable "project_name" {
  description = "The project name, used as a prefix for resource naming."
  type        = string
}

variable "environment" {
  description = "The deployment environment."
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC to deploy the database into."
  type        = string
}

variable "private_subnet_ids" {
  description = "A list of private subnet IDs for the DB Subnet Group."
  type        = list(string)
}

variable "ec2_security_group_id" {
  description = "The security group ID of the EC2 instances. Only this SG will be allowed to connect to the DB."
  type        = string
}

variable "db_name" {
  description = "The name of the initial database to create."
  type        = string
}

variable "db_username" {
  description = "The master username for the RDS instance."
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "The master password for the RDS instance."
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "The RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "db_engine" {
  description = "The database engine to use. Must be 'mysql' or 'postgres'."
  type        = string
  default     = "postgres"

  validation {
    condition     = contains(["mysql", "postgres"], var.db_engine)
    error_message = "db_engine must be either 'mysql' or 'postgres'."
  }
}

variable "db_multi_az" {
  description = "Enable Multi-AZ deployment for high availability. Recommended true for production."
  type        = bool
  default     = false
}

variable "db_allocated_storage" {
  description = "The allocated storage size in gigabytes."
  type        = number
  default     = 20
}

variable "db_backup_retention_period" {
  description = "The number of days to retain automated backups. Set to 0 to disable."
  type        = number
  default     = 7
}
