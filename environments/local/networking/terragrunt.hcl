# environments/local/networking/terragrunt.hcl - LocalStack networking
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
  source = "${get_terragrunt_dir()}/../../../modules//networking"
}

inputs = merge(
  local.root_inputs,
  local.env_vars.networking,
  {
    environment = local.env_name
    common_tags = local.common_tags
    aws_region  = "us-east-1"
    use_localstack = true

    # LocalStack networking configuration
    vpc_cidr           = "10.3.0.0/16"
    availability_zones = ["us-east-1a", "us-east-1b"]
    enable_nat_gateway = false  # Disable for LocalStack
    single_nat_gateway = false
    enable_vpn_endpoint = false
  }
)
