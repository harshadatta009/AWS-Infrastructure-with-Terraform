output "state_bucket_name" {
  description = "Name of the S3 bucket for Terraform state. Copy this into providers.tf backend block."
  value       = aws_s3_bucket.state.bucket
}

output "state_bucket_arn" {
  description = "ARN of the Terraform state S3 bucket."
  value       = aws_s3_bucket.state.arn
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB state lock table."
  value       = aws_dynamodb_table.state_lock.name
}

output "next_steps" {
  description = "Instructions for wiring the backend into your root module."
  value       = <<-EOT
    Bootstrap complete. Update providers.tf with:

      backend "s3" {
        bucket         = "${aws_s3_bucket.state.bucket}"
        key            = "infra/terraform.tfstate"
        region         = "${var.aws_region}"
        encrypt        = true
        dynamodb_table = "${aws_dynamodb_table.state_lock.name}"
      }

    Then run: terraform init -reconfigure
  EOT
}
