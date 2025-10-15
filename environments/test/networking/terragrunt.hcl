# environments/test/networking/terragrunt.hcl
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
  source = "${get_terragrunt_dir()}/../../../modules//networking"
}

inputs = merge(
  local.root_inputs,
  local.env_vars.networking,
  {
    environment = local.env_name
    common_tags = local.common_tags

    # Test networking configuration
    vpc_cidr           = "10.2.0.0/16"
    availability_zones = ["us-west-2a", "us-west-2b"]
    enable_nat_gateway = true
    single_nat_gateway = true
    enable_vpn_endpoint = false
  }
)
