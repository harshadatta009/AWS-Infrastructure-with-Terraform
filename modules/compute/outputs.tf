output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer."
  value       = aws_lb.main.dns_name
}

output "alb_arn" {
  description = "The ARN of the Application Load Balancer."
  value       = aws_lb.main.arn
}

output "alb_zone_id" {
  description = "The canonical hosted zone ID of the ALB (for Route 53 alias records)."
  value       = aws_lb.main.zone_id
}

output "ec2_security_group_id" {
  description = "The ID of the EC2 instances security group. Used by the database module to allow inbound DB traffic."
  value       = aws_security_group.ec2.id
}

output "alb_security_group_id" {
  description = "The ID of the ALB security group."
  value       = aws_security_group.alb.id
}

output "target_group_arn" {
  description = "The ARN of the ALB Target Group."
  value       = aws_lb_target_group.app.arn
}

output "asg_name" {
  description = "The name of the Auto Scaling Group."
  value       = aws_autoscaling_group.app.name
}

output "launch_template_id" {
  description = "The ID of the EC2 Launch Template."
  value       = aws_launch_template.app.id
}
