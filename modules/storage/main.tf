module "s3_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "~> 3.0"

  bucket = "${var.environment}-lamp-documents-${random_id.bucket_suffix.hex}"

  # Security
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  # Versioning
  versioning = {
    enabled = var.enable_versioning
  }

  # Server-side encryption
  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        kms_master_key_id = var.kms_key_id
        sse_algorithm     = "aws:kms"
      }
    }
  }

  # Lifecycle rules
  lifecycle_rule = [
    {
      id                                     = "backup-rotation"
      enabled                                = true
      abort_incomplete_multipart_upload_days = 7

      transition = [
        {
          days          = var.transition_to_ia_days
          storage_class = "STANDARD_IA"
        },
        {
          days          = var.transition_to_glacier_days
          storage_class = "GLACIER"
        }
      ]

      noncurrent_version_transition = [
        {
          days          = var.transition_to_ia_days
          storage_class = "STANDARD_IA"
        },
        {
          days          = var.transition_to_glacier_days
          storage_class = "GLACIER"
        }
      ]
    }
  ]

  tags = var.common_tags
}

resource "random_id" "bucket_suffix" {
  byte_length = 8
}
