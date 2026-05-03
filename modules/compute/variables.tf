variable "project_name" {
  description = "The project name, used as a prefix for resource naming."
  type        = string
}

variable "environment" {
  description = "The deployment environment."
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC to deploy resources into."
  type        = string
}

variable "public_subnet_ids" {
  description = "A list of public subnet IDs for the Application Load Balancer."
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "A list of private subnet IDs for the EC2 instances in the ASG."
  type        = list(string)
}

variable "instance_type" {
  description = "The EC2 instance type for the Launch Template."
  type        = string
  default     = "t3.micro"
}

variable "asg_min_size" {
  description = "Minimum number of instances in the Auto Scaling Group."
  type        = number
  default     = 1
}

variable "asg_max_size" {
  description = "Maximum number of instances in the Auto Scaling Group."
  type        = number
  default     = 3
}

variable "ec2_instance_profile_name" {
  description = "Name of the IAM instance profile to attach to EC2 instances (created by the IAM module)."
  type        = string
}

variable "asg_desired_capacity" {
  description = "Desired number of instances in the Auto Scaling Group."
  type        = number
  default     = 2
}
