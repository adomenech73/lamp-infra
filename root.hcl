# root.hcl - Root configuration
locals {
  # Extract common variables from environment
  account_id = get_env("AWS_ACCOUNT_ID", "123456789012")
  aws_region = get_env("AWS_DEFAULT_REGION", "us-east-1")

  # Parse environment variables
  environment = get_env("TF_VAR_environment", "test")
  use_localstack = get_env("TF_VAR_use_localstack", "false") == "true"
}

# Configure remote state management
remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    bucket = "my-company-lamp-terraform-state-${local.account_id}"
    key    = "${path_relative_to_include()}/terraform.tfstate"
    region = local.aws_region
    encrypt = true
    dynamodb_table = "terraform-locks-${local.account_id}"

    # LocalStack configuration
    skip_credentials_validation = local.use_localstack
    skip_metadata_api_check     = local.use_localstack
    skip_region_validation      = local.use_localstack
    force_path_style            = local.use_localstack
  }
}

# Generate common provider configuration WITHOUT variable declarations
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

  # LocalStack endpoints
  %{if local.use_localstack}
  endpoints {
    s3       = "http://localhost:4566"
    dynamodb = "http://localhost:4566"
    kms      = "http://localhost:4566"
    ec2      = "http://localhost:4566"
    rds      = "http://localhost:4566"
    elbv2    = "http://localhost:4566"
    iam      = "http://localhost:4566"
  }
  %{endif}

  skip_credentials_validation = ${local.use_localstack}
  skip_metadata_api_check     = ${local.use_localstack}
  skip_requesting_account_id  = ${local.use_localstack}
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
  }
}
