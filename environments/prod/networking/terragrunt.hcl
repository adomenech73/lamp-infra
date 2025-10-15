# environments/prod/networking/terragrunt.hcl - Production networking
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
  source = "${get_terragrunt_dir()}/../../../modules//networking"
}

inputs = merge(
  local.root_inputs,
  local.env_vars.networking,
  {
    environment = local.env_name
    common_tags = local.common_tags
    aws_region  = "us-east-1"

    # Production networking configuration
    vpc_cidr           = local.env_vars.networking.vpc_cidr
    availability_zones = local.env_vars.networking.availability_zones
    enable_nat_gateway = local.env_vars.networking.enable_nat_gateway
    single_nat_gateway = local.env_vars.networking.single_nat_gateway
    enable_vpn_endpoint = local.env_vars.networking.enable_vpn_endpoint
  }
)
