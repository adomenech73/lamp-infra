# root.hcl - Root configuration for LocalStack with proper plugin settings
locals {
  # Extract common variables from environment
  account_id = get_env("AWS_ACCOUNT_ID", "000000000000")
  aws_region = get_env("AWS_DEFAULT_REGION", "us-east-1")
  environment = get_env("TF_VAR_environment", "local")

  # Determine if we're using LocalStack based on environment
  use_localstack = local.environment == "local" ? true : get_env("TF_VAR_use_localstack", "false") == "true"

  # Always use localhost for LocalStack
  localstack_endpoint = "http://localhost:4566"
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

    # Skip validations for local environment
    skip_credentials_validation = local.use_localstack
    skip_metadata_api_check     = local.use_localstack
    skip_region_validation      = local.use_localstack
    force_path_style            = local.use_localstack

    endpoints = local.use_localstack ? {
      s3              = local.localstack_endpoint
      dynamodb        = local.localstack_endpoint
      kms             = local.localstack_endpoint
      ec2             = local.localstack_endpoint
      iam             = local.localstack_endpoint
      sts             = local.localstack_endpoint
      cloudformation  = local.localstack_endpoint
      backup          = local.localstack_endpoint
      secretsmanager  = local.localstack_endpoint
      ssm             = local.localstack_endpoint
    } : {}
  }
}

# Generate provider configuration - FIXED: Complete LocalStack configuration
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.67.0"
      configuration_aliases = [aws]
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  %{if local.use_localstack}
  endpoints {
    s3              = "${local.localstack_endpoint}"
    dynamodb        = "${local.localstack_endpoint}"
    kms             = "${local.localstack_endpoint}"
    ec2             = "${local.localstack_endpoint}"
    iam             = "${local.localstack_endpoint}"
    sts             = "${local.localstack_endpoint}"
    cloudformation  = "${local.localstack_endpoint}"
    backup          = "${local.localstack_endpoint}"
    secretsmanager  = "${local.localstack_endpoint}"
    ssm             = "${local.localstack_endpoint}"
  }

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  skip_region_validation      = true
  s3_use_path_style           = true
  access_key = "test"
  secret_key = "test"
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
