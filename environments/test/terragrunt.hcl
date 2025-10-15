# environments/test/terragrunt.hcl - Test environment configuration
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_name = "test"
  env_vars = yamldecode(file("${get_terragrunt_dir()}/env_vars.yaml"))

  root_inputs = try(include.root.inputs, {
    aws_region = "us-west-2"
    use_localstack = false
    account_id = "123456789012"
    common_tags = {}
  })

  common_tags = merge(
    local.root_inputs.common_tags,
    {
      Environment  = local.env_name
      CostCenter   = "LAMP-Testing"
      DataClass    = "Internal"
      BusinessUnit = "Development"
    }
  )
}

inputs = merge(
  local.root_inputs,
  local.env_vars,
  {
    environment = local.env_name
    common_tags = local.common_tags
    aws_region  = "us-west-2"
  }
)
