# environments/prod/security/terragrunt.hcl - Production security
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_name = "prod"
  env_vars = yamldecode(file("${get_terragrunt_dir()}/../env_vars.yaml"))

  # Handle case where root inputs might not be available yet
  root_inputs = try(include.root.inputs, {
    aws_region = "us-east-1"
    use_localstack = false
    account_id = "123456789012"
    common_tags = {}
  })

  common_tags = merge(
    local.root_inputs.common_tags,
    {
      Environment   = local.env_name
      CostCenter    = "LAMP-Production"
      DataClass     = "Confidential"
      Compliance    = "PCI-DSS"
      BusinessUnit  = "E-Commerce"
    }
  )
}

terraform {
  source = "${get_terragrunt_dir()}/../../../modules//security"
}

dependency "networking" {
  config_path = "${get_terragrunt_dir()}/../networking"

  mock_outputs = {
    vpc_id = "vpc-prodmock123"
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

    # Production security configuration
    vpc_id = dependency.networking.outputs.vpc_id
    allowed_ssh_cidr_blocks = local.env_vars.security.allowed_ssh_cidr_blocks
    enable_key_rotation = local.env_vars.security.enable_key_rotation
    enable_https = local.env_vars.compute.enable_https
    certificate_arn = get_env("TF_VAR_certificate_arn", "")
    # Add the missing variables
    ingress_cidr_blocks = ["0.0.0.0/0"]
    egress_cidr_blocks = ["0.0.0.0/0"]
  }
)
