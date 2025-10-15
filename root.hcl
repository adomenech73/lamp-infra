# root.hcl - Root configuration with LocalStack support
locals {
  # Extract common variables from environment
  account_id = get_env("AWS_ACCOUNT_ID", "000000000000")
  aws_region = get_env("AWS_DEFAULT_REGION", "us-east-1")
  environment = get_env("TF_VAR_environment", "test")
  use_localstack = get_env("TF_VAR_use_localstack", "false") == "true"
  localstack_endpoint = "http://localstack:4566"
}

# Configure remote state management
remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket = "terraform-state-${local.account_id}"
    key    = "${path_relative_to_include()}/terraform.tfstate"
    region = local.aws_region
    encrypt = true
    dynamodb_table = "terraform-locks"
    skip_credentials_validation = local.use_localstack
    skip_metadata_api_check     = local.use_localstack
    skip_region_validation      = local.use_localstack
    force_path_style            = local.use_localstack

    endpoints = local.use_localstack ? {
      s3       = local.localstack_endpoint
      dynamodb = local.localstack_endpoint
      kms      = local.localstack_endpoint
      ec2      = local.localstack_endpoint
      rds      = local.localstack_endpoint
      elbv2    = local.localstack_endpoint
      iam      = local.localstack_endpoint
      sts      = local.localstack_endpoint
      cloudformation = local.localstack_endpoint
    } : {}
  }
}

# Generate provider configuration WITHOUT any variable declarations
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  %{if local.use_localstack}
  endpoints {
    s3              = "http://localstack:4566"
    dynamodb        = "http://localstack:4566"
    kms             = "http://localstack:4566"
    ec2             = "http://localstack:4566"
    rds             = "http://localstack:4566"
    elbv2           = "http://localstack:4566"
    iam             = "http://localstack:4566"
    sts             = "http://localstack:4566"
    cloudformation  = "http://localstack:4566"
    backup          = "http://localstack:4566"
    secretsmanager  = "http://localstack:4566"
    ssm             = "http://localstack:4566"
  }
  %{endif}

  skip_credentials_validation = ${local.use_localstack}
  skip_metadata_api_check     = ${local.use_localstack}
  skip_requesting_account_id  = ${local.use_localstack}

  %{if local.use_localstack}
  s3_use_path_style = true
  %{endif}
}
EOF
}

# Common inputs for all modules
inputs = {
  aws_region      = local.aws_region
  use_localstack  = local.use_localstack
  account_id      = local.account_id
  common_tags     = {
    ManagedBy   = "terragrunt"
    Repository  = "github.com/your-org/lamp-infrastructure"
    Environment = local.environment
  }
}
