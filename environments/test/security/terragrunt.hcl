# environments/test/security/terragrunt.hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_name = "test"
  env_vars = yamldecode(file("${get_terragrunt_dir()}/../env_vars.yaml"))

  root_inputs = try(include.root.inputs, {
    aws_region = "us-west-2"
    use_localstack = false
    account_id = "123456789012"
    common_tags = {}
  })

  common_tags = merge(
    local.root_inputs.common_tags,
    {
      Environment = local.env_name
      Project     = "lamp-stack"
    }
  )
}

terraform {
  source = "${get_terragrunt_dir()}/../../../modules//security"
}

dependency "networking" {
  config_path = "${get_terragrunt_dir()}/../networking"

  mock_outputs = {
    vpc_id = "vpc-testmock123"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = merge(
  local.root_inputs,
  local.env_vars.security,
  {
    environment = local.env_name
    common_tags = local.common_tags

    # Test security configuration
    vpc_id = dependency.networking.outputs.vpc_id
    allowed_ssh_cidr_blocks = ["10.2.0.0/16"]
    enable_key_rotation = true
    enable_https = false

    # Add the missing variables
    ingress_cidr_blocks = ["0.0.0.0/0"]
    egress_cidr_blocks = ["0.0.0.0/0"]
  }
)
