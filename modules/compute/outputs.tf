output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.alb.lb_dns_name
}

output "alb_zone_id" {
  description = "ALB zone ID"
  value       = module.alb.lb_zone_id
}

output "alb_arn" {
  description = "ALB ARN"
  value       = module.alb.lb_arn
}

output "alb_arn_suffix" {
  description = "ALB ARN suffix"
  value       = module.alb.lb_arn_suffix
}

output "target_group_arn" {
  description = "Target group ARN"
  value       = module.alb.target_group_arns[0]
}

output "target_group_arn_suffix" {
  description = "Target group ARN suffix"
  value       = module.alb.target_group_arn_suffixes[0]
}

output "target_group_name" {
  description = "Target group name"
  value       = module.alb.target_group_names[0]
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.asg.autoscaling_group_name
}

output "asg_arn" {
  description = "Auto Scaling Group ARN"
  value       = module.asg.autoscaling_group_arn
}

output "asg_id" {
  description = "Auto Scaling Group ID"
  value       = module.asg.autoscaling_group_id
}

output "launch_template_id" {
  description = "Launch Template ID"
  value       = module.asg.launch_template_id
}

output "launch_template_arn" {
  description = "Launch Template ARN"
  value       = module.asg.launch_template_arn
}

output "launch_template_latest_version" {
  description = "Launch Template latest version"
  value       = module.asg.launch_template_latest_version
}

output "instance_security_group_id" {
  description = "Instance security group ID"
  value       = var.web_security_group_id
}

output "alb_https_listener_arns" {
  description = "ALB HTTPS listener ARNs"
  value       = module.alb.https_listener_arns
}

output "alb_http_listener_arns" {
  description = "ALB HTTP listener ARNs"
  value       = module.alb.http_tcp_listener_arns
}

output "asg_min_size" {
  description = "Auto Scaling Group minimum size"
  value       = module.asg.autoscaling_group_min_size
}

output "asg_max_size" {
  description = "Auto Scaling Group maximum size"
  value       = module.asg.autoscaling_group_max_size
}

output "asg_desired_capacity" {
  description = "Auto Scaling Group desired capacity"
  value       = module.asg.autoscaling_group_desired_capacity
}
