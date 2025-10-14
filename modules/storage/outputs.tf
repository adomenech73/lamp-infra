output "bucket_name" {
  description = "S3 bucket name"
  value       = aws_s3_bucket.documents.bucket
}

output "bucket_arn" {
  description = "S3 bucket ARN"
  value       = aws_s3_bucket.documents.arn
}

output "bucket_domain_name" {
  description = "S3 bucket domain name"
  value       = aws_s3_bucket.documents.bucket_domain_name
}

output "bucket_regional_domain_name" {
  description = "S3 bucket regional domain name"
  value       = aws_s3_bucket.documents.bucket_regional_domain_name
}

output "bucket_id" {
  description = "S3 bucket ID"
  value       = aws_s3_bucket.documents.id
}

output "kms_key_arn" {
  description = "KMS key ARN used for encryption"
  value       = var.kms_key_id
}

output "versioning_status" {
  description = "S3 bucket versioning status"
  value       = aws_s3_bucket_versioning.documents.versioning_configuration[0].status
}
