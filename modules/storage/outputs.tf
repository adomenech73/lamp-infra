output "bucket_name" {
  description = "S3 bucket name"
  value       = module.s3_bucket.s3_bucket_id
}

output "bucket_arn" {
  description = "S3 bucket ARN"
  value       = module.s3_bucket.s3_bucket_arn
}

output "bucket_domain_name" {
  description = "S3 bucket domain name"
  value       = module.s3_bucket.s3_bucket_bucket_domain_name
}

output "bucket_regional_domain_name" {
  description = "S3 bucket regional domain name"
  value       = module.s3_bucket.s3_bucket_bucket_regional_domain_name
}

output "bucket_id" {
  description = "S3 bucket ID"
  value       = module.s3_bucket.s3_bucket_id
}

output "bucket_hosted_zone_id" {
  description = "S3 bucket hosted zone ID"
  value       = module.s3_bucket.s3_bucket_hosted_zone_id
}

output "kms_key_arn" {
  description = "KMS key ARN used for encryption"
  value       = var.kms_key_id
}

output "versioning_status" {
  description = "S3 bucket versioning status"
  value       = module.s3_bucket.s3_bucket_versioning_enabled ? "Enabled" : "Disabled"
}

output "bucket_region" {
  description = "S3 bucket region"
  value       = module.s3_bucket.s3_bucket_region
}

output "website_endpoint" {
  description = "S3 bucket website endpoint"
  value       = module.s3_bucket.s3_bucket_website_endpoint
}

output "website_domain" {
  description = "S3 bucket website domain"
  value       = module.s3_bucket.s3_bucket_website_domain
}
