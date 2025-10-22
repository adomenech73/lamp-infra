# environments/local/security/terragrunt.hcl - LocalStack security
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_name = "local"
  env_vars = yamldecode(file("${get_terragrunt_dir()}/../env_vars.yaml"))

  root_inputs = try(include.root.inputs, {
    aws_region = "us-east-1"
    use_localstack = true
    account_id = "000000000000"
    common_tags = {}
  })

  common_tags = merge(
    local.root_inputs.common_tags,
    {
      Environment = local.env_name
      Project     = "lamp-stack-local"
    }
  )
}

terraform {
  source = "${get_terragrunt_dir()}/../../../modules//security"
}

dependency "networking" {
  config_path = "${get_terragrunt_dir()}/../networking"

  mock_outputs = {
    vpc_id = "vpc-localmock123"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = merge(
  local.root_inputs,
  local.env_vars.security,
  {
    environment = local.env_name
    common_tags = local.common_tags
    aws_region  = "us-east-1"
    use_localstack = true

    # LocalStack security configuration
    vpc_id = dependency.networking.outputs.vpc_id
    allowed_ssh_cidr_blocks = ["10.3.0.0/16"]
    enable_key_rotation = false  # Disable for LocalStack
    enable_https = false
    certificate_arn = ""

    # Add the missing variables
    ingress_cidr_blocks = ["0.0.0.0/0"]
    egress_cidr_blocks = ["0.0.0.0/0"]
  }
)
